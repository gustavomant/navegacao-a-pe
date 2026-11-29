import 'package:flutter/foundation.dart';

/// Weekly time window in which a custom profile becomes active automatically.
/// [endMinute] <= [startMinute] means the window crosses midnight.
@immutable
class ProfileSchedule {
  const ProfileSchedule({
    required this.weekdays,
    required this.startMinute,
    required this.endMinute,
  });

  factory ProfileSchedule.fromJson(Map<String, dynamic> json) =>
      ProfileSchedule(
        weekdays: {
          for (final day in (json['weekdays'] as List<dynamic>).cast<int>())
            day,
        },
        startMinute: json['start'] as int,
        endMinute: json['end'] as int,
      );

  static const _day = 24 * 60;
  static const _week = 7 * _day;

  /// [DateTime.monday] (1) to [DateTime.sunday] (7).
  final Set<int> weekdays;

  /// Minutes since midnight.
  final int startMinute;
  final int endMinute;

  bool get crossesMidnight => endMinute <= startMinute;

  /// Minute-of-week intervals `[start, end)`, split at the end of the week.
  List<(int, int)> get weekIntervals {
    final length = crossesMidnight
        ? _day - startMinute + endMinute
        : endMinute - startMinute;
    final result = <(int, int)>[];
    for (final day in weekdays) {
      final start = (day - 1) * _day + startMinute;
      final end = start + length;
      if (end <= _week) {
        result.add((start, end));
      } else {
        result
          ..add((start, _week))
          ..add((0, end - _week));
      }
    }
    return result;
  }

  /// Start of the occurrence of this window that contains [time], or null.
  /// Identifies "this period" (e.g. Friday 18:00) for manual overrides.
  DateTime? startOf(DateTime time) {
    final length = crossesMidnight
        ? _day - startMinute + endMinute
        : endMinute - startMinute;
    for (final back in const [0, 1]) {
      final start = DateTime(
        time.year,
        time.month,
        time.day - back,
        0,
        startMinute,
      );
      if (!weekdays.contains(start.weekday)) {
        continue;
      }
      final end = DateTime(
        start.year,
        start.month,
        start.day,
        0,
        startMinute + length,
      );
      if (!time.isBefore(start) && time.isBefore(end)) {
        return start;
      }
    }
    return null;
  }

  bool contains(DateTime time) {
    final minute = (time.weekday - 1) * _day + time.hour * 60 + time.minute;
    return weekIntervals.any((i) => i.$1 <= minute && minute < i.$2);
  }

  bool overlaps(ProfileSchedule other) {
    for (final a in weekIntervals) {
      for (final b in other.weekIntervals) {
        if (a.$1 < b.$2 && b.$1 < a.$2) {
          return true;
        }
      }
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
    'weekdays': (weekdays.toList()..sort()),
    'start': startMinute,
    'end': endMinute,
  };

  @override
  bool operator ==(Object other) =>
      other is ProfileSchedule &&
      setEquals(other.weekdays, weekdays) &&
      other.startMinute == startMinute &&
      other.endMinute == endMinute;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(weekdays),
    startMinute,
    endMinute,
  );
}
