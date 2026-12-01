import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FakeKosRepository implements KosRepository {
  List<Kos> result = const [];
  Object? error;
  int fetchCallCount = 0;

  @override
  Future<List<Kos>> fetchPublicKos() async {
    fetchCallCount++;
    if (error != null) {
      throw error!;
    }
    return result;
  }
}

Kos _buildKos({
  required String id,
  required String name,
  required int availableRooms,
  required DateTime updatedAt,
}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    name: name,
    type: 'Putra',
    area: 'Singaraja',
    address: 'Jl. Udayana No. 1',
    pricePerMonth: 1500000,
    totalRooms: 10,
    availableRooms: availableRooms,
    facilities: const ['WiFi', 'AC'],
    description: 'Kos nyaman dekat kampus',
    ownerName: 'Bapak Made',
    ownerWhatsapp: '081234567890',
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: updatedAt,
  );
}

void main() {
  late FakeKosRepository fakeRepository;
  late KosProvider provider;

  setUp(() {
    fakeRepository = FakeKosRepository();
    provider = KosProvider(repository: fakeRepository);
  });

  group('KosProvider', () {
    test('state awal tidak loading, daftar kosong, dan tanpa error', () {
      expect(provider.isLoading, isFalse);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.hasError, isFalse);
      expect(provider.isEmpty, isTrue);
    });

    test('sukses memuat daftar kos dan mengelola state loading', () async {
      final kosTerbaru = _buildKos(
        id: 'kos-2',
        name: 'Kos Melati',
        availableRooms: 0,
        updatedAt: DateTime.utc(2026, 1, 10),
      );
      final kosLama = _buildKos(
        id: 'kos-1',
        name: 'Kos Mawar',
        availableRooms: 3,
        updatedAt: DateTime.utc(2026, 1, 5),
      );
      fakeRepository.result = [kosTerbaru, kosLama];

      final loadingHistory = <bool>[];
      provider.addListener(() {
        loadingHistory.add(provider.isLoading);
      });

      await provider.fetchPublicKos();

      expect(fakeRepository.fetchCallCount, 1);
      expect(loadingHistory, [true, false]);
      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.isEmpty, isFalse);
      expect(provider.kosList, hasLength(2));
      expect(provider.kosList.first.name, 'Kos Melati');
      expect(provider.kosList.first.isFull, isTrue);
      expect(provider.kosList.last.name, 'Kos Mawar');
      expect(provider.kosList.last.isFull, isFalse);
    });

    test('data kosong menghasilkan daftar kosong tanpa error', () async {
      fakeRepository.result = const [];

      await provider.fetchPublicKos();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.kosList, isEmpty);
      expect(provider.isEmpty, isTrue);
    });

    test('SocketException menghasilkan pesan error koneksi Bahasa Indonesia', () async {
      fakeRepository.error = const SocketException('Failed host lookup');

      await provider.fetchPublicKos();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, isNotNull);
      expect(
        provider.errorMessage,
        contains('Periksa koneksi internet Anda'),
      );
      expect(provider.isEmpty, isFalse);
    });

    test('TimeoutException menghasilkan pesan error koneksi Bahasa Indonesia', () async {
      fakeRepository.error = TimeoutException('Connection timed out');

      await provider.fetchPublicKos();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, isNotNull);
      expect(
        provider.errorMessage,
        contains('habis waktu'),
      );
    });

    test('PostgrestException menghasilkan pesan error server Bahasa Indonesia', () async {
      fakeRepository.error = const PostgrestException(message: 'Server error');

      await provider.fetchPublicKos();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, isNotNull);
      expect(
        provider.errorMessage,
        contains('Gagal memuat data kos dari server'),
      );
    });

    test('error umum dapat dipulihkan saat fetchPublicKos dipanggil ulang', () async {
      fakeRepository.error = Exception('Unexpected error');

      await provider.fetchPublicKos();

      expect(provider.hasError, isTrue);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, contains('Gagal memuat data kos'));

      fakeRepository.error = null;
      fakeRepository.result = [
        _buildKos(
          id: 'kos-1',
          name: 'Kos Pemulihan',
          availableRooms: 2,
          updatedAt: DateTime.utc(2026, 1, 12),
        ),
      ];

      await provider.fetchPublicKos();

      expect(provider.isLoading, isFalse);
      expect(provider.hasError, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.kosList, hasLength(1));
      expect(provider.kosList.first.name, 'Kos Pemulihan');
    });
  });
}
