import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/report/presentation/report_screen.dart';
import '../../features/trip/presentation/dashboard_screen.dart';
import '../../features/trip/presentation/trip_detail_screen.dart';
import 'app_routes.dart';
import 'auth_refresh_notifier.dart';
import 'route_error_screen.dart';

/// Provider GoRouter utama aplikasi.
///
/// Aturan sesi:
/// - Halaman dashboard dan perjalanan hanya untuk pengguna yang sudah masuk.
/// - Pengguna yang sudah masuk diarahkan dari beranda dan halaman
///   masuk/daftar ke dashboard.
final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authServiceProvider);
  final refresh = AuthRefreshNotifier(auth.authStateChanges);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = auth.currentUser != null;
      final path = state.uri.path;

      final isProtected =
          path == AppRoutes.dashboard || path.startsWith('/trips');
      final isAuthPage = path == AppRoutes.login ||
          path == AppRoutes.register ||
          path == AppRoutes.forgotPassword;

      if (!loggedIn && isProtected) return AppRoutes.login;
      if (loggedIn && (isAuthPage || path == AppRoutes.home)) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.tripDetailPattern,
        name: AppRoutes.tripDetailName,
        builder: (context, state) =>
            TripDetailScreen(tripId: state.pathParameters['tripId'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.reportPattern,
        name: AppRoutes.reportName,
        builder: (context, state) {
          final carriageNumber = int.tryParse(
            state.pathParameters['carriageNumber'] ?? '',
          );
          if (carriageNumber == null) {
            return RouteErrorScreen(location: state.uri.toString());
          }
          return ReportScreen(
            tripId: state.pathParameters['tripId'] ?? '',
            carriageNumber: carriageNumber,
          );
        },
      ),
    ],
    errorBuilder: (context, state) =>
        RouteErrorScreen(location: state.uri.toString()),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});