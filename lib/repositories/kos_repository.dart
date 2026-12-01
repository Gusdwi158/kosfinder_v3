import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk mengakses data kos pada tabel `public.kos` di Supabase.
class KosRepository {
  KosRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabaseClient => _client ?? Supabase.instance.client;

  /// Mengambil seluruh data kos publik yang diurutkan dari `updated_at` terbaru.
  Future<List<Kos>> fetchPublicKos() async {
    final rows = await _supabaseClient
        .from('kos')
        .select()
        .order('updated_at', ascending: false);

    return rows.map(Kos.fromJson).toList();
  }
}
