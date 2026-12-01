import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';

class _FilterCall {
  const _FilterCall({
    this.searchQuery,
    this.type,
    this.maxPrice,
    this.facilities = const [],
  });

  final String? searchQuery;
  final String? type;
  final int? maxPrice;
  final List<String> facilities;
}

class FakeFilterKosRepository implements KosRepository {
  FakeFilterKosRepository(this._allKos);

  final List<Kos> _allKos;
  final List<_FilterCall> calls = [];

  @override
  Future<List<Kos>> fetchPublicKos({
    String? searchQuery,
    String? type,
    int? maxPrice,
    List<String> facilities = const [],
  }) async {
    calls.add(
      _FilterCall(
        searchQuery: searchQuery,
        type: type,
        maxPrice: maxPrice,
        facilities: List<String>.from(facilities),
      ),
    );

    final normalizedQuery = searchQuery?.trim().toLowerCase() ?? '';
    return _allKos.where((kos) {
      if (normalizedQuery.isNotEmpty) {
        final matchesName = kos.name.toLowerCase().contains(normalizedQuery);
        final matchesArea = kos.area.toLowerCase().contains(normalizedQuery);
        final matchesAddress =
            kos.address.toLowerCase().contains(normalizedQuery);
        if (!matchesName && !matchesArea && !matchesAddress) {
          return false;
        }
      }

      if (type != null && type.isNotEmpty && type != 'Semua') {
        if (kos.type != type) {
          return false;
        }
      }

      if (maxPrice != null && kos.pricePerMonth > maxPrice) {
        return false;
      }

      if (facilities.isNotEmpty) {
        final hasAllFacilities =
            facilities.every((item) => kos.facilities.contains(item));
        if (!hasAllFacilities) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}

Kos _buildKos({
  required String id,
  required String name,
  required String type,
  required String area,
  required String address,
  required int pricePerMonth,
  required List<String> facilities,
}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    name: name,
    type: type,
    area: area,
    address: address,
    pricePerMonth: pricePerMonth,
    totalRooms: 10,
    availableRooms: 4,
    facilities: facilities,
    description: 'Kos nyaman',
    ownerName: 'Bapak Made',
    ownerWhatsapp: '081234567890',
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 10),
  );
}

void main() {
  late List<Kos> sampleKos;
  late FakeFilterKosRepository fakeRepository;
  late KosProvider provider;

  setUp(() {
    sampleKos = [
      _buildKos(
        id: 'kos-1',
        name: 'Kos Harmoni',
        type: 'Putra',
        area: 'Singaraja',
        address: 'Jl. Udayana No. 10',
        pricePerMonth: 1500000,
        facilities: const ['WiFi', 'AC', 'Parkir Motor'],
      ),
      _buildKos(
        id: 'kos-2',
        name: 'Kos Sederhana',
        type: 'Putra',
        area: 'Singaraja',
        address: 'Jl. Ahmad Yani No. 5',
        pricePerMonth: 1500000,
        facilities: const ['WiFi'],
      ),
      _buildKos(
        id: 'kos-3',
        name: 'Kos Melati',
        type: 'Putri',
        area: 'Singaraja',
        address: 'Jl. Dewi Sartika No. 3',
        pricePerMonth: 1500000,
        facilities: const ['WiFi', 'AC'],
      ),
      _buildKos(
        id: 'kos-4',
        name: 'Kos Eksklusif',
        type: 'Putra',
        area: 'Singaraja',
        address: 'Jl. Sudirman No. 8',
        pricePerMonth: 2500000,
        facilities: const ['WiFi', 'AC'],
      ),
      _buildKos(
        id: 'kos-5',
        name: 'Kos Jimbaran',
        type: 'Putra',
        area: 'Jimbaran',
        address: 'Jl. Kampus Unud No. 1',
        pricePerMonth: 1400000,
        facilities: const ['WiFi', 'AC'],
      ),
    ];

    fakeRepository = FakeFilterKosRepository(sampleKos);
    provider = KosProvider(repository: fakeRepository);
  });

  group('KosProvider Filter & Pencarian (T06)', () {
    test('state filter awal kosong dan hasActiveFilters bernilai false', () {
      expect(provider.searchQuery, isEmpty);
      expect(provider.selectedType, isNull);
      expect(provider.maxPrice, isNull);
      expect(provider.selectedFacilities, isEmpty);
      expect(provider.hasActiveFilters, isFalse);
    });

    test(
      'US02-AC1: kombinasi pencarian "singaraja" + Putra + maks 2000000 + WiFi & AC menggunakan logika AND',
      () async {
        await provider.applyFilters(
          searchQuery: '  singaraja  ',
          type: 'Putra',
          maxPrice: 2000000,
          facilities: const ['WiFi', 'AC'],
        );

        expect(provider.searchQuery, 'singaraja');
        expect(provider.selectedType, 'Putra');
        expect(provider.maxPrice, 2000000);
        expect(provider.selectedFacilities, ['WiFi', 'AC']);
        expect(provider.hasActiveFilters, isTrue);

        expect(fakeRepository.calls, hasLength(1));
        expect(fakeRepository.calls.last.searchQuery, 'singaraja');
        expect(fakeRepository.calls.last.type, 'Putra');
        expect(fakeRepository.calls.last.maxPrice, 2000000);
        expect(fakeRepository.calls.last.facilities, ['WiFi', 'AC']);

        expect(provider.kosList, hasLength(1));
        expect(provider.kosList.first.id, 'kos-1');
        expect(provider.kosList.first.name, 'Kos Harmoni');
      },
    );

    test(
      'pencarian teks case-insensitive cocok pada kolom name, area, dan address',
      () async {
        await provider.setSearchQuery('HARMONI');
        expect(provider.kosList.map((k) => k.id), ['kos-1']);

        await provider.setSearchQuery('jimbaran');
        expect(provider.kosList.map((k) => k.id), ['kos-5']);

        await provider.setSearchQuery('dewi sartika');
        expect(provider.kosList.map((k) => k.id), ['kos-3']);
      },
    );

    test(
      'setSearchQuery dan setFilters saling mempertahankan state filter lainnya',
      () async {
        await provider.setSearchQuery('singaraja');
        await provider.setFilters(
          type: 'Putra',
          maxPrice: 2000000,
          facilities: const ['WiFi', 'AC'],
        );

        expect(provider.searchQuery, 'singaraja');
        expect(provider.selectedType, 'Putra');
        expect(provider.maxPrice, 2000000);
        expect(provider.selectedFacilities, ['WiFi', 'AC']);
        expect(provider.kosList.map((k) => k.id), ['kos-1']);
      },
    );

    test('nilai tipe "Semua" dinormalisasi menjadi null', () async {
      await provider.setFilters(type: 'Semua');

      expect(provider.selectedType, isNull);
      expect(provider.hasActiveFilters, isFalse);
      expect(fakeRepository.calls.last.type, isNull);
      expect(provider.kosList, hasLength(sampleKos.length));
    });

    test(
      'US02-AC2: hasil filter kosong menandai isEmpty=true dan resetFilters mengembalikan daftar awal',
      () async {
        await provider.applyFilters(
          searchQuery: 'singaraja',
          type: 'Campur',
          maxPrice: 500000,
          facilities: const ['WiFi', 'AC'],
        );

        expect(provider.hasActiveFilters, isTrue);
        expect(provider.kosList, isEmpty);
        expect(provider.isEmpty, isTrue);

        await provider.resetFilters();

        expect(provider.searchQuery, isEmpty);
        expect(provider.selectedType, isNull);
        expect(provider.maxPrice, isNull);
        expect(provider.selectedFacilities, isEmpty);
        expect(provider.hasActiveFilters, isFalse);
        expect(provider.isEmpty, isFalse);
        expect(provider.kosList, hasLength(sampleKos.length));
        expect(fakeRepository.calls.last.searchQuery, isNull);
        expect(fakeRepository.calls.last.type, isNull);
        expect(fakeRepository.calls.last.maxPrice, isNull);
        expect(fakeRepository.calls.last.facilities, isEmpty);
      },
    );
  });
}
