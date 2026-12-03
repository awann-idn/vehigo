enum OrderStatus {
  belumBayar('Belum Bayar'),
  menungguKonfirmasi('Menunggu Konfirmasi'),
  berlangsung('Berlangsung'),
  selesai('Selesai'),
  denda('Denda'),
  dibatalkan('Dibatalkan'),
  draftWhatsApp('Draft WhatsApp');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromLabel(String? value) {
    for (final status in OrderStatus.values) {
      if (status.label == value) return status;
    }
    return OrderStatus.belumBayar;
  }
}

class Order {
  const Order({
    required this.id,
    required this.code,
    required this.renter,
    required this.vehicle,
    required this.plate,
    required this.start,
    required this.end,
    required this.days,
    required this.total,
    required this.status,
    required this.payment,
    required this.phone,
    this.renterId,
    this.vehicleId,
    this.mitraId,
    this.mitraName,
  });

  final String id;
  final String code;
  final String renter;
  final String vehicle;
  final String plate;
  final String start;
  final String end;
  final int days;
  final num total;
  final OrderStatus status;
  final String payment;
  final String phone;
  final String? renterId;
  final String? vehicleId;
  final String? mitraId;
  final String? mitraName;

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String,
      code: (json['code'] as String?) ?? '',
      renter: (json['renter'] as String?) ?? '',
      vehicle: (json['vehicle'] as String?) ?? '',
      plate: (json['plate'] as String?) ?? '',
      start: (json['start'] as String?) ?? '',
      end: (json['end'] as String?) ?? '',
      days: (json['days'] as num?)?.toInt() ?? 1,
      total: (json['total'] as num?) ?? 0,
      status: OrderStatus.fromLabel(json['status'] as String?),
      payment: (json['payment'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      renterId: (json['renterId'] ?? json['renter_id']) as String?,
      vehicleId: (json['vehicleId'] ?? json['vehicle_id']) as String?,
      mitraId: (json['mitraId'] ?? json['mitra_id']) as String?,
      mitraName: (json['mitraName'] ?? json['mitra_name']) as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'renter': renter,
        'vehicle': vehicle,
        'plate': plate,
        'start': start,
        'end': end,
        'days': days,
        'total': total,
        'status': status.label,
        'payment': payment,
        'phone': phone,
        if (renterId != null) 'renterId': renterId,
        if (vehicleId != null) 'vehicleId': vehicleId,
        if (mitraId != null) 'mitraId': mitraId,
        if (mitraName != null) 'mitraName': mitraName,
      };
}
