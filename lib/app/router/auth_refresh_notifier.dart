import 'dart:async';

import 'package:flutter/foundation.dart';

/// Memberi tahu GoRouter agar mengevaluasi ulang `redirect` setiap kali
/// status masuk/keluar berubah (termasuk saat sesi berakhir).
class AuthRefreshNotifier extends ChangeNotifier {
  AuthRefreshNotifier(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}