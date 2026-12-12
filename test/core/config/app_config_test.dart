import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/core/config/app_config.dart';

String _jwtWithRole(String role) {
  String encode(Map<String, Object?> data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');

  return '${encode({'alg': 'HS256'})}.${encode({'role': role})}.signature';
}

void main() {
  const url = 'https://abcdefgh.supabase.co';

  test('konfigurasi kosong ditolak', () {
    const config = AppConfig(supabaseUrl: '', supabasePublishableKey: '');
    expect(config.validate(), isNotNull);
  });

  test('url bukan https ditolak', () {
    const config = AppConfig(
      supabaseUrl: 'http://abcdefgh.supabase.co',
      supabasePublishableKey: 'sb_publishable_abc',
    );
    expect(config.validate(), contains('https'));
  });

  test('publishable key diterima', () {
    const config = AppConfig(
      supabaseUrl: url,
      supabasePublishableKey: 'sb_publishable_abc',
    );
    expect(config.validate(), isNull);
  });

  test('anon key (JWT role anon) diterima', () {
    final config = AppConfig(
      supabaseUrl: url,
      supabasePublishableKey: _jwtWithRole('anon'),
    );
    expect(config.validate(), isNull);
  });

  test('secret key ditolak', () {
    const config = AppConfig(
      supabaseUrl: url,
      supabasePublishableKey: 'sb_secret_abc',
    );
    expect(config.validate(), contains('rahasia'));
  });

  test('service_role key (JWT) ditolak', () {
    final config = AppConfig(
      supabaseUrl: url,
      supabasePublishableKey: _jwtWithRole('service_role'),
    );
    expect(config.validate(), contains('rahasia'));
  });
}