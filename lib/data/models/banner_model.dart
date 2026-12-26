import 'package:flutter/foundation.dart';

@immutable
class BannerModel {
  const BannerModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.imageUrl,
    required this.ctaText,
    this.targetCarId,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      badgeText: json['badge_text'] as String,
      imageUrl: json['image_url'] as String,
      ctaText: json['cta_text'] as String,
      targetCarId: json['target_car_id'] as String?,
    );
  }

  final String id;
  final String title;
  final String subtitle;
  final String badgeText;
  final String imageUrl;
  final String ctaText;
  final String? targetCarId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'badge_text': badgeText,
      'image_url': imageUrl,
      'cta_text': ctaText,
      'target_car_id': targetCarId,
    };
  }

  BannerModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? badgeText,
    String? imageUrl,
    String? ctaText,
    String? targetCarId,
  }) {
    return BannerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      badgeText: badgeText ?? this.badgeText,
      imageUrl: imageUrl ?? this.imageUrl,
      ctaText: ctaText ?? this.ctaText,
      targetCarId: targetCarId ?? this.targetCarId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BannerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
