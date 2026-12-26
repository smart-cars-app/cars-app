import 'package:flutter/foundation.dart';

/// Standard Arabic fuel type labels supported across the app.
abstract final class CarFuelTypes {
  static const String petrol = 'بنزين';
  static const String diesel = 'ديزل';
  static const String hybrid = 'هايبرد';
  static const String electric = 'كهرباء';

  static const List<String> all = [petrol, diesel, hybrid, electric];
}

/// Standard Arabic vehicle condition labels.
abstract final class CarConditions {
  static const String brandNew = 'جديدة';
  static const String used = 'مستعملة';

  static const List<String> all = [brandNew, used];
}

@immutable
class CarModel {
  const CarModel({
    required this.id,
    required this.name,
    required this.brandId,
    required this.brandName,
    required this.modelYear,
    required this.priceSar,
    required this.fuelType,
    required this.transmission,
    required this.engine,
    required this.mileage,
    required this.condition,
    required this.mainImage,
    required this.images360,
    required this.features,
    required this.description,
    required this.isLatest,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'] as String,
      name: json['name'] as String,
      brandId: json['brand_id'] as String,
      brandName: json['brand_name'] as String,
      modelYear: (json['model_year'] as num).toInt(),
      priceSar: (json['price_sar'] as num).toDouble(),
      fuelType: json['fuel_type'] as String,
      transmission: json['transmission'] as String,
      engine: json['engine'] as String,
      mileage: (json['mileage'] as num).toInt(),
      condition: json['condition'] as String,
      mainImage: json['main_image'] as String,
      images360: List<String>.unmodifiable(
        (json['images_360'] as List<dynamic>).cast<String>(),
      ),
      features: List<String>.unmodifiable(
        (json['features'] as List<dynamic>).cast<String>(),
      ),
      description: json['description'] as String,
      isLatest: json['is_latest'] as bool,
    );
  }

  final String id;
  final String name;
  final String brandId;
  final String brandName;
  final int modelYear;
  final double priceSar;
  final String fuelType;
  final String transmission;
  final String engine;
  final int mileage;
  final String condition;
  final String mainImage;
  final List<String> images360;
  final List<String> features;
  final String description;
  final bool isLatest;

  bool get isNew => condition == CarConditions.brandNew;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand_id': brandId,
      'brand_name': brandName,
      'model_year': modelYear,
      'price_sar': priceSar,
      'fuel_type': fuelType,
      'transmission': transmission,
      'engine': engine,
      'mileage': mileage,
      'condition': condition,
      'main_image': mainImage,
      'images_360': images360,
      'features': features,
      'description': description,
      'is_latest': isLatest,
    };
  }

  CarModel copyWith({
    String? id,
    String? name,
    String? brandId,
    String? brandName,
    int? modelYear,
    double? priceSar,
    String? fuelType,
    String? transmission,
    String? engine,
    int? mileage,
    String? condition,
    String? mainImage,
    List<String>? images360,
    List<String>? features,
    String? description,
    bool? isLatest,
  }) {
    return CarModel(
      id: id ?? this.id,
      name: name ?? this.name,
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      modelYear: modelYear ?? this.modelYear,
      priceSar: priceSar ?? this.priceSar,
      fuelType: fuelType ?? this.fuelType,
      transmission: transmission ?? this.transmission,
      engine: engine ?? this.engine,
      mileage: mileage ?? this.mileage,
      condition: condition ?? this.condition,
      mainImage: mainImage ?? this.mainImage,
      images360: images360 ?? this.images360,
      features: features ?? this.features,
      description: description ?? this.description,
      isLatest: isLatest ?? this.isLatest,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CarModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
