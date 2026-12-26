import 'package:flutter/foundation.dart';

@immutable
class PartnerModel {
  const PartnerModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.logoUrl,
    required this.minAprPercent,
    required this.maxTenureMonths,
    required this.tagline,
  });

  factory PartnerModel.fromJson(Map<String, dynamic> json) {
    return PartnerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      shortName: json['short_name'] as String,
      logoUrl: json['logo_url'] as String,
      minAprPercent: (json['min_apr_percent'] as num).toDouble(),
      maxTenureMonths: (json['max_tenure_months'] as num).toInt(),
      tagline: json['tagline'] as String,
    );
  }

  final String id;
  final String name;
  final String shortName;
  final String logoUrl;
  final double minAprPercent;
  final int maxTenureMonths;
  final String tagline;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'short_name': shortName,
      'logo_url': logoUrl,
      'min_apr_percent': minAprPercent,
      'max_tenure_months': maxTenureMonths,
      'tagline': tagline,
    };
  }

  PartnerModel copyWith({
    String? id,
    String? name,
    String? shortName,
    String? logoUrl,
    double? minAprPercent,
    int? maxTenureMonths,
    String? tagline,
  }) {
    return PartnerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      logoUrl: logoUrl ?? this.logoUrl,
      minAprPercent: minAprPercent ?? this.minAprPercent,
      maxTenureMonths: maxTenureMonths ?? this.maxTenureMonths,
      tagline: tagline ?? this.tagline,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PartnerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
