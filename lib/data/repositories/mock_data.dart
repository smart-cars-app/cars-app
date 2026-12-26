import '../models/banner_model.dart';
import '../models/brand_model.dart';
import '../models/car_model.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import '../models/partner_model.dart';
import '../models/user_model.dart';
import 'mock_database.dart';

/// Hydrated typed seed data deserialized directly from [MockDatabase] JSON
/// tables via `fromJson`, matching the exact contract of a live database/API.
abstract final class MockData {
  static final UserModel defaultUser =
      UserModel.fromJson(MockDatabase.usersTable.first);

  static final List<BrandModel> brands = List<BrandModel>.unmodifiable(
    MockDatabase.brandsTable.map(BrandModel.fromJson),
  );

  static final List<CarModel> cars = List<CarModel>.unmodifiable(
    MockDatabase.carsTable.map(CarModel.fromJson),
  );

  static final List<BannerModel> banners = List<BannerModel>.unmodifiable(
    MockDatabase.bannersTable.map(BannerModel.fromJson),
  );

  static final List<PartnerModel> partners = List<PartnerModel>.unmodifiable(
    MockDatabase.partnersTable.map(PartnerModel.fromJson),
  );

  static final List<NotificationModel> notifications =
      List<NotificationModel>.unmodifiable(
    MockDatabase.notificationsTable.map(NotificationModel.fromJson),
  );

  static final List<OrderModel> orders = List<OrderModel>.unmodifiable(
    MockDatabase.ordersTable.map(OrderModel.fromJson),
  );
}
