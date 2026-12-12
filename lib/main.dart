import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/config_error_app.dart';
import 'core/config/app_config.dart';
import 'core/supabase/supabase_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final configProblem = config.validate();
  if (configProblem != null) {
    runApp(ConfigErrorApp(message: configProblem));
    return;
  }

  try {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
    );
  } catch (_) {
    runApp(
      const ConfigErrorApp(
        message: 'Gagal menginisialisasi Supabase. Periksa URL dan key di '
            'env.json.',
      ),
    );
    return;
  }

  runApp(
    ProviderScope(
      // Pemuatan ulang dilakukan pengguna lewat tombol "Coba lagi".
      retry: (retryCount, error) => null,
      overrides: [
        supabaseClientProvider.overrideWithValue(Supabase.instance.client),
      ],
      child: const RailBalanceApp(),
    ),
  );
}