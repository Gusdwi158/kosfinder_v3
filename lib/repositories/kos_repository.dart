import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';

/// Repository untuk mengakses data kos pada tabel `public.kos` di Supabase.
class KosRepository {
  KosRepository({SupabaseClient? client}) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabaseClient => _client ?? Supabase.instance.client;

  /// Mengambil data kos publik yang diurutkan dari `updated_at` terbaru
  /// dengan dukungan pencarian teks dan filter opsional (logika AND).
  Future<List<Kos>> fetchPublicKos({
    String? searchQuery,
    String? type,
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    var queryBuilder = _supabaseClient.from('kos').select();

    final trimmedQuery = searchQuery?.trim() ?? '';
    if (trimmedQuery.isNotEmpty) {
      // Hindari karakter pemisah sintaks PostgREST `.or(...)`.
      final sanitizedQuery =
          trimmedQuery.replaceAll(RegExp(r'[(),]'), ' ').trim();
      if (sanitizedQuery.isNotEmpty) {
        queryBuilder = queryBuilder.or(
          'name.ilike.%$sanitizedQuery%,'
          'area.ilike.%$sanitizedQuery%,'
          'address.ilike.%$sanitizedQuery%',
        );
      }
    }

    if (type != null && type.isNotEmpty && type != 'Semua') {
      queryBuilder = queryBuilder.eq('type', type);
    }

    if (maxPrice != null) {
      queryBuilder = queryBuilder.lte('price_per_month', maxPrice);
    }

    final selectedFacilities = facilities
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    if (selectedFacilities.isNotEmpty) {
      queryBuilder = queryBuilder.contains('facilities', selectedFacilities);
    }

    final rows = await queryBuilder.order('updated_at', ascending: false);

    return rows.map(Kos.fromJson).toList();
  }
}
