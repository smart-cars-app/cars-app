import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/banner_model.dart';
import '../models/brand_model.dart';
import '../models/car_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/partner_model.dart';
import '../models/user_model.dart';
import 'mock_database.dart';

/// Database/API contract for the entire dealership application.
///
/// Swap [MockAppRepository] for a live backend implementation (e.g., Supabase,
/// Firebase, or REST API) in [appRepositoryProvider] with zero UI changes.
abstract interface class AppRepository {
  List<CarModel> getCars();
  List<CarModel> getLatestCars();
  CarModel? getCarById(String id);
  List<CarModel> getCarsByBrand(String brandId);
  List<BrandModel> getBrands();
  List<BannerModel> getBanners();
  List<PartnerModel> getPartners();
  List<NotificationModel> getNotifications();
  List<OrderModel> getOrders();
  Set<String> getInitialFavoriteCarIds({String? userId});
  UserModel? authenticate({
    required String identifier,
    required String password,
  });
  UserModel registerUser({
    required String name,
    required String phone,
    required String email,
    required String password,
  });
}

/// In-memory database repository backed by [MockDatabase] JSON seed tables.
class MockAppRepository implements AppRepository {
  MockAppRepository()
      : _usersTable = MockDatabase.usersTable
            .map((row) => Map<String, dynamic>.from(row))
            .toList();

  final List<Map<String, dynamic>> _usersTable;

  @override
  List<CarModel> getCars() => List<CarModel>.unmodifiable(
        MockDatabase.carsTable.map(CarModel.fromJson),
      );

  @override
  List<CarModel> getLatestCars() =>
      getCars().where((car) => car.isLatest).toList(growable: false);

  @override
  CarModel? getCarById(String id) {
    for (final row in MockDatabase.carsTable) {
      if (row['id'] == id) return CarModel.fromJson(row);
    }
    return null;
  }

  @override
  List<CarModel> getCarsByBrand(String brandId) => getCars()
      .where((car) => car.brandId == brandId)
      .toList(growable: false);

  @override
  List<BrandModel> getBrands() => List<BrandModel>.unmodifiable(
        MockDatabase.brandsTable.map(BrandModel.fromJson),
      );

  @override
  List<BannerModel> getBanners() => List<BannerModel>.unmodifiable(
        MockDatabase.bannersTable.map(BannerModel.fromJson),
      );

  @override
  List<PartnerModel> getPartners() => List<PartnerModel>.unmodifiable(
        MockDatabase.partnersTable.map(PartnerModel.fromJson),
      );

  @override
  List<NotificationModel> getNotifications() =>
      List<NotificationModel>.unmodifiable(
        MockDatabase.notificationsTable.map(NotificationModel.fromJson),
      );

  @override
  List<OrderModel> getOrders() => List<OrderModel>.unmodifiable(
        MockDatabase.ordersTable.map(OrderModel.fromJson),
      );

  @override
  Set<String> getInitialFavoriteCarIds({String? userId}) {
    final targetUserId = userId ?? 'usr-sa-1001';
    final ids = MockDatabase.favoritesTable
        .where((row) => row['user_id'] == targetUserId)
        .map((row) => row['car_id'] as String)
        .toSet();
    return Set<String>.unmodifiable(ids);
  }

  String _normalizePhone(String input) {
    var digits = input.replaceAll(RegExp(r'[\s\-+]'), '');
    if (digits.startsWith('9665')) {
      digits = '0${digits.substring(3)}';
    } else if (digits.startsWith('5') && digits.length == 9) {
      digits = '0$digits';
    }
    return digits;
  }

  @override
  UserModel? authenticate({
    required String identifier,
    required String password,
  }) {
    final trimmed = identifier.trim().toLowerCase();
    final normalizedPhone = _normalizePhone(identifier.trim());

    for (final row in _usersTable) {
      final rowEmail = (row['email'] as String).toLowerCase();
      final rowPhone = _normalizePhone(row['phone'] as String);
      final matchesUser = trimmed == rowEmail || normalizedPhone == rowPhone;
      if (matchesUser) {
        if (row['password'] == password) {
          return UserModel.fromJson(row);
        }
        return null;
      }
    }

    return null;
  }

  @override
  UserModel registerUser({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) {
    final row = <String, dynamic>{
      'id': 'usr-${DateTime.now().millisecondsSinceEpoch}',
      'name': name.trim(),
      'phone': phone.trim(),
      'email': email.trim(),
      'password': password,
      'is_guest': false,
    };
    _usersTable.add(row);
    return UserModel.fromJson(row);
  }
}

final appRepositoryProvider = Provider<AppRepository>((ref) {
  return MockAppRepository();
});
