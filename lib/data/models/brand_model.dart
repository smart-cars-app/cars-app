import 'package:flutter/foundation.dart';

@immutable
class BrandModel {
  const BrandModel({
    required this.id,
    required this.name,
    required this.englishName,
    required this.logoUrl,
  });

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    return BrandModel(
      id: json['id'] as String,
      name: json['name'] as String,
      englishName: json['english_name'] as String,
      logoUrl: json['logo_url'] as String,
    );
  }

  final String id;
  final String name;
  final String englishName;
  final String logoUrl;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'english_name': englishName,
      'logo_url': logoUrl,
    };
  }

  BrandModel copyWith({
    String? id,
    String? name,
    String? englishName,
    String? logoUrl,
  }) {
    return BrandModel(
      id: id ?? this.id,
      name: name ?? this.name,
      englishName: englishName ?? this.englishName,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BrandModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
