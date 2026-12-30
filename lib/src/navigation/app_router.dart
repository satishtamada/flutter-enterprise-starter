import 'package:feature_authentication/feature_authentication.dart';
import 'package:feature_dashboard/feature_dashboard.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_enterprise_starter/src/navigation/exit_confirmation_scope.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => ExitConfirmationScope(
          child: DashboardShell(
            currentIndex: navigationShell.currentIndex,
            onDestinationSelected: navigationShell.goBranch,
            child: navigationShell,
          ),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const _ProfileRoutePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/authentication',
        builder: (context, state) => ExitConfirmationScope(
          child: AuthenticationPage(
            onAuthenticated: () {
              print("logged in");
              context.go('/profile');
            },
          ),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);

  return router;
});

class _ProfileRoutePage extends ConsumerWidget {
  const _ProfileRoutePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final user = session.asData?.value;
    return ProfilePage(
      fullName: user?.fullName,
      username: user?.username,
      email: user?.email,
      gender: user?.gender,
      imageUrl: user?.imageUrl,
      isLoading: session.isLoading,
      onSignIn: () => context.go('/authentication'),
      onSignOut: () => ref.read(authSessionProvider.notifier).logout(),
    );
  }
}
