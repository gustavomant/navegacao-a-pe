import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profile_schedule.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

extension RouteProfileIdPresentation on RouteProfileId {
  String label(AppLocalizations l10n) => switch (this) {
    RouteProfileId.safeNight => l10n.profileSafeNight,
    RouteProfileId.accessible => l10n.profileAccessible,
    RouteProfileId.balanced => l10n.profileBalanced,
    RouteProfileId.fast => l10n.profileFast,
    RouteProfileId.green => l10n.profileGreen,
    RouteProfileId.custom => l10n.profileCustom,
  };

  String description(AppLocalizations l10n) => switch (this) {
    RouteProfileId.safeNight => l10n.profileSafeNightDescription,
    RouteProfileId.accessible => l10n.profileAccessibleDescription,
    RouteProfileId.balanced => l10n.profileBalancedDescription,
    RouteProfileId.fast => l10n.profileFastDescription,
    RouteProfileId.green => l10n.profileGreenDescription,
    RouteProfileId.custom => l10n.profileCustomDescription,
  };

  IconData get icon => switch (this) {
    RouteProfileId.safeNight => Icons.nightlight_round,
    RouteProfileId.accessible => Icons.accessible_forward_rounded,
    RouteProfileId.balanced => Icons.balance_rounded,
    RouteProfileId.fast => Icons.bolt_rounded,
    RouteProfileId.green => Icons.park_rounded,
    RouteProfileId.custom => Icons.tune_rounded,
  };
}

extension RouteProfilePresentation on RouteProfile {
  String label(AppLocalizations l10n) => name ?? id.label(l10n);

  String description(AppLocalizations l10n) {
    if (!isCustom) {
      return id.description(l10n);
    }
    if (schedules.isEmpty) {
      return l10n.profileNoSchedule;
    }
    return schedules.map((s) => s.label(l10n)).join(' · ');
  }

  IconData get icon => id.icon;
}

extension ProfileSchedulePresentation on ProfileSchedule {
  /// "seg, qua, sex 18:00–23:00".
  String label(AppLocalizations l10n) {
    final days = (weekdays.toList()..sort()).map(weekdayShort).join(', ');
    return l10n.scheduleRange(
      days,
      minuteLabel(startMinute),
      minuteLabel(endMinute),
    );
  }
}

String weekdayShort(int weekday) =>
    // 2024-01-01 was a Monday.
    DateFormat.E('pt_BR')
        .format(DateTime(2024, 1, weekday))
        .replaceAll('.', '');

String minuteLabel(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:'
    '${(minute % 60).toString().padLeft(2, '0')}';
