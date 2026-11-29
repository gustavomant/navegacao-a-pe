import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/profiles/profile_l10n.dart';
import 'package:caminhar/features/profiles/profile_model.dart';
import 'package:caminhar/features/profiles/profile_schedule.dart';
import 'package:caminhar/features/profiles/profiles_providers.dart';
import 'package:caminhar/features/profiles/widgets/profile_card.dart';
import 'package:caminhar/features/settings/widgets/theme_selector.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user express criteria such as "lit and without stairs".
/// Default profiles are read-only. Custom profiles are edited as a draft and
/// only stored when the user taps "Salvar"; leaving with changes asks first.
class ProfileEditorScreen extends ConsumerStatefulWidget {
  const ProfileEditorScreen({super.key});

  @override
  ConsumerState<ProfileEditorScreen> createState() =>
      _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends ConsumerState<ProfileEditorScreen> {
  static const _carouselHeight = 150.0;

  final _carousel = ScrollController();

  static const _cardWidth = 156.0;

  /// Custom profile being edited (saved or new). Null for default profiles.
  RouteProfile? _draft;
  bool _dirty = false;

  /// Card shown first: the active profile when the screen opened. The order
  /// stays put while the user taps around.
  late final String _firstKey;

  @override
  void initState() {
    super.initState();
    final active = ref.read(activeProfileProvider);
    _firstKey = active.key;
    if (active.isCustom) {
      _draft = active;
    }
  }

  @override
  void dispose() {
    _carousel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final active = ref.watch(activeProfileProvider);
    final profile = _draft ?? active;
    final saved = ref.watch(profileOptionsProvider);
    final isNew = _draft != null && !saved.any((p) => p.key == _draft!.key);
    // New profiles stay at the end, where the "Novo perfil" card was.
    final options = [...selectedFirst(saved, _firstKey), if (isNew) _draft!];
    final auto = ref.watch(autoProfileProvider);
    final scheduled = ref.watch(scheduledProfileProvider);
    final color = context.maps.profile(profile.id);
    final editable = profile.isCustom;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_confirmLeave(() => _close(force: true)));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.profileEditorTitle),
          leading: IconButton(
            tooltip: l10n.close,
            icon: const Icon(Icons.close_rounded),
            onPressed: _close,
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.only(bottom: Space.xxl * 2),
          children: [
            SizedBox(
              height: _carouselHeight,
              child: ListView.separated(
                controller: _carousel,
                scrollDirection: Axis.horizontal,
                // While creating, extra end padding lets the new card reach
                // the left edge.
                padding: EdgeInsets.fromLTRB(
                  Space.md,
                  0,
                  isNew
                      ? MediaQuery.sizeOf(context).width - _cardWidth
                      : Space.md,
                  0,
                ),
                itemCount: options.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
                itemBuilder: (context, index) {
                  if (index == options.length) {
                    return _NewProfileCard(onTap: _createDraft)
                        .animate(delay: Motion.stagger * index)
                        .fadeIn();
                  }
                  final option = options[index];
                  return ProfileCard(
                        profile: option,
                        scheduled: auto && option.key == scheduled.key,
                        selected: option.key == active.key,
                        editing: option.key == _draft?.key,
                        onTap: () => _pick(option),
                      )
                      .animate(delay: Motion.stagger * index)
                      .fadeIn()
                      .slideX(begin: 0.25, curve: Motion.emphasized);
                },
              ),
            ),
            const SizedBox(height: Space.sm),
            if (_draft case final draft?)
              _CustomProfileSection(
                key: ValueKey(draft.key),
                profile: draft,
                isNew: isNew,
                onChanged: _edit,
                onDelete: () => _delete(draft),
              )
            else
              ListTile(
                leading: const Icon(Icons.lock_outline_rounded),
                title: Text(l10n.presetReadOnly),
                subtitle: Text(l10n.saveAsCustomSubtitle),
                trailing: const Icon(Icons.add_rounded),
                onTap: _createDraft,
              ),
            _Section(title: l10n.criteriaTitle, color: color),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Text(
                l10n.criteriaWeightsNote,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.lightbulb_rounded),
              title: Text(l10n.criteriaLit),
              subtitle: Text(l10n.criteriaLitSubtitle),
              value: profile.prefersLitStreets,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(prefersLitStreets: value))
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.park_rounded),
              title: Text(l10n.criteriaGreen),
              subtitle: Text(l10n.criteriaGreenSubtitle),
              value: profile.prefersGreenery,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(prefersGreenery: value))
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.groups_rounded),
              title: Text(l10n.criteriaBusy),
              subtitle: Text(l10n.criteriaBusySubtitle),
              value: profile.prefersBusyStreets,
              onChanged: editable
                  ? (value) =>
                        _edit(profile.copyWith(prefersBusyStreets: value))
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.stairs_rounded),
              title: Text(l10n.criteriaStairs),
              subtitle: Text(l10n.criteriaStairsSubtitle),
              value: profile.avoidStairs,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(avoidStairs: value))
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.event_seat_rounded),
              title: Text(l10n.criteriaSeat),
              subtitle: Text(l10n.criteriaSeatSubtitle),
              value: profile.prefersSeat,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(prefersSeat: value))
                  : null,
            ),
            SwitchListTile(
              secondary: const Icon(Icons.transfer_within_a_station_rounded),
              title: Text(l10n.criteriaTransfers),
              subtitle: Text(l10n.criteriaTransfersSubtitle),
              value: profile.fewerTransfers,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(fewerTransfers: value))
                  : null,
            ),
            _SliderTile(
              icon: Icons.landscape_rounded,
              title: l10n.criteriaSlope,
              valueLabel: l10n.percentValue(profile.maxSlopePercent.round()),
              value: profile.maxSlopePercent,
              min: 3,
              max: 12,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(maxSlopePercent: value))
                  : null,
            ),
            _SliderTile(
              icon: Icons.timer_outlined,
              title: l10n.criteriaExtraTime,
              valueLabel: l10n.plusMinutes(profile.maxExtraMinutes.round()),
              value: profile.maxExtraMinutes,
              min: 0,
              max: 15,
              onChanged: editable
                  ? (value) => _edit(profile.copyWith(maxExtraMinutes: value))
                  : null,
            ),
            _Section(title: l10n.automationTitle, color: color),
            SwitchListTile(
              secondary: const Icon(Icons.schedule_rounded),
              title: Text(l10n.automationByTime),
              subtitle: Text(
                auto
                    ? l10n.automationByTimeOn(scheduled.label(l10n))
                    : l10n.automationByTimeOff,
              ),
              value: auto,
              onChanged: (value) =>
                  ref.read(autoProfileProvider.notifier).set(enabled: value),
            ),
            // Theme is a system option, unrelated to the night profile.
            _Section(title: l10n.appearanceTitle, color: color),
            const Padding(
              padding: EdgeInsets.fromLTRB(
                Space.md,
                0,
                Space.md,
                Space.xxl * 2,
              ),
              child: ThemeSelector(),
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: () {
                _save();
                _close(force: true);
              },
              icon: Icon(profile.icon),
              label: Text(
                editable
                    ? l10n.saveProfile(profile.label(l10n))
                    : l10n.useProfileNamed(profile.label(l10n)),
              ),
            ),
          ),
        ).animate().fadeIn(delay: Motion.medium).slideY(begin: 1),
      ),
    );
  }

  void _edit(RouteProfile profile) => setState(() {
    _draft = profile;
    _dirty = true;
  });

  /// Selects a card. Leaving a draft with changes asks first.
  void _pick(RouteProfile profile) {
    // An unsaved new profile cannot become active.
    final saved = ref.read(profileOptionsProvider);
    if (!saved.any((p) => p.key == profile.key)) {
      return;
    }
    void apply() {
      setState(() {
        _draft = profile.isCustom ? profile : null;
        _dirty = false;
      });
      ref.read(activeProfileProvider.notifier).choose(profile);
    }

    if (_dirty && profile.key != _draft?.key) {
      unawaited(_confirmLeave(apply));
    } else {
      apply();
    }
  }

  /// New unsaved profile with the current criteria, scrolled to the left.
  void _createDraft() {
    void apply() {
      final l10n = context.l10n;
      final RouteProfile base = _draft ?? ref.read(activeProfileProvider);
      final count = ref.read(customProfilesProvider).length + 1;
      setState(() {
        _draft = base.asCustom(
          customId: 'custom-${DateTime.now().millisecondsSinceEpoch}',
          name: l10n.newProfileName(count),
        );
        _dirty = true;
      });
      _scrollToNew();
    }

    if (_dirty) {
      unawaited(_confirmLeave(apply));
    } else {
      apply();
    }
  }

  /// Brings the new card (last one) to the left edge.
  void _scrollToNew() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_carousel.hasClients) {
        final index = ref.read(profileOptionsProvider).length;
        unawaited(
          _carousel.animateTo(
            index * (_cardWidth + Space.sm),
            duration: Motion.slow,
            curve: Motion.emphasized,
          ),
        );
      }
    });
  }

  void _save() {
    final draft = _draft;
    // Saving only stores the profile; it does not become the active one.
    if (draft != null && _dirty) {
      ref.read(customProfilesProvider.notifier).save(draft);
    }
    _dirty = false;
  }

  void _delete(RouteProfile draft) {
    ref.read(customProfilesProvider.notifier).remove(draft.customId!);
    ref.read(activeProfileProvider.notifier).select(RouteProfileId.balanced);
    setState(() {
      _draft = null;
      _dirty = false;
    });
  }

  /// "Discard changes?" with save, discard and keep editing.
  Future<void> _confirmLeave(VoidCallback then) async {
    final l10n = context.l10n;
    final choice = await showDialog<_LeaveChoice>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.save_outlined),
        title: Text(l10n.unsavedTitle),
        content: Text(l10n.unsavedBody(_draft?.name ?? '')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_LeaveChoice.discard),
            child: Text(l10n.unsavedDiscard),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(_LeaveChoice.keep),
            child: Text(l10n.unsavedKeep),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(_LeaveChoice.save),
            child: Text(l10n.unsavedSave),
          ),
        ],
      ),
    );
    if (!mounted || choice == null || choice == _LeaveChoice.keep) {
      return;
    }
    if (choice == _LeaveChoice.save) {
      _save();
    } else {
      final saved = ref.read(customProfilesProvider);
      setState(() {
        _dirty = false;
        _draft = saved.where((p) => p.key == _draft?.key).firstOrNull;
      });
    }
    then();
  }

  void _close({bool force = false}) {
    if (_dirty && !force) {
      unawaited(_confirmLeave(() => _close(force: true)));
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }
}

enum _LeaveChoice { save, discard, keep }

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.lg,
        Space.md,
        Space.xs,
      ),
      child: Text(
        title,
        style: context.text.titleSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: context.colors.onSurfaceVariant),
              const SizedBox(width: Space.md),
              Expanded(child: Text(title, style: context.text.bodyLarge)),
              AnimatedSwitcher(
                duration: Motion.fast,
                child: Text(
                  valueLabel,
                  key: ValueKey(valueLabel),
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: (max - min).round(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _NewProfileCard extends StatelessWidget {
  const _NewProfileCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      width: 120,
      child: Material(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(Radii.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.lg),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline_rounded, color: colors.primary),
              const SizedBox(height: Space.xs),
              Text(
                context.l10n.newProfile,
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Name, weekly schedules and removal of a custom profile (draft).
class _CustomProfileSection extends ConsumerWidget {
  const _CustomProfileSection({
    super.key,
    required this.profile,
    required this.isNew,
    required this.onChanged,
    required this.onDelete,
  });

  final RouteProfile profile;
  final bool isNew;
  final ValueChanged<RouteProfile> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final color = context.maps.profile(profile.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: TextFormField(
            initialValue: profile.name,
            decoration: InputDecoration(
              labelText: l10n.profileNameLabel,
              prefixIcon: const Icon(Icons.edit_rounded),
            ),
            textCapitalization: TextCapitalization.sentences,
            onChanged: (value) {
              if (value.trim().isNotEmpty) {
                onChanged(profile.copyWith(name: value.trim()));
              }
            },
          ),
        ),
        _Section(title: l10n.scheduleTitle, color: color),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: Text(
            l10n.scheduleSubtitle,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        for (final (index, schedule) in profile.schedules.indexed)
          ListTile(
            leading: Icon(Icons.schedule_rounded, color: color),
            title: Text(schedule.label(l10n)),
            trailing: IconButton(
              tooltip: l10n.scheduleRemove,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => onChanged(
                profile.copyWith(
                  schedules: [...profile.schedules]..removeAt(index),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => unawaited(_addSchedule(context)),
                icon: const Icon(Icons.add_alarm_rounded),
                label: Text(l10n.scheduleAdd),
              ),
              const Spacer(),
              if (!isNew)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.error,
                  ),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.profileDelete),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addSchedule(BuildContext context) async {
    final schedule = await showModalBottomSheet<ProfileSchedule>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _ScheduleSheet(
        exceptId: profile.customId,
        ownName: profile.name ?? '',
        own: profile.schedules,
      ),
    );
    if (schedule != null) {
      onChanged(profile.copyWith(schedules: [...profile.schedules, schedule]));
    }
  }
}

/// Picks weekdays and a time window; refuses windows that collide with
/// another custom profile (or with this profile's own windows).
class _ScheduleSheet extends ConsumerStatefulWidget {
  const _ScheduleSheet({
    required this.exceptId,
    required this.ownName,
    required this.own,
  });

  final String? exceptId;
  final String ownName;
  final List<ProfileSchedule> own;

  @override
  ConsumerState<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends ConsumerState<_ScheduleSheet> {
  final Set<int> _days = {
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
  };
  int _start = 18 * 60;
  int _end = 23 * 60;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schedule = ProfileSchedule(
      weekdays: {..._days},
      startMinute: _start,
      endMinute: _end,
    );
    final conflict = _conflict(schedule);
    final invalid = _days.isEmpty || _start == _end;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.md,
        Space.md,
        Space.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.scheduleAdd, style: context.text.titleLarge),
          const SizedBox(height: Space.md),
          Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            children: [
              for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                FilterChip(
                  label: Text(weekdayShort(day)),
                  selected: _days.contains(day),
                  onSelected: (on) => setState(
                    () => on ? _days.add(day) : _days.remove(day),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Space.md),
          Row(
            children: [
              Expanded(
                child: _TimeButton(
                  label: l10n.scheduleFrom,
                  minute: _start,
                  onPicked: (m) => setState(() => _start = m),
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: _TimeButton(
                  label: l10n.scheduleTo,
                  minute: _end,
                  onPicked: (m) => setState(() => _end = m),
                ),
              ),
            ],
          ),
          if (schedule.crossesMidnight && !invalid)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: Text(
                l10n.scheduleOvernight,
                style: context.text.bodySmall,
              ),
            ),
          if (conflict != null && !invalid)
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: Text(
                l10n.scheduleConflict(conflict),
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: Space.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: invalid || conflict != null
                  ? null
                  : () => Navigator.of(context).pop(schedule),
              child: Text(l10n.scheduleSave),
            ),
          ),
        ],
      ),
    );
  }

  String? _conflict(ProfileSchedule schedule) {
    if (widget.own.any(schedule.overlaps)) {
      return widget.ownName;
    }
    return ref
        .read(customProfilesProvider.notifier)
        .conflictWith(schedule, except: widget.exceptId);
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.label,
    required this.minute,
    required this.onPicked,
  });

  final String label;
  final int minute;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(Sizes.bigButton),
      ),
      onPressed: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
        );
        if (picked != null) {
          onPicked(picked.hour * 60 + picked.minute);
        }
      },
      child: Text('$label ${minuteLabel(minute)}'),
    );
  }
}
