import 'package:material_ui/material_ui.dart';

/// How trustworthy a piece of data is. The UI must show anything other than
/// [available] (heuristic P8: never promise what the data cannot back).
enum DataStatus {
  /// Came from the source and is current.
  available,

  /// Inferred (e.g. occupancy by time of day), not measured.
  estimated,

  /// Last known value; the live source failed.
  stale,

  /// The source has no data for this place.
  missing,
}

/// A value plus where it came from and how reliable it is.
@immutable
class Sourced<T> {
  const Sourced({
    required this.value,
    required this.status,
    required this.source,
    this.updatedAt,
  });

  const Sourced.missing(this.source)
    : value = null,
      status = DataStatus.missing,
      updatedAt = null;

  final T? value;
  final DataStatus status;

  /// Human-readable system name, e.g. "OSRM (OpenStreetMap)".
  final String source;
  final DateTime? updatedAt;

  bool get hasValue => value != null && status != DataStatus.missing;

  Sourced<T> asStale() => Sourced(
    value: value,
    status: value == null ? DataStatus.missing : DataStatus.stale,
    source: source,
    updatedAt: updatedAt,
  );
}
