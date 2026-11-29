import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/bus/bus_l10n.dart';
import 'package:caminhar/features/bus/bus_model.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Real photos of the vehicle with the license credit on top. With
/// [gallery], swipe sideways: outside first, then inside.
class BusPhoto extends StatefulWidget {
  const BusPhoto({
    super.key,
    required this.bus,
    required this.height,
    this.gallery = false,
  });

  final BusArrival bus;
  final double height;
  final bool gallery;

  @override
  State<BusPhoto> createState() => _BusPhotoState();
}

class _BusPhotoState extends State<BusPhoto> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final photos = widget.gallery
        ? widget.bus.photos
        : widget.bus.photos.take(1).toList();
    final l10n = context.l10n;
    return Hero(
      tag: 'bus-${widget.bus.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: SizedBox(
          height: widget.height,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView(
                onPageChanged: (page) => setState(() => _page = page),
                children: [
                  for (final (asset, credit) in photos)
                    Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(asset, fit: BoxFit.cover),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: _PhotoLabel(text: l10n.photoCredit(credit)),
                        ),
                      ],
                    ),
                ],
              ),
              if (photos.length > 1) ...[
                Align(
                  alignment: Alignment.topLeft,
                  child: _PhotoLabel(
                    icon: _page < widget.bus.outsidePhotoCount
                        ? Icons.directions_bus_rounded
                        : Icons.event_seat_rounded,
                    text: _page < widget.bus.outsidePhotoCount
                        ? l10n.busOutside
                        : l10n.busInside,
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.all(Space.sm + Space.xxs),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < photos.length; i++)
                          AnimatedContainer(
                            duration: Motion.fast,
                            margin: const EdgeInsets.symmetric(
                              horizontal: Space.xxs,
                            ),
                            width: i == _page ? 18 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: i == _page ? Colors.white : Colors.white60,
                              borderRadius: BorderRadius.circular(Radii.pill),
                              boxShadow: const [
                                BoxShadow(color: Colors.black38, blurRadius: 4),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoLabel extends StatelessWidget {
  const _PhotoLabel({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(Space.xs + Space.xxs),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.xs + Space.xxs,
        vertical: Space.xxs,
      ),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: Space.xxs),
          ],
          Text(
            text,
            style: context.text.labelSmall?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Air conditioning, phone charger and transfers, as small chips.
class BusAmenities extends StatelessWidget {
  const BusAmenities({super.key, required this.bus});

  final BusArrival bus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        _Amenity(
          icon: bus.transfers == 0
              ? Icons.trending_flat_rounded
              : Icons.transfer_within_a_station_rounded,
          label: l10n.busTransfers(bus.transfers),
          available: bus.transfers == 0,
        ),
        if (bus.noSundayService)
          _Amenity(
            icon: Icons.event_busy_rounded,
            label: l10n.busNoSunday,
            available: false,
          ),
        _Amenity(
          icon: switch (bus.airConditioning) {
            true => Icons.ac_unit_rounded,
            false => Icons.air_rounded,
            null => Icons.help_outline_rounded,
          },
          label: switch (bus.airConditioning) {
            true => l10n.busAirOn,
            false => l10n.busAirOff,
            null => l10n.busAirUnknown,
          },
          available: bus.airConditioning ?? false,
        ),
        _Amenity(
          icon: switch (bus.charger) {
            Charger.unknown => Icons.help_outline_rounded,
            Charger.none => Icons.power_off_rounded,
            _ => Icons.usb_rounded,
          },
          label: bus.charger.label(l10n),
          available: bus.charger.index > Charger.none.index,
        ),
      ],
    );
  }
}

class _Amenity extends StatelessWidget {
  const _Amenity({
    required this.icon,
    required this.label,
    required this.available,
  });

  final IconData icon;
  final String label;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = available
        ? colors.onSecondaryContainer
        : colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: available
            ? colors.secondaryContainer
            : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: Space.xs),
          Text(label, style: context.text.labelMedium?.copyWith(color: fg)),
        ],
      ),
    );
  }
}

/// Colored line number pill.
class LineBadge extends StatelessWidget {
  const LineBadge({super.key, required this.bus, this.large = false});

  final BusArrival bus;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final style = large ? context.text.titleLarge : context.text.titleSmall;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? Space.md : Space.sm + Space.xxs,
        vertical: large ? Space.xs + Space.xxs : Space.xs,
      ),
      decoration: BoxDecoration(
        color: bus.lineColor,
        borderRadius: BorderRadius.circular(Radii.sm),
        boxShadow: [
          BoxShadow(
            color: bus.lineColor.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.directions_bus_rounded,
            color: Colors.white,
            size: large ? 22 : 16,
          ),
          const SizedBox(width: Space.xs),
          Text(
            bus.line,
            style: style?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Body colors of the vehicle as overlapping dots.
class BusSwatches extends StatelessWidget {
  const BusSwatches({super.key, required this.bus, this.size = 22});

  final BusArrival bus;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size + (bus.bodyColors.length - 1) * size * 0.65,
      child: Stack(
        children: [
          for (final (index, color) in bus.bodyColors.indexed)
            Positioned(
              left: index * size * 0.65,
              child:
                  Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: context.colors.outline,
                            width: 2,
                          ),
                        ),
                      )
                      .animate(delay: Motion.stagger * index)
                      .scaleXY(begin: 0, curve: Motion.bouncy),
            ),
        ],
      ),
    );
  }
}

/// Destination sign rendered like the LED display on the bus front.
class LedSign extends StatelessWidget {
  const LedSign({super.key, required this.bus});

  final BusArrival bus;

  @override
  Widget build(BuildContext context) {
    final maps = context.maps;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm + Space.xs,
      ),
      decoration: BoxDecoration(
        color: maps.ledBackground,
        borderRadius: BorderRadius.circular(Radii.sm),
        border: Border.all(color: Colors.white12, width: 2),
      ),
      child:
          FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '${bus.line}  ${bus.headsign.toUpperCase()}',
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  softWrap: false,
                  style: context.text.titleLarge?.copyWith(
                    color: maps.ledText,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                    shadows: [Shadow(color: maps.ledText, blurRadius: 10)],
                  ),
                ),
              )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .fade(begin: 0.75, end: 1, duration: Motion.slow),
    );
  }
}

/// Crowding as three person icons (filled = occupied) plus a seat label.
class OccupancyIndicator extends StatelessWidget {
  const OccupancyIndicator({
    super.key,
    required this.occupancy,
    this.large = false,
  });

  final Occupancy occupancy;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final maps = context.maps;
    final color = switch (occupancy) {
      Occupancy.low => maps.success,
      Occupancy.medium => maps.warning,
      Occupancy.high => context.colors.error,
    };
    final filled = occupancy.index + 1;
    final iconSize = large ? 26.0 : 18.0;
    return Semantics(
      label: occupancy.label(context.l10n),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(
                  i < filled
                      ? Icons.person_rounded
                      : Icons.person_outline_rounded,
                  size: iconSize,
                  color: i < filled ? color : context.colors.outline,
                )
                .animate(delay: Motion.stagger * i)
                .scaleXY(begin: 0.4, curve: Motion.bouncy),
          const SizedBox(width: Space.xs),
          Flexible(
            child: Text(
              occupancy.label(context.l10n),
              style:
                  (large ? context.text.titleMedium : context.text.labelLarge)
                      ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Accepted payment methods as small chips.
class FareCardChips extends StatelessWidget {
  const FareCardChips({super.key, required this.cards});

  final List<FareCard> cards;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: Space.xs + Space.xxs,
      runSpacing: Space.xs + Space.xxs,
      children: [
        for (final card in cards)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm + Space.xxs,
              vertical: Space.xs + Space.xxs,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(card.icon, size: 16, color: colors.onSurfaceVariant),
                const SizedBox(width: Space.xs),
                Text(card.label(context.l10n), style: context.text.labelMedium),
              ],
            ),
          ),
      ],
    );
  }
}

extension on FareCard {
  IconData get icon => switch (this) {
    FareCard.bilheteUnico => Icons.credit_card_rounded,
    FareCard.bom => Icons.credit_card_rounded,
    FareCard.top => Icons.credit_card_rounded,
    FareCard.saMunicipal => Icons.badge_rounded,
    FareCard.contactless => Icons.contactless_rounded,
    FareCard.cash => Icons.payments_rounded,
  };
}

/// Makes clear the vehicle is a trolleybus, and that the corridor fleet is
/// mixed (what arrives may be a diesel bus).
class TrolleybusBadge extends StatelessWidget {
  const TrolleybusBadge({
    super.key,
    required this.bus,
    this.showFleetNote = false,
  });

  final BusArrival bus;
  final bool showFleetNote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.sm,
            vertical: Space.xs,
          ),
          decoration: BoxDecoration(
            color: bus.lineColor,
            borderRadius: BorderRadius.circular(Radii.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.electric_bolt_rounded,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Text(
                  l10n.trolleybusLabel,
                  style: context.text.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showFleetNote) ...[
          const SizedBox(height: Space.xs),
          Text(
            l10n.trolleybusFleetNote,
            style: context.text.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
