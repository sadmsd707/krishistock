import '../../core/constants/app_constants.dart';

class Reservation {
  const Reservation({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.farmerPhone,
    required this.shopId,
    required this.productId,
    required this.qty,
    required this.unitPrice,
    required this.code,
    required this.status,
    required this.createdAt,
    required this.validTill,
  });

  final String id;
  final String farmerId;
  final String farmerName;
  final String farmerPhone;
  final String shopId;
  final String productId;
  final int qty;
  final double unitPrice;
  final String code;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime validTill;

  bool get isExpiredByClock =>
      status == ReservationStatus.active && DateTime.now().isAfter(validTill);

  ReservationStatus effectiveStatus([DateTime? now]) {
    if (status == ReservationStatus.active &&
        (now ?? DateTime.now()).isAfter(validTill)) {
      return ReservationStatus.expired;
    }
    return status;
  }

  Duration remainingTime([DateTime? now]) {
    final diff = validTill.difference(now ?? DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  double get totalAmount => qty * unitPrice;

  Reservation copyWith({
    String? id,
    String? farmerId,
    String? farmerName,
    String? farmerPhone,
    String? shopId,
    String? productId,
    int? qty,
    double? unitPrice,
    String? code,
    ReservationStatus? status,
    DateTime? createdAt,
    DateTime? validTill,
  }) {
    return Reservation(
      id: id ?? this.id,
      farmerId: farmerId ?? this.farmerId,
      farmerName: farmerName ?? this.farmerName,
      farmerPhone: farmerPhone ?? this.farmerPhone,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      qty: qty ?? this.qty,
      unitPrice: unitPrice ?? this.unitPrice,
      code: code ?? this.code,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      validTill: validTill ?? this.validTill,
    );
  }
}
