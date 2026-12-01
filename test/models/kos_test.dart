import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/utils/formatters.dart';
import 'package:kosfinder/models/kos.dart';

void main() {
  group('Kos model', () {
    final sampleJson = <String, dynamic>{
      'id': '11111111-1111-1111-1111-111111111111',
      'owner_id': '22222222-2222-2222-2222-222222222222',
      'name': 'Kos Melati Singaraja',
      'type': 'Putra',
      'area': 'Singaraja',
      'address': 'Jl. Ahmad Yani No. 10',
      'price_per_month': 1500000,
      'total_rooms': 10,
      'available_rooms': 3,
      'facilities': ['WiFi', 'AC'],
      'description': 'Dekat kampus Undiksha',
      'owner_name': 'Budi Santoso',
      'owner_whatsapp': '081234567890',
      'created_at': '2026-12-01T01:00:00.000Z',
      'updated_at': '2026-12-01T02:00:00.000Z',
    };

    test('fromJson and toJson match Supabase kos table columns', () {
      final kos = Kos.fromJson(sampleJson);

      expect(kos.id, sampleJson['id']);
      expect(kos.ownerId, sampleJson['owner_id']);
      expect(kos.name, 'Kos Melati Singaraja');
      expect(kos.type, 'Putra');
      expect(kos.area, 'Singaraja');
      expect(kos.address, 'Jl. Ahmad Yani No. 10');
      expect(kos.pricePerMonth, 1500000);
      expect(kos.totalRooms, 10);
      expect(kos.availableRooms, 3);
      expect(kos.facilities, ['WiFi', 'AC']);
      expect(kos.description, 'Dekat kampus Undiksha');
      expect(kos.ownerName, 'Budi Santoso');
      expect(kos.ownerWhatsapp, '081234567890');
      expect(kos.createdAt, DateTime.parse('2026-12-01T01:00:00.000Z'));
      expect(kos.updatedAt, DateTime.parse('2026-12-01T02:00:00.000Z'));

      final encoded = kos.toJson();
      expect(encoded.keys.toSet(), {
        'id',
        'owner_id',
        'name',
        'type',
        'area',
        'address',
        'price_per_month',
        'total_rooms',
        'available_rooms',
        'facilities',
        'description',
        'owner_name',
        'owner_whatsapp',
        'created_at',
        'updated_at',
      });
      expect(encoded['price_per_month'], 1500000);
      expect(encoded['available_rooms'], 3);
      expect(encoded['facilities'], ['WiFi', 'AC']);
    });

    test('isFull returns true when available_rooms == 0 and false otherwise', () {
      final availableKos = Kos.fromJson(sampleJson);
      expect(availableKos.isFull, isFalse);

      final fullKos = Kos.fromJson({
        ...sampleJson,
        'available_rooms': 0,
      });
      expect(fullKos.isFull, isTrue);
    });
  });

  group('formatters', () {
    test('formatRupiahPerMonth formats prices as Rp .../bulan', () {
      expect(formatRupiahPerMonth(1500000), 'Rp 1.500.000/bulan');
      expect(formatRupiahPerMonth(750000), 'Rp 750.000/bulan');
      expect(formatRupiahPerMonth(0), 'Rp 0/bulan');
      expect(formatRupiahPerMonth(12500000), 'Rp 12.500.000/bulan');
    });

    test('normalizeWhatsappNumber converts 08... to 628... and builds wa.me URI', () {
      expect(normalizeWhatsappNumber('081234567890'), '6281234567890');
      expect(normalizeWhatsappNumber('+62 812-3456-7890'), '6281234567890');
      expect(normalizeWhatsappNumber('6281234567890'), '6281234567890');
      expect(
        buildWhatsappUri('081234567890').toString(),
        'https://wa.me/6281234567890',
      );
    });
  });
}
