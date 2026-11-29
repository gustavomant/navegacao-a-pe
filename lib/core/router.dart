import 'package:caminhar/core/tokens.dart';
import 'package:caminhar/features/bus/bus_detail_screen.dart';
import 'package:caminhar/features/bus/bus_screen.dart';
import 'package:caminhar/features/demo/demo_link_screen.dart';
import 'package:caminhar/features/home/home_screen.dart';
import 'package:caminhar/features/location/location_providers.dart';
import 'package:caminhar/features/location/welcome_screen.dart';
import 'package:caminhar/features/navigation/navigation_screen.dart';
import 'package:caminhar/features/navigation/orientation_screen.dart';
import 'package:caminhar/features/profiles/profile_editor_screen.dart';
import 'package:caminhar/features/routes/routes_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const routes = '/routes';
  static const profile = '/profile';
  static const orientation = '/orientation';
  static const navigate = '/navigate';
  static const navigateWarning = '/navigate?warning=1';
  static const bus = '/bus';
  static const demo = '/demo';
  static const welcome = '/welcome';

  static String busDetail(String id) => '/bus/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    // First launch: terms of use and location permission. Demo links skip it.
    redirect: (context, state) {
      final path = state.uri.path;
      if (ref.read(termsAcceptedProvider) ||
          path == AppRoutes.welcome ||
          path == AppRoutes.demo) {
        return null;
      }
      return AppRoutes.welcome;
    },
    routes: [
      GoRoute(
        path: AppRoutes.welcome,
        pageBuilder: (context, state) => _page(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _page(state, const HomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.routes,
        pageBuilder: (context, state) => _page(state, const RoutesScreen()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) =>
            _page(state, const ProfileEditorScreen(), vertical: true),
      ),
      GoRoute(
        path: AppRoutes.orientation,
        pageBuilder: (context, state) =>
            _page(state, const OrientationScreen()),
      ),
      GoRoute(
        path: AppRoutes.navigate,
        pageBuilder: (context, state) => _page(
          state,
          NavigationScreen(
            jumpToWarning: state.uri.queryParameters['warning'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.bus,
        pageBuilder: (context, state) => _page(state, const BusScreen()),
        routes: [
          GoRoute(
            path: ':id',
            pageBuilder: (context, state) => _page(
              state,
              BusDetailScreen(busId: state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.demo,
        pageBuilder: (context, state) => _page(
          state,
          DemoLinkScreen(params: state.uri.queryParameters),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Shared-axis style transition: fade through with a soft scale/slide.
CustomTransitionPage<void> _page(
  GoRouterState state,
  Widget child, {
  bool vertical = false,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: Motion.page,
    reverseTransitionDuration: Motion.medium,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Motion.emphasized,
        reverseCurve: Motion.standard,
      );
      final outgoing = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Motion.standard,
      );
      final offset = vertical ? const Offset(0, 0.12) : const Offset(0.08, 0);
      return FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.6).animate(outgoing),
        child: ScaleTransition(
          scale: Tween<double>(begin: 1, end: 0.96).animate(outgoing),
          child: FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween(begin: offset, end: Offset.zero).animate(curved),
              child: child,
            ),
          ),
        ),
      );
    },
    child: child,
  );
}
