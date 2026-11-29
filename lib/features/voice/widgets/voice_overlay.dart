import 'dart:math' as math;

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/voice/voice_providers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Floating card with the live transcript and the assistant reply, shown on
/// top of every screen (voice is also an output, not only an input).
class VoiceOverlay extends ConsumerWidget {
  const VoiceOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voice = ref.watch(voiceProvider);
    final visible = voice.status != VoiceStatus.idle;
    return Stack(
      children: [
        child,
        Positioned(
          left: Space.md,
          right: Space.md,
          top: MediaQuery.paddingOf(context).top + Space.sm,
          child: AnimatedSwitcher(
            duration: Motion.medium,
            switchInCurve: Motion.emphasized,
            switchOutCurve: Motion.standard,
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(
                begin: const Offset(0, -0.6),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: visible
                ? _VoiceCard(key: ValueKey(voice.status), voice: voice)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

class _VoiceCard extends ConsumerWidget {
  const _VoiceCard({super.key, required this.voice});

  final VoiceState voice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final listening = voice.status == VoiceStatus.listening;
    final colors = context.colors;
    return Material(
      color: colors.inverseSurface,
      elevation: 12,
      borderRadius: BorderRadius.circular(Radii.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.lg),
        onTap: ref.read(voiceProvider.notifier).dismiss,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Row(
            children: [
              if (listening)
                _Waveform(level: voice.level)
              else
                Icon(Icons.assistant_rounded, color: colors.inversePrimary)
                    .animate()
                    .scale(curve: Motion.bouncy, duration: Motion.medium),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      listening
                          ? (voice.transcript.isEmpty
                                ? l10n.voiceListening
                                : '“${voice.transcript}”')
                          : voice.reply,
                      style: context.text.titleMedium?.copyWith(
                        color: colors.onInverseSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (!listening && voice.transcript.isNotEmpty)
                      Text(
                        l10n.voiceYouSaid(voice.transcript),
                        style: context.text.bodySmall?.copyWith(
                          color: colors.onInverseSurface.withValues(alpha: 0.7),
                        ),
                      ),
                    if (listening)
                      Text(
                        l10n.voiceHint,
                        style: context.text.bodySmall?.copyWith(
                          color: colors.onInverseSurface.withValues(alpha: 0.7),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Waveform extends StatefulWidget {
  const _Waveform({required this.level});

  final double level;

  @override
  State<_Waveform> createState() => _WaveformState();
}

class _WaveformState extends State<_Waveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.slow,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.colors.inversePrimary;
    return SizedBox(
      width: 36,
      height: 32,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 5; i++)
              Container(
                width: 4,
                height:
                    6 +
                    22 *
                        (0.25 + widget.level * 0.75) *
                        (0.5 +
                            0.5 *
                                math.sin(
                                  _controller.value * 2 * math.pi + i * 1.3,
                                )),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
