import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/models/car_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/app_repository.dart';

/// Manages customer vehicle bookings and auto-financing requests across the app.
class OrdersNotifier extends Notifier<List<OrderModel>> {
  int _sequence = 100;

  @override
  List<OrderModel> build() {
    return ref.read(appRepositoryProvider).getOrders();
  }

  String _generateOrderId() {
    _sequence += 1;
    final year = DateTime.now().year;
    final suffix = (8500 + _sequence).toString();
    return 'ORD-$year-$suffix';
  }

  /// Creates and stores a new car booking order at the top of the list.
  OrderModel addBookingOrder({
    required CarModel car,
    required String customerName,
    required String customerPhone,
    required DateTime preferredDate,
    String? notes,
  }) {
    final formattedDate = DateFormat('yyyy/MM/dd', 'en_US').format(
      preferredDate,
    );
    final trimmedNotes = notes?.trim() ?? '';
    final summaryBuffer = StringBuffer()
      ..write('العميل: ${customerName.trim()} (${customerPhone.trim()})')
      ..write(' • التاريخ المفضل: $formattedDate');
    if (trimmedNotes.isNotEmpty) {
      summaryBuffer.write(' • $trimmedNotes');
    }

    final newOrder = OrderModel(
      id: _generateOrderId(),
      carId: car.id,
      carName: '${car.name} ${car.modelYear}',
      carImage: car.mainImage,
      type: OrderType.booking,
      status: OrderStatus.underReview,
      createdAt: DateTime.now(),
      totalPriceSar: car.priceSar,
      notes: summaryBuffer.toString(),
    );

    state = [newOrder, ...state];
    return newOrder;
  }

  /// Creates and stores a new auto-financing request order at the top of the list.
  OrderModel addFinancingOrder({
    CarModel? car,
    double? customPriceSar,
    required String partnerName,
    required double downPaymentSar,
    required int months,
    required double monthlyInstallmentSar,
    String? customerName,
    String? customerPhone,
    double? monthlySalarySar,
    String? notes,
  }) {
    final effectivePrice = car?.priceSar ?? customPriceSar ?? 0;
    final effectiveCarName = car != null
        ? '${car.name} ${car.modelYear}'
        : 'طلب تمويل سيارة مخصص';
    final effectiveCarImage = car?.mainImage ??
        'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?auto=format&fit=crop&w=1200&q=80';

    final detailsParts = <String>[];
    if (customerName != null && customerName.trim().isNotEmpty) {
      detailsParts.add('العميل: ${customerName.trim()}');
    }
    if (customerPhone != null && customerPhone.trim().isNotEmpty) {
      detailsParts.add('الجوال: ${customerPhone.trim()}');
    }
    if (monthlySalarySar != null && monthlySalarySar > 0) {
      detailsParts.add('الراتب الشهري: ${monthlySalarySar.round()} ر.س');
    }
    if (notes != null && notes.trim().isNotEmpty) {
      detailsParts.add(notes.trim());
    }

    final newOrder = OrderModel(
      id: _generateOrderId(),
      carId: car?.id ?? 'custom-financing',
      carName: effectiveCarName,
      carImage: effectiveCarImage,
      type: OrderType.financing,
      status: OrderStatus.underReview,
      createdAt: DateTime.now(),
      totalPriceSar: effectivePrice,
      partnerName: partnerName,
      downPaymentSar: downPaymentSar,
      months: months,
      monthlyInstallmentSar: monthlyInstallmentSar,
      notes: detailsParts.isEmpty ? null : detailsParts.join(' • '),
    );

    state = [newOrder, ...state];
    return newOrder;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<OrderModel>>(
  OrdersNotifier.new,
);
