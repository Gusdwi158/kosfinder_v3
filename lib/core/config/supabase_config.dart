/// Konfigurasi koneksi Supabase yang dibaca dari `--dart-define`.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Mengembalikan `true` jika `SUPABASE_URL` dan `SUPABASE_ANON_KEY` terisi.
  static bool isConfigured({
    String supabaseUrl = url,
    String supabaseAnonKey = anonKey,
  }) {
    return supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
  }
}
