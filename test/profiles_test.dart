import 'package:caminhar/core/prefs.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profile_schedule.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/scenarios/scenarios_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Container with in-memory preferences (main() loads the real ones).
Future<ProviderContainer> makeContainer() async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  const weekdayEvenings = ProfileSchedule(
    weekdays: {DateTime.monday, DateTime.friday},
    startMinute: 18 * 60,
    endMinute: 23 * 60,
  );

  test('schedule contains its window only', () {
    // 2024-01-05 is a Friday.
    expect(weekdayEvenings.contains(DateTime(2024, 1, 5, 19)), isTrue);
    expect(weekdayEvenings.contains(DateTime(2024, 1, 5, 23)), isFalse);
    expect(weekdayEvenings.contains(DateTime(2024, 1, 6, 19)), isFalse);
  });

  test('overlapping and adjacent windows', () {
    const sameDayLater = ProfileSchedule(
      weekdays: {DateTime.friday},
      startMinute: 22 * 60,
      endMinute: 23 * 60 + 30,
    );
    const adjacent = ProfileSchedule(
      weekdays: {DateTime.monday},
      startMinute: 23 * 60,
      endMinute: 23 * 60 + 59,
    );
    const otherDay = ProfileSchedule(
      weekdays: {DateTime.tuesday},
      startMinute: 18 * 60,
      endMinute: 23 * 60,
    );
    expect(weekdayEvenings.overlaps(sameDayLater), isTrue);
    expect(weekdayEvenings.overlaps(adjacent), isFalse);
    expect(weekdayEvenings.overlaps(otherDay), isFalse);
  });

  test('overnight window wraps into the next day and the next week', () {
    const sundayNight = ProfileSchedule(
      weekdays: {DateTime.sunday},
      startMinute: 22 * 60,
      endMinute: 2 * 60,
    );
    const mondayDawn = ProfileSchedule(
      weekdays: {DateTime.monday},
      startMinute: 60,
      endMinute: 5 * 60,
    );
    expect(sundayNight.overlaps(mondayDawn), isTrue);
    // 2024-01-08 is a Monday.
    expect(sundayNight.contains(DateTime(2024, 1, 8, 1)), isTrue);
  });

  test('custom profile round-trips through JSON', () {
    final profile = RouteProfile.presets[RouteProfileId.accessible]!
        .asCustom(customId: 'c1', name: 'Faculdade')
        .copyWith(schedules: [weekdayEvenings]);
    final back = RouteProfile.fromJson(profile.toJson());
    expect(back.name, 'Faculdade');
    expect(back.schedules, [weekdayEvenings]);
    expect(back.avoidStairs, isTrue);
  });

  test('every profile keeps every route (ranking only)', () {
    for (final scenario in scenarios) {
      for (final profile in RouteProfile.presets.values) {
        final ranked = [...scenario.routes]
          ..sort(
            (a, b) => b.scoreFor(profile).compareTo(a.scoreFor(profile)),
          );
        expect(ranked.length, scenario.routes.length);
      }
    }
  });

  test('saving a new and an existing custom profile', () async {
    final container = await makeContainer();
    final notifier = container.read(customProfilesProvider.notifier);
    final profile = RouteProfile.presets[RouteProfileId.fast]!.asCustom(
      customId: 'c1',
      name: 'Academia',
    );
    notifier.save(profile);
    notifier.save(profile.copyWith(name: 'Academia 2'));
    final saved = container.read(customProfilesProvider);
    expect(saved, hasLength(1));
    expect(saved.single.name, 'Academia 2');
    expect(notifier.conflictWith(weekdayEvenings), isNull);
    notifier.save(saved.single.copyWith(schedules: [weekdayEvenings]));
    expect(notifier.conflictWith(weekdayEvenings), 'Academia 2');
    expect(notifier.conflictWith(weekdayEvenings, except: 'c1'), isNull);
  });

  test('custom profile scheduled for now wins over the default', () async {
    final container = await makeContainer();
    // Friday 19:00: the default for the time would be Noturno Seguro.
    container.read(clockProvider.notifier).set(DateTime(2024, 1, 5, 19));
    expect(container.read(activeProfileProvider).id, RouteProfileId.safeNight);
    final custom = RouteProfile.presets[RouteProfileId.fast]!
        .asCustom(customId: 'c2', name: 'Faculdade')
        .copyWith(schedules: [weekdayEvenings]);
    container.read(customProfilesProvider.notifier).save(custom);
    expect(container.read(scheduledProfileProvider).key, 'c2');
    expect(container.read(activeProfileProvider).key, 'c2');
  });

  test('automation off keeps the last picked profile', () async {
    final container = await makeContainer();
    container.read(clockProvider.notifier).set(DateTime(2024, 1, 5, 19));
    container
        .read(activeProfileProvider.notifier)
        .select(RouteProfileId.accessible);
    container.read(autoProfileProvider.notifier).set(enabled: false);
    expect(container.read(activeProfileProvider).id, RouteProfileId.accessible);
    // A custom profile scheduled for now must not take over.
    container
        .read(customProfilesProvider.notifier)
        .save(
          RouteProfile.presets[RouteProfileId.fast]!
              .asCustom(customId: 'c3', name: 'Noite')
              .copyWith(schedules: [weekdayEvenings]),
        );
    expect(container.read(activeProfileProvider).id, RouteProfileId.accessible);
  });

  test('manual pick holds until the time period ends', () async {
    final container = await makeContainer();
    final clock = container.read(clockProvider.notifier)
      ..set(DateTime(2026, 11, 28, 20));
    expect(container.read(activeProfileProvider).id, RouteProfileId.safeNight);
    container.read(activeProfileProvider.notifier).select(RouteProfileId.fast);
    // Later the same night (after midnight) the pick still holds.
    clock.set(DateTime(2026, 11, 29, 2));
    expect(container.read(activeProfileProvider).id, RouteProfileId.fast);
    // The night is over: automation is back.
    clock.set(DateTime(2026, 11, 29, 7));
    expect(container.read(activeProfileProvider).id, RouteProfileId.balanced);
  });

  test('schedule occurrence start handles windows past midnight', () {
    const schedule = ProfileSchedule(
      weekdays: {DateTime.friday},
      startMinute: 22 * 60,
      endMinute: 2 * 60,
    );
    // Saturday 2026-11-28 01:00 belongs to Friday 22:00.
    expect(
      schedule.startOf(DateTime(2026, 11, 28, 1)),
      DateTime(2026, 11, 27, 22),
    );
    expect(schedule.startOf(DateTime(2026, 11, 28, 3)), isNull);
  });
}
