import 'package:flutter/foundation.dart';

enum NotificationType {
  newArrival('new_arrival', 'وصول جديد'),
  financingOffer('financing_offer', 'عرض تمويل'),
  priceDrop('price_drop', 'تخفيض سعر'),
  orderUpdate('order_update', 'تحديث طلب');

  const NotificationType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static NotificationType fromDbValue(String value) {
    return NotificationType.values.firstWhere(
      (e) => e.dbValue == value || e.name == value,
      orElse: () => NotificationType.newArrival,
    );
  }
}

@immutable
class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.isRead,
    required this.type,
    this.relatedCarId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['is_read'] as bool,
      type: NotificationType.fromDbValue(json['type'] as String),
      relatedCarId: json['related_car_id'] as String?,
    );
  }

  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isRead;
  final NotificationType type;
  final String? relatedCarId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'timestamp': timestamp.toIso8601String(),
      'is_read': isRead,
      'type': type.dbValue,
      'related_car_id': relatedCarId,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? timestamp,
    bool? isRead,
    NotificationType? type,
    String? relatedCarId,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      relatedCarId: relatedCarId ?? this.relatedCarId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
