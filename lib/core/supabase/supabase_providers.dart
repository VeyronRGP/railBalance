import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Klien Supabase. Di-override di `main()` setelah Supabase diinisialisasi.
/// Test tidak menyentuh provider ini karena meng-override layanan di atasnya.
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  throw UnimplementedError(
    'supabaseClientProvider harus di-override di main().',
  );
});