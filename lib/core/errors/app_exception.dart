import 'dart:async';
import 'dart:io';

import '../constants/app_constants.dart';

/// Error yang pesannya aman dan layak ditampilkan ke pengguna.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => 'AppException: $message';
}

/// Apakah [error] disebabkan masalah jaringan?
bool isNetworkError(Object error) {
  if (error is SocketException || error is TimeoutException) return true;
  final name = error.runtimeType.toString();
  return name == 'ClientException' || name == '_ClientSocketException';
}

/// Pesan yang layak ditampilkan untuk [error].
String errorMessage(Object error) {
  if (error is AppException) return error.message;
  if (isNetworkError(error)) return AppConstants.networkErrorMessage;
  return AppConstants.genericErrorMessage;
}
