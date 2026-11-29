import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// System back button for screens opened with `context.go` (no history):
/// pops when something is below, otherwise goes to [target] instead of
/// closing the app. [target] matches the screen's own back arrow.
class BackTo extends StatelessWidget {
  const BackTo({super.key, required this.target, required this.child});

  final String target;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) {
        return;
      }
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(target);
      }
    },
    child: child,
  );
}
