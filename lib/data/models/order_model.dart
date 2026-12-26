import 'package:flutter/foundation.dart';

enum OrderType {
  booking('booking', 'حجز سيارة'),
  financing('financing', 'طلب تمويل');

  const OrderType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static OrderType fromDbValue(String value) {
    return OrderType.values.firstWhere(
      (e) => e.dbValue == value || e.name == value,
      orElse: () => OrderType.booking,
    );
  }
}

enum OrderStatus {
  underReview('under_review', 'قيد المراجعة'),
  confirmed('confirmed', 'مؤكد'),
  completed('completed', 'مكتمل');

  const OrderStatus(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static OrderStatus fromDbValue(String value) {
    return OrderStatus.values.firstWhere(
      (e) => e.dbValue == value || e.name == value,
      orElse: () => OrderStatus.underReview,
    );
  }
}

@immutable
class OrderModel {
  const OrderModel({
    required this.id,
    required this.carId,
    required this.carName,
    required this.carImage,
    required this.type,
    required this.status,
    required this.createdAt,
    required this.totalPriceSar,
    this.partnerName,
    this.downPaymentSar,
    this.months,
    this.monthlyInstallmentSar,
    this.notes,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      carId: json['car_id'] as String,
      carName: json['car_name'] as String,
      carImage: json['car_image'] as String,
      type: OrderType.fromDbValue(json['type'] as String),
      status: OrderStatus.fromDbValue(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      totalPriceSar: (json['total_price_sar'] as num).toDouble(),
      partnerName: json['partner_name'] as String?,
      downPaymentSar: (json['down_payment_sar'] as num?)?.toDouble(),
      months: (json['months'] as num?)?.toInt(),
      monthlyInstallmentSar:
          (json['monthly_installment_sar'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String carId;
  final String carName;
  final String carImage;
  final OrderType type;
  final OrderStatus status;
  final DateTime createdAt;
  final double totalPriceSar;
  final String? partnerName;
  final double? downPaymentSar;
  final int? months;
  final double? monthlyInstallmentSar;
  final String? notes;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'car_id': carId,
      'car_name': carName,
      'car_image': carImage,
      'type': type.dbValue,
      'status': status.dbValue,
      'created_at': createdAt.toIso8601String(),
      'total_price_sar': totalPriceSar,
      'partner_name': partnerName,
      'down_payment_sar': downPaymentSar,
      'months': months,
      'monthly_installment_sar': monthlyInstallmentSar,
      'notes': notes,
    };
  }

  OrderModel copyWith({
    String? id,
    String? carId,
    String? carName,
    String? carImage,
    OrderType? type,
    OrderStatus? status,
    DateTime? createdAt,
    double? totalPriceSar,
    String? partnerName,
    double? downPaymentSar,
    int? months,
    double? monthlyInstallmentSar,
    String? notes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      carId: carId ?? this.carId,
      carName: carName ?? this.carName,
      carImage: carImage ?? this.carImage,
      type: type ?? this.type,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      totalPriceSar: totalPriceSar ?? this.totalPriceSar,
      partnerName: partnerName ?? this.partnerName,
      downPaymentSar: downPaymentSar ?? this.downPaymentSar,
      months: months ?? this.months,
      monthlyInstallmentSar:
          monthlyInstallmentSar ?? this.monthlyInstallmentSar,
      notes: notes ?? this.notes,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
