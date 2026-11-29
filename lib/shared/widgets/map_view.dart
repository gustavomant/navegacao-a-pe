import 'dart:async';
import 'dart:math' as math;

import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

/// A polyline drawn on the map.
@immutable
class MapLine {
  const MapLine({
    required this.id,
    required this.points,
    required this.color,
    this.casing,
    this.width = 6,
    this.opacity = 1,
    this.dashed = false,
    this.dotted = false,
    this.markers = const [],
  });

  final String id;
  final List<LatLng> points;
  final Color color;
  final Color? casing;
  final double width;
  final double opacity;
  final bool dashed;

  /// Round dots instead of a continuous line.
  final bool dotted;

  /// Round warning markers drawn on top of the line (same color, white rim).
  final List<LatLng> markers;

  @override
  bool operator ==(Object other) =>
      other is MapLine &&
      other.id == id &&
      identical(other.points, points) &&
      other.color == color &&
      other.casing == casing &&
      other.width == width &&
      other.opacity == opacity &&
      other.dashed == dashed &&
      other.dotted == dotted &&
      identical(other.markers, markers);

  @override
  int get hashCode =>
      Object.hash(id, points, color, casing, width, opacity, dashed, dotted);
}

/// Where the camera should look.
@immutable
class MapCamera {
  const MapCamera.fit(this.points, {this.padding = EdgeInsets.zero})
    : target = null,
      bearing = 0,
      zoom = MapZoom.overview,
      tilt = 0;

  const MapCamera.follow({
    required LatLng this.target,
    this.bearing = 0,
    this.zoom = MapZoom.navigation,
    this.tilt = MapZoom.navigationTilt,
  }) : points = const [],
       padding = EdgeInsets.zero;

  final List<LatLng> points;
  final EdgeInsets padding;
  final LatLng? target;
  final double bearing;
  final double zoom;
  final double tilt;

  @override
  bool operator ==(Object other) =>
      other is MapCamera &&
      identical(other.points, points) &&
      other.padding == padding &&
      other.target == target &&
      other.bearing == bearing &&
      other.zoom == zoom &&
      other.tilt == tilt;

  @override
  int get hashCode => Object.hash(points, padding, target, bearing, zoom, tilt);
}

/// MapLibre map with animated route lines and a pulsing user dot.
class MapView extends StatefulWidget {
  const MapView({
    super.key,
    required this.dark,
    required this.camera,
    this.lines = const [],
    this.userPosition,
    this.cameraDuration = Motion.slow,
    this.animateNewLines = true,
  });

  final bool dark;
  final MapCamera camera;
  final List<MapLine> lines;
  final LatLng? userPosition;
  final Duration cameraDuration;
  final bool animateNewLines;

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  static const _userSource = 'user-src';
  static const _userHalo = 'user-halo';
  static const _userDot = 'user-dot';

  MapLibreMapController? _controller;
  bool _styleReady = false;
  final Set<String> _drawnLineIds = {};
  final List<String> _layerIds = [];
  final List<Timer> _drawTimers = [];
  Timer? _pulseTimer;
  bool _userLayerAdded = false;

  @override
  void didUpdateWidget(MapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dark != widget.dark) {
      _styleReady = false;
      return;
    }
    if (!_styleReady) {
      return;
    }
    if (!listEquals(oldWidget.lines, widget.lines)) {
      unawaited(_syncLines());
    }
    if (oldWidget.userPosition != widget.userPosition) {
      unawaited(_syncUser());
    }
    if (oldWidget.camera != widget.camera) {
      unawaited(_moveCamera(animated: true));
    }
  }

  @override
  void dispose() {
    for (final timer in _drawTimers) {
      timer.cancel();
    }
    _pulseTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = widget.camera;
    final initialTarget = camera.target ?? _center(camera.points);
    return MapLibreMap(
      styleString: widget.dark ? MapStyles.night : MapStyles.day,
      initialCameraPosition: CameraPosition(
        target: initialTarget,
        zoom: camera.target == null ? MapZoom.overview : camera.zoom,
        bearing: camera.bearing,
        tilt: camera.tilt,
      ),
      compassEnabled: false,
      rotateGesturesEnabled: true,
      tiltGesturesEnabled: true,
      attributionButtonPosition: AttributionButtonPosition.bottomLeft,
      onMapCreated: (controller) => _controller = controller,
      onStyleLoadedCallback: _onStyleLoaded,
    );
  }

  Future<void> _onStyleLoaded() async {
    _styleReady = true;
    _drawnLineIds.clear();
    _layerIds.clear();
    _userLayerAdded = false;
    await _moveCamera(animated: false);
    await _syncLines();
    await _syncUser();
  }

  Future<void> _syncLines() async {
    final controller = _controller;
    if (controller == null || !_styleReady) {
      return;
    }
    for (final timer in _drawTimers) {
      timer.cancel();
    }
    _drawTimers.clear();
    for (final layerId in _layerIds) {
      await _guard(controller.removeLayer(layerId));
    }
    _layerIds.clear();

    for (final line in widget.lines) {
      final sourceId = 'line-${line.id}';
      final isNew = !_drawnLineIds.contains(line.id);
      final animate = isNew && widget.animateNewLines;
      final initial = animate ? line.points.take(2).toList() : line.points;
      await _guard(controller.removeSource(sourceId));
      await _guard(controller.addGeoJsonSource(sourceId, _lineJson(initial)));
      if (line.casing != null) {
        final casingId = '$sourceId-casing';
        await _guard(
          controller.addLineLayer(
            sourceId,
            casingId,
            LineLayerProperties(
              lineColor: _hex(line.casing!),
              lineWidth: line.width + 3,
              lineOpacity: line.opacity,
              lineCap: 'round',
              lineJoin: 'round',
            ),
            belowLayerId: _userLayerAdded ? _userHalo : null,
            enableInteraction: false,
          ),
        );
        _layerIds.add(casingId);
      }
      final layerId = '$sourceId-main';
      await _guard(
        controller.addLineLayer(
          sourceId,
          layerId,
          LineLayerProperties(
            lineColor: _hex(line.color),
            lineWidth: line.width,
            lineOpacity: line.opacity,
            lineCap: line.dashed ? 'butt' : 'round',
            lineJoin: 'round',
            lineDasharray: line.dotted
                ? const [0.1, 1.6]
                : (line.dashed ? const [1.2, 1.2] : null),
          ),
          belowLayerId: _userLayerAdded ? _userHalo : null,
          enableInteraction: false,
        ),
      );
      _layerIds.add(layerId);
      if (line.markers.isNotEmpty) {
        final markerSource = '$sourceId-markers';
        await _guard(controller.removeSource(markerSource));
        await _guard(
          controller.addGeoJsonSource(markerSource, _pointsJson(line.markers)),
        );
        final markerLayer = '$markerSource-layer';
        await _guard(
          controller.addCircleLayer(
            markerSource,
            markerLayer,
            CircleLayerProperties(
              circleColor: _hex(line.color),
              circleRadius: line.width * 0.9,
              circleStrokeColor: '#FFFFFF',
              circleStrokeWidth: 3,
            ),
            belowLayerId: _userLayerAdded ? _userHalo : null,
            enableInteraction: false,
          ),
        );
        _layerIds.add(markerLayer);
      }
      _drawnLineIds.add(line.id);
      if (animate) {
        _drawProgressively(controller, sourceId, line.points);
      }
    }
  }

  void _drawProgressively(
    MapLibreMapController controller,
    String sourceId,
    List<LatLng> points,
  ) {
    const frame = Duration(milliseconds: 32);
    final frames = Motion.routeDraw.inMilliseconds ~/ frame.inMilliseconds;
    var current = 0;
    final timer = Timer.periodic(frame, (timer) {
      current++;
      final t = Motion.emphasized.transform(math.min(1, current / frames));
      final count = math.max(2, (points.length * t).ceil());
      unawaited(
        _guard(
          controller.setGeoJsonSource(
            sourceId,
            _lineJson(points.take(count).toList()),
          ),
        ),
      );
      if (current >= frames) {
        timer.cancel();
      }
    });
    _drawTimers.add(timer);
  }

  Future<void> _syncUser() async {
    final controller = _controller;
    final position = widget.userPosition;
    if (controller == null || !_styleReady || position == null) {
      return;
    }
    final json = _pointJson(position);
    if (_userLayerAdded) {
      await _guard(controller.setGeoJsonSource(_userSource, json));
      return;
    }
    final dot = _hex(context.maps.userDot);
    await _guard(controller.addGeoJsonSource(_userSource, json));
    await _guard(
      controller.addCircleLayer(
        _userSource,
        _userHalo,
        CircleLayerProperties(
          circleColor: dot,
          circleOpacity: 0.22,
          circleRadius: 16,
        ),
        enableInteraction: false,
      ),
    );
    await _guard(
      controller.addCircleLayer(
        _userSource,
        _userDot,
        CircleLayerProperties(
          circleColor: dot,
          circleRadius: 8,
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 3,
        ),
        enableInteraction: false,
      ),
    );
    _userLayerAdded = true;
    _startPulse(controller);
  }

  void _startPulse(MapLibreMapController controller) {
    _pulseTimer?.cancel();
    var tick = 0;
    _pulseTimer = Timer.periodic(const Duration(milliseconds: 90), (_) {
      tick++;
      final wave = (math.sin(tick / 5) + 1) / 2;
      unawaited(
        _guard(
          controller.setLayerProperties(
            _userHalo,
            CircleLayerProperties(
              circleRadius: 14 + wave * 10,
              circleOpacity: 0.3 - wave * 0.2,
            ),
          ),
        ),
      );
    });
  }

  Future<void> _moveCamera({required bool animated}) async {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    final camera = widget.camera;
    final CameraUpdate update;
    if (camera.target != null) {
      update = CameraUpdate.newCameraPosition(
        CameraPosition(
          target: camera.target!,
          zoom: camera.zoom,
          bearing: camera.bearing,
          tilt: camera.tilt,
        ),
      );
    } else if (camera.points.length > 1) {
      final padding = camera.padding;
      update = CameraUpdate.newLatLngBounds(
        _bounds(camera.points),
        left: padding.left,
        top: padding.top,
        right: padding.right,
        bottom: padding.bottom,
      );
    } else {
      return;
    }
    if (animated) {
      await _guard(
        controller.animateCamera(update, duration: widget.cameraDuration),
      );
    } else {
      await _guard(controller.moveCamera(update));
    }
  }

  static Future<void> _guard(Future<Object?> future) async {
    try {
      await future;
    } on Object {
      // Map calls can fail while the style reloads; the next sync fixes it.
    }
  }

  static LatLng _center(List<LatLng> points) {
    if (points.isEmpty) {
      return const LatLng(-23.6415, -46.5325);
    }
    final bounds = _bounds(points);
    return LatLng(
      (bounds.southwest.latitude + bounds.northeast.latitude) / 2,
      (bounds.southwest.longitude + bounds.northeast.longitude) / 2,
    );
  }

  static LatLngBounds _bounds(List<LatLng> points) {
    var south = points.first.latitude;
    var north = south;
    var west = points.first.longitude;
    var east = west;
    for (final point in points) {
      south = math.min(south, point.latitude);
      north = math.max(north, point.latitude);
      west = math.min(west, point.longitude);
      east = math.max(east, point.longitude);
    }
    return LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );
  }

  static Map<String, dynamic> _lineJson(List<LatLng> points) => {
    'type': 'FeatureCollection',
    'features': [
      {
        'type': 'Feature',
        'properties': <String, dynamic>{},
        'geometry': {
          'type': 'LineString',
          'coordinates': [
            for (final point in points) [point.longitude, point.latitude],
          ],
        },
      },
    ],
  };

  static Map<String, dynamic> _pointsJson(List<LatLng> points) => {
    'type': 'FeatureCollection',
    'features': [
      for (final point in points)
        {
          'type': 'Feature',
          'properties': <String, dynamic>{},
          'geometry': {
            'type': 'Point',
            'coordinates': [point.longitude, point.latitude],
          },
        },
    ],
  };

  static Map<String, dynamic> _pointJson(LatLng point) => {
    'type': 'FeatureCollection',
    'features': [
      {
        'type': 'Feature',
        'properties': <String, dynamic>{},
        'geometry': {
          'type': 'Point',
          'coordinates': [point.longitude, point.latitude],
        },
      },
    ],
  };

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}
