/// Path dan nama route aplikasi.
///
/// Semua route didaftarkan di satu tempat agar tidak ada string path yang
/// tersebar di seluruh kode.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String homeName = 'home';

  static const String login = '/login';
  static const String loginName = 'login';

  static const String register = '/register';
  static const String registerName = 'register';

  static const String forgotPassword = '/forgot-password';
  static const String forgotPasswordName = 'forgot-password';

  static const String dashboard = '/dashboard';
  static const String dashboardName = 'dashboard';

  static const String tripDetailPattern = '/trips/:tripId';
  static const String tripDetailName = 'trip-detail';
  static String tripDetail(String tripId) => '/trips/$tripId';

  static const String reportPattern =
      '/trips/:tripId/carriages/:carriageNumber/report';
  static const String reportName = 'report';
  static String report(String tripId, int carriageNumber) =>
      '/trips/$tripId/carriages/$carriageNumber/report';
}