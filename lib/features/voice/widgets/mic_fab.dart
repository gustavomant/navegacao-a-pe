import 'dart:async';

import 'package:caminhar/core/l10n.dart';
import 'package:caminhar/core/theme.dart';
import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/voice/voice_providers.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Microphone button. Tap to talk; long press to type a command (fallback
/// for noisy rooms or when speech recognition is unavailable).
class MicFab extends ConsumerWidget {
  const MicFab({super.key, this.mini = false});

  final bool mini;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voice = ref.watch(voiceProvider);
    final listening = voice.status == VoiceStatus.listening;
    final size = mini ? Sizes.touchTarget : Sizes.fab;
    final colors = context.colors;
    return Semantics(
      button: true,
      label: context.l10n.micSemantics,
      child: SizedBox.square(
        dimension: size + Space.xl,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (listening) ...[
              _Ring(size: size, level: voice.level, delay: Duration.zero),
              _Ring(size: size, level: voice.level, delay: Motion.medium),
            ],
            AnimatedScale(
              scale: listening ? 1.08 + voice.level * 0.12 : 1,
              duration: Motion.fast,
              curve: Motion.bouncy,
              child: Material(
                color: listening ? colors.error : colors.primary,
                shape: const CircleBorder(),
                elevation: 6,
                shadowColor: colors.primary.withValues(alpha: 0.5),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => unawaited(
                    ref.read(voiceProvider.notifier).toggleListening(),
                  ),
                  onLongPress: () => unawaited(_typeCommand(context, ref)),
                  child: SizedBox.square(
                    dimension: size,
                    child: AnimatedSwitcher(
                      duration: Motion.fast,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        listening ? Icons.stop_rounded : Icons.mic_rounded,
                        key: ValueKey(listening),
                        color: listening ? colors.onError : colors.onPrimary,
                        size: mini ? 24 : 30,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _typeCommand(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.keyboard_rounded),
        title: Text(context.l10n.typeCommandTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: context.l10n.typeCommandHint),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(context.l10n.send),
          ),
        ],
      ),
    );
    controller.dispose();
    if (text != null && text.trim().isNotEmpty) {
      ref.read(voiceProvider.notifier).handleText(text);
    }
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.level, required this.delay});

  final double size;
  final double level;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.error.withValues(alpha: 0.25 + level * 0.2),
          ),
        )
        .animate(onPlay: (controller) => controller.repeat(), delay: delay)
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.7, 1.7),
          duration: Motion.slow * 2,
          curve: Curves.easeOut,
        )
        .fadeOut(duration: Motion.slow * 2);
  }
}
