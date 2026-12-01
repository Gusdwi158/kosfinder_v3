import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos.dart';
import 'package:kosfinder/screens/kos_detail_screen.dart';

Kos _buildKos({
  int availableRooms = 3,
  int totalRooms = 10,
  String ownerWhatsapp = '081234567890',
  List<String> facilities = const ['WiFi', 'AC', 'Kamar Mandi Dalam'],
  String description = 'Dekat kampus Undiksha, lingkungan tenang.',
}) {
  return Kos(
    id: 'kos-1',
    ownerId: 'owner-1',
    name: 'Kos Melati Singaraja',
    type: 'Putra',
    area: 'Singaraja',
    address: 'Jl. Ahmad Yani No. 10, Singaraja',
    pricePerMonth: 1500000,
    totalRooms: totalRooms,
    availableRooms: availableRooms,
    facilities: facilities,
    description: description,
    ownerName: 'Bapak Made',
    ownerWhatsapp: ownerWhatsapp,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 10),
  );
}

void main() {
  group('KosDetailScreen', () {
    testWidgets(
      'menampilkan informasi lengkap kos tanpa badge Penuh saat kamar tersedia',
      (tester) async {
        final kos = _buildKos(availableRooms: 3, totalRooms: 10);

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kos),
          ),
        );

        expect(find.text('Kos Melati Singaraja'), findsOneWidget);
        expect(find.text('Kos Putra'), findsOneWidget);
        expect(find.text('Singaraja'), findsOneWidget);
        expect(find.text('Jl. Ahmad Yani No. 10, Singaraja'), findsOneWidget);
        expect(find.text('Rp 1.500.000/bulan'), findsOneWidget);
        expect(find.text('3 dari 10 kamar tersedia'), findsOneWidget);
        expect(find.text('WiFi'), findsOneWidget);
        expect(find.text('AC'), findsOneWidget);
        expect(find.text('Kamar Mandi Dalam'), findsOneWidget);
        expect(
          find.text('Dekat kampus Undiksha, lingkungan tenang.'),
          findsOneWidget,
        );
        expect(find.text('Bapak Made'), findsOneWidget);
        expect(find.text('081234567890'), findsOneWidget);
        expect(find.text('Penuh'), findsNothing);
      },
    );

    testWidgets('menampilkan badge Penuh saat available_rooms == 0', (
      tester,
    ) async {
      final kos = _buildKos(availableRooms: 0, totalRooms: 10);

      await tester.pumpWidget(
        MaterialApp(
          home: KosDetailScreen(kos: kos),
        ),
      );

      expect(find.text('Penuh'), findsOneWidget);
      expect(find.text('0 dari 10 kamar tersedia'), findsOneWidget);
    });

    testWidgets(
      'tombol Salin Nomor menyalin nomor ke clipboard dan menampilkan SnackBar',
      (tester) async {
        String? copiedText;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (call) async {
              if (call.method == 'Clipboard.setData') {
                final args = call.arguments as Map<dynamic, dynamic>;
                copiedText = args['text'] as String?;
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(SystemChannels.platform, null);
        });

        final kos = _buildKos(ownerWhatsapp: '081234567890');

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(kos: kos),
          ),
        );

        final copyButton = find.text('Salin Nomor');
        await tester.ensureVisible(copyButton);
        await tester.tap(copyButton);
        await tester.pump();

        expect(copiedText, '081234567890');
        expect(find.text('Nomor WhatsApp disalin'), findsOneWidget);
      },
    );

    testWidgets(
      'tombol Hubungi via WhatsApp membuka https://wa.me/62... dengan nomor ternormalisasi',
      (tester) async {
        Uri? launchedUri;
        final kos = _buildKos(ownerWhatsapp: '081234567890');

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(
              kos: kos,
              launchExternalUrl: (uri) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        );

        final waButton = find.text('Hubungi via WhatsApp');
        await tester.ensureVisible(waButton);
        await tester.tap(waButton);
        await tester.pump();

        expect(launchedUri, Uri.parse('https://wa.me/6281234567890'));
      },
    );

    testWidgets(
      'menampilkan SnackBar error jika gagal membuka WhatsApp',
      (tester) async {
        final kos = _buildKos(ownerWhatsapp: '081234567890');

        await tester.pumpWidget(
          MaterialApp(
            home: KosDetailScreen(
              kos: kos,
              launchExternalUrl: (_) async => false,
            ),
          ),
        );

        final waButton = find.text('Hubungi via WhatsApp');
        await tester.ensureVisible(waButton);
        await tester.tap(waButton);
        await tester.pump();

        expect(
          find.text(
            'Gagal membuka WhatsApp. Pastikan WhatsApp terpasang di perangkat Anda.',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
