/// Model data kos yang merepresentasikan baris pada tabel `public.kos`.
class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.type,
    required this.area,
    required this.address,
    required this.pricePerMonth,
    required this.totalRooms,
    required this.availableRooms,
    required this.facilities,
    required this.description,
    required this.ownerName,
    required this.ownerWhatsapp,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String type;
  final String area;
  final String address;
  final int pricePerMonth;
  final int totalRooms;
  final int availableRooms;
  final List<String> facilities;
  final String description;
  final String ownerName;
  final String ownerWhatsapp;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Mengembalikan `true` jika tidak ada kamar tersedia (`available_rooms == 0`).
  bool get isFull => availableRooms <= 0;

  factory Kos.fromJson(Map<String, dynamic> json) {
    return Kos(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      area: json['area'] as String,
      address: json['address'] as String,
      pricePerMonth: (json['price_per_month'] as num).toInt(),
      totalRooms: (json['total_rooms'] as num).toInt(),
      availableRooms: (json['available_rooms'] as num).toInt(),
      facilities: (json['facilities'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
      description: json['description'] as String? ?? '',
      ownerName: json['owner_name'] as String,
      ownerWhatsapp: json['owner_whatsapp'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'type': type,
      'area': area,
      'address': address,
      'price_per_month': pricePerMonth,
      'total_rooms': totalRooms,
      'available_rooms': availableRooms,
      'facilities': facilities,
      'description': description,
      'owner_name': ownerName,
      'owner_whatsapp': ownerWhatsapp,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}
