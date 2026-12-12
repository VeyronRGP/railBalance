import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

/// Menjalankan [action] dan mengubah error Supabase/jaringan menjadi
/// [AppException] dengan pesan Bahasa Indonesia.
Future<T> guardSupabase<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on AppException {
    rethrow;
  } on PostgrestException catch (e) {
    throw AppException(_postgrestMessage(e));
  } catch (e) {
    if (isNetworkError(e)) {
      throw const AppException(AppConstants.networkErrorMessage);
    }
    rethrow;
  }
}

String _postgrestMessage(PostgrestException e) {
  switch (e.code) {
    case '42501':
      return 'Kamu tidak memiliki izin untuk tindakan ini.';
    case '23503':
    case '23514':
    case 'P0001':
      return e.message;
    case '23505':
      return 'Data sudah ada.';
    default:
      return AppConstants.genericErrorMessage;
  }
}