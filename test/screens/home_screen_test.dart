import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/screens/about_screen.dart';
import 'package:kosfinder/screens/home_screen.dart';
import 'package:kosfinder/widgets/kos_card.dart';
import 'package:provider/provider.dart';

class _FakeKosRepository implements KosRepository {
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
  required String type,
  required String area,
  required int pricePerMonth,
  required int totalRooms,
  required int availableRooms,
}) {
  return Kos(
    id: id,
    ownerId: 'owner-1',
    name: name,
    type: type,
    area: area,
    address: 'Jl. Udayana No. 1',
    pricePerMonth: pricePerMonth,
    totalRooms: totalRooms,
    availableRooms: availableRooms,
    facilities: const ['WiFi', 'AC'],
    description: 'Kos nyaman dekat kampus',
    ownerName: 'Bapak Made',
    ownerWhatsapp: '081234567890',
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 10),
  );
}

Widget _buildTestApp(KosProvider provider) {
  return ChangeNotifierProvider<KosProvider>.value(
    value: provider,
    child: const MaterialApp(
      home: HomeScreen(),
    ),
  );
}

void main() {
  late _FakeKosRepository fakeRepository;
  late KosProvider provider;

  setUp(() {
    fakeRepository = _FakeKosRepository();
    provider = KosProvider(repository: fakeRepository);
  });

  group('HomeScreen', () {
    testWidgets(
      'menampilkan daftar kos menggunakan KosCard, ikon tipe, harga Rp .../bulan, dan badge Penuh',
      (tester) async {
        fakeRepository.result = [
          _buildKos(
            id: 'kos-1',
            name: 'Kos Melati',
            type: 'Putra',
            area: 'Singaraja',
            pricePerMonth: 1500000,
            totalRooms: 10,
            availableRooms: 0,
          ),
          _buildKos(
            id: 'kos-2',
            name: 'Kos Mawar',
            type: 'Putri',
            area: 'Kampus Tengah',
            pricePerMonth: 1200000,
            totalRooms: 8,
            availableRooms: 3,
          ),
          _buildKos(
            id: 'kos-3',
            name: 'Kos Anggrek',
            type: 'Campur',
            area: 'Banyuasri',
            pricePerMonth: 1000000,
            totalRooms: 6,
            availableRooms: 2,
          ),
        ];

        await tester.pumpWidget(_buildTestApp(provider));
        await tester.pumpAndSettle();

        expect(find.byType(KosCard), findsNWidgets(3));
        expect(find.text('Kos Melati'), findsOneWidget);
        expect(find.text('Kos Mawar'), findsOneWidget);
        expect(find.text('Kos Anggrek'), findsOneWidget);

        expect(find.text('Rp 1.500.000/bulan'), findsOneWidget);
        expect(find.text('Rp 1.200.000/bulan'), findsOneWidget);
        expect(find.text('Rp 1.000.000/bulan'), findsOneWidget);

        expect(find.text('Penuh'), findsOneWidget);
        expect(find.text('0 dari 10 kamar'), findsOneWidget);
        expect(find.text('Sisa 3 dari 8 kamar'), findsOneWidget);
        expect(find.text('Sisa 2 dari 6 kamar'), findsOneWidget);

        expect(find.byIcon(Icons.male), findsOneWidget);
        expect(find.byIcon(Icons.female), findsOneWidget);
        expect(find.byIcon(Icons.groups), findsOneWidget);
      },
    );

    testWidgets('menampilkan empty state saat data kos kosong', (tester) async {
      fakeRepository.result = const [];

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada data kos tersedia'), findsOneWidget);
      expect(find.byType(KosCard), findsNothing);
    });

    testWidgets(
      'menampilkan error state Bahasa Indonesia dan tombol Coba Lagi memulihkan data',
      (tester) async {
        fakeRepository.error = const SocketException('No internet');

        await tester.pumpWidget(_buildTestApp(provider));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Gagal terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.',
          ),
          findsOneWidget,
        );
        expect(find.text('Coba Lagi'), findsOneWidget);

        fakeRepository.error = null;
        fakeRepository.result = [
          _buildKos(
            id: 'kos-1',
            name: 'Kos Cendana',
            type: 'Putra',
            area: 'Singaraja',
            pricePerMonth: 1350000,
            totalRooms: 5,
            availableRooms: 2,
          ),
        ];

        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(find.text('Kos Cendana'), findsOneWidget);
        expect(find.text('Coba Lagi'), findsNothing);
      },
    );

    testWidgets('pull-to-refresh memuat ulang daftar kos', (tester) async {
      fakeRepository.result = [
        _buildKos(
          id: 'kos-1',
          name: 'Kos Kamboja',
          type: 'Putri',
          area: 'Singaraja',
          pricePerMonth: 1100000,
          totalRooms: 4,
          availableRooms: 1,
        ),
      ];

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      expect(fakeRepository.fetchCallCount, 1);

      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pumpAndSettle();

      expect(fakeRepository.fetchCallCount, 2);
    });

    testWidgets('tombol info di AppBar menavigasi ke AboutScreen', (
      tester,
    ) async {
      fakeRepository.result = const [];

      await tester.pumpWidget(_buildTestApp(provider));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.info_outline));
      await tester.pumpAndSettle();

      expect(find.byType(AboutScreen), findsOneWidget);
      expect(
        find.text('2415051076 - I Kadek Agus Dwi Adnyana'),
        findsOneWidget,
      );
    });
  });
}
