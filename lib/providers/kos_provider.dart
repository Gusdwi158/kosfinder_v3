import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/kos.dart';
import '../repositories/kos_repository.dart';

/// Provider untuk mengelola state daftar kos publik.
class KosProvider extends ChangeNotifier {
  KosProvider({KosRepository? repository})
    : _repository = repository ?? KosRepository();

  final KosRepository _repository;

  List<Kos> _kosList = const [];
  bool _isLoading = false;
  String? _errorMessage;

  /// Daftar kos publik yang telah dimuat.
  List<Kos> get kosList => List.unmodifiable(_kosList);

  /// Bernilai `true` saat permintaan data ke server sedang berlangsung.
  bool get isLoading => _isLoading;

  /// Pesan error dalam Bahasa Indonesia jika permintaan terakhir gagal.
  String? get errorMessage => _errorMessage;

  /// Bernilai `true` jika terdapat pesan error.
  bool get hasError => _errorMessage != null;

  /// Bernilai `true` jika proses muat selesai tanpa error dan daftar kos kosong.
  bool get isEmpty => !_isLoading && !hasError && _kosList.isEmpty;

  /// Memuat ulang daftar kos publik dari repository.
  Future<void> fetchPublicKos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kosList = await _repository.fetchPublicKos();
    } on SocketException catch (e) {
      debugPrint('SOCKET ERROR: $e');
      _errorMessage = 'Gagal terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.';
    } on TimeoutException catch (e) {
      debugPrint('TIMEOUT ERROR: $e');
      _errorMessage = 'Koneksi ke server habis waktu. Periksa koneksi internet Anda lalu coba lagi.';
    } on PostgrestException catch (e) {
      debugPrint(
        'POSTGREST ERROR: message=${e.message}, code=${e.code}, details=${e.details}, hint=${e.hint}',
      );
      _errorMessage = 'Gagal memuat data kos dari server. Silakan coba lagi.';
    } catch (e, stackTrace) {
      debugPrint('UNKNOWN ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');
      _errorMessage = 'Gagal memuat data kos. Periksa koneksi internet Anda lalu coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
