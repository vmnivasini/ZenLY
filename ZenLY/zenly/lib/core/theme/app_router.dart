import 'package:go_router/go_router.dart';
import '../../features/auth/ui/splash_screen.dart';
import '../../features/auth/ui/login_screen.dart';
import '../../features/auth/ui/register_screen.dart';
import '../../features/profile/ui/main_screen.dart';
import '../../features/profile/ui/settings_screen.dart';
import '../../features/workspaces/ui/workspace_details_screen.dart';

import '../../features/workspaces/data/workspace_model.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainScreen(),
    ), // Changed HomeScreen to MainScreen
    GoRoute(
      path: '/workspace_details',
      builder: (context, state) {
        final workspace = state.extra as Workspace;
        return WorkspaceDetailsScreen(workspace: workspace);
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
