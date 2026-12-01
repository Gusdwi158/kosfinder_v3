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
  String _searchQuery = '';
  String? _selectedType;
  int? _maxPrice;
  List<String> _selectedFacilities = const [];

  /// Daftar kos publik yang telah dimuat.
  List<Kos> get kosList => List.unmodifiable(_kosList);

  /// Kata kunci pencarian teks aktif.
  String get searchQuery => _searchQuery;

  /// Tipe kos terpilih (`Putra`, `Putri`, `Campur`), atau `null` untuk semua tipe.
  String? get selectedType => _selectedType;

  /// Batas harga maksimum per bulan, atau `null` jika tidak dibatasi.
  int? get maxPrice => _maxPrice;

  /// Daftar fasilitas terpilih yang wajib dimiliki kos (logika AND).
  List<String> get selectedFacilities => List.unmodifiable(_selectedFacilities);

  /// Bernilai `true` jika ada kata kunci pencarian atau filter yang sedang aktif.
  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedType != null ||
      _maxPrice != null ||
      _selectedFacilities.isNotEmpty;

  /// Bernilai `true` saat permintaan data ke server sedang berlangsung.
  bool get isLoading => _isLoading;

  /// Pesan error dalam Bahasa Indonesia jika permintaan terakhir gagal.
  String? get errorMessage => _errorMessage;

  /// Bernilai `true` jika terdapat pesan error.
  bool get hasError => _errorMessage != null;

  /// Bernilai `true` jika proses muat selesai tanpa error dan daftar kos kosong.
  bool get isEmpty => !_isLoading && !hasError && _kosList.isEmpty;

  /// Memuat ulang daftar kos publik dari repository sesuai filter aktif.
  Future<void> fetchPublicKos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kosList = await _repository.fetchPublicKos(
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        type: _selectedType,
        maxPrice: _maxPrice,
        facilities: _selectedFacilities,
      );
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

  /// Memperbarui kata kunci pencarian teks dan memuat ulang daftar kos.
  Future<void> setSearchQuery(String query) async {
    _searchQuery = query.trim();
    await fetchPublicKos();
  }

  /// Memperbarui filter tipe kos, harga maksimum, dan fasilitas (logika AND),
  /// dengan mempertahankan kata kunci pencarian yang sedang aktif.
  Future<void> setFilters({
    String? type,
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    _selectedType = _normalizeType(type);
    _maxPrice = maxPrice;
    _selectedFacilities = _normalizeFacilities(facilities);
    await fetchPublicKos();
  }

  /// Menerapkan kata kunci pencarian dan seluruh filter secara bersamaan.
  Future<void> applyFilters({
    String? searchQuery,
    String? type,
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    if (searchQuery != null) {
      _searchQuery = searchQuery.trim();
    }
    _selectedType = _normalizeType(type);
    _maxPrice = maxPrice;
    _selectedFacilities = _normalizeFacilities(facilities);
    await fetchPublicKos();
  }

  /// Mengembalikan seluruh filter pencarian ke kondisi awal dan memuat ulang daftar kos.
  Future<void> resetFilters() async {
    _searchQuery = '';
    _selectedType = null;
    _maxPrice = null;
    _selectedFacilities = const [];
    await fetchPublicKos();
  }

  String? _normalizeType(String? type) {
    final trimmed = type?.trim();
    if (trimmed == null || trimmed.isEmpty || trimmed == 'Semua') {
      return null;
    }
    return trimmed;
  }

  List<String> _normalizeFacilities(List<String> facilities) {
    return List.unmodifiable(
      facilities.map((item) => item.trim()).where((item) => item.isNotEmpty),
    );
  }
}
