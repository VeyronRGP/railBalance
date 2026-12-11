import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Widget root aplikasi RailBalance.
///
/// [theme] bersifat opsional dan terutama dipakai oleh test agar tidak
/// bergantung pada pengunduhan font Google Fonts.
class RailBalanceApp extends ConsumerWidget {
  const RailBalanceApp({super.key, this.theme});

  final ThemeData? theme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: theme ?? AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}