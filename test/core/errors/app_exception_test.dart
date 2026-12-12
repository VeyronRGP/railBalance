import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rail_balance/core/constants/app_constants.dart';
import 'package:rail_balance/core/errors/app_exception.dart';

void main() {
  group('isNetworkError', () {
    test('mengenali SocketException dan TimeoutException', () {
      expect(isNetworkError(const SocketException('gagal')), isTrue);
      expect(isNetworkError(TimeoutException('lama')), isTrue);
    });

    test('error lain bukan error jaringan', () {
      expect(isNetworkError(StateError('x')), isFalse);
      expect(isNetworkError(const AppException('x')), isFalse);
    });
  });

  group('errorMessage', () {
    test('AppException memakai pesannya sendiri', () {
      expect(errorMessage(const AppException('Pesan khusus')), 'Pesan khusus');
    });

    test('error jaringan memakai pesan jaringan', () {
      expect(
        errorMessage(const SocketException('gagal')),
        AppConstants.networkErrorMessage,
      );
    });

    test('error lain memakai pesan umum', () {
      expect(errorMessage(StateError('x')), AppConstants.genericErrorMessage);
    });
  });
}