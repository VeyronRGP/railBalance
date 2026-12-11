import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/report/presentation/report_screen.dart';
import '../../features/trip/presentation/dashboard_screen.dart';
import '../../features/trip/presentation/trip_detail_screen.dart';
import 'app_routes.dart';
import 'route_error_screen.dart';

/// Provider GoRouter utama aplikasi.
///
/// Route baru ditambahkan di daftar `routes` seiring batch berikutnya.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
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

  ref.onDispose(router.dispose);
  return router;
});