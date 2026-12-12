import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/app/config_error_app.dart';

void main() {
  testWidgets('menampilkan pesan konfigurasi dan perintah yang benar', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ConfigErrorApp(message: 'SUPABASE_URL belum diisi.'),
    );

    expect(find.text('Konfigurasi belum lengkap'), findsOneWidget);
    expect(find.text('SUPABASE_URL belum diisi.'), findsOneWidget);
    expect(
      find.text('flutter run --dart-define-from-file=env.json'),
      findsOneWidget,
    );
  });
}