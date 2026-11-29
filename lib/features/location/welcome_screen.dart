import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/router.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/location/location_providers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// First launch: terms of use and the location permission. The main action
/// sits at the bottom, within thumb reach.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _accepted = false;
  bool _asking = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Space.lg),
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.directions_walk_rounded,
                      size: 40,
                      color: colors.onPrimaryContainer,
                    ),
                  ).animate().scaleXY(begin: 0.6, curve: Motion.bouncy),
                  const SizedBox(height: Space.md),
                  Text(
                    l10n.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: context.text.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: Space.lg),
                  Text(
                    l10n.termsTitle,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  for (final (icon, text) in [
                    (Icons.my_location_rounded, l10n.termsLocation),
                    (Icons.phone_android_rounded, l10n.termsDevice),
                    (Icons.info_outline_rounded, l10n.termsData),
                    (Icons.mic_none_rounded, l10n.termsVoice),
                  ])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(icon, color: colors.primary),
                      title: Text(text, style: context.text.bodyMedium),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                0,
                Space.md,
                Space.md,
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    value: _accepted,
                    onChanged: (value) =>
                        setState(() => _accepted = value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(l10n.termsAccept),
                  ),
                  const SizedBox(height: Space.sm),
                  SizedBox(
                    width: double.infinity,
                    height: Sizes.bigButton,
                    child: FilledButton.icon(
                      onPressed: _accepted && !_asking ? _continue : null,
                      icon: const Icon(Icons.my_location_rounded),
                      label: Text(l10n.allowLocation),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _continue() async {
    setState(() => _asking = true);
    // Saved first: closing the app during the permission dialog must not
    // bring the terms back on the next launch.
    await ref.read(termsAcceptedProvider.notifier).accept();
    // The real permission is requested; the position itself is simulated.
    await requestLocationPermission();
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }
}
