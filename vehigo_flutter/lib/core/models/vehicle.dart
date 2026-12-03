enum VehicleStatus {
  tersedia('Tersedia'),
  disewa('Disewa'),
  maintenance('Maintenance');

  const VehicleStatus(this.label);
  final String label;

  static VehicleStatus fromLabel(String? value) {
    for (final status in VehicleStatus.values) {
      if (status.label == value) return status;
    }
    return VehicleStatus.tersedia;
  }
}

enum TransmissionType {
  manual('Manual'),
  matic('Matic');

  const TransmissionType(this.label);
  final String label;

  static TransmissionType fromLabel(String? value) {
    for (final t in TransmissionType.values) {
      if (t.label == value) return t;
    }
    return TransmissionType.matic;
  }
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.brand,
    required this.year,
    required this.plate,
    required this.pricePerDay,
    required this.status,
    required this.transmission,
    required this.seats,
    required this.rating,
    required this.mitra,
    required this.location,
    required this.tint,
    this.mitraId,
  });

  final String id;
  final String name;
  final String brand;
  final int year;
  final String plate;
  final num pricePerDay;
  final VehicleStatus status;
  final TransmissionType transmission;
  final int seats;
  final double rating;
  final String mitra;
  final String location;
  final String tint;
  final String? mitraId;

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      name: (json['name'] as String?) ?? '',
      brand: (json['brand'] as String?) ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      plate: (json['plate'] as String?) ?? '',
      pricePerDay: (json['pricePerDay'] ?? json['price_per_day'] ?? 0) as num,
      status: VehicleStatus.fromLabel(json['status'] as String?),
      transmission: TransmissionType.fromLabel(json['transmission'] as String?),
      seats: (json['seats'] as num?)?.toInt() ?? 4,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      mitra: (json['mitra'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      tint: (json['tint'] as String?) ?? '#30364F',
      mitraId: (json['mitraId'] ?? json['mitra_id']) as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'year': year,
        'plate': plate,
        'pricePerDay': pricePerDay,
        'status': status.label,
        'transmission': transmission.label,
        'seats': seats,
        'rating': rating,
        'mitra': mitra,
        'location': location,
        'tint': tint,
        if (mitraId != null) 'mitraId': mitraId,
      };
}
