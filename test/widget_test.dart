import 'package:cars_app/core/theme/theme_provider.dart';
import 'package:cars_app/core/utils/currency_formatter.dart';
import 'package:cars_app/data/models/banner_model.dart';
import 'package:cars_app/data/models/brand_model.dart';
import 'package:cars_app/data/models/car_model.dart';
import 'package:cars_app/data/models/notification_model.dart';
import 'package:cars_app/data/models/order_model.dart';
import 'package:cars_app/data/models/partner_model.dart';
import 'package:cars_app/data/models/user_model.dart';
import 'package:cars_app/data/repositories/mock_data.dart';
import 'package:cars_app/data/repositories/mock_database.dart';
import 'package:cars_app/features/auth/providers/auth_provider.dart';
import 'package:cars_app/features/cars/providers/selected_brand_filter_provider.dart';
import 'package:cars_app/features/favorites/providers/favorites_provider.dart';
import 'package:cars_app/features/notifications/providers/notifications_provider.dart';
import 'package:cars_app/features/orders/providers/orders_provider.dart';
import 'package:cars_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpFrames(WidgetTester tester, {int steps = 10}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _loginWithPreFilledDemoUser(WidgetTester tester) async {
  final submitBtn = find.byKey(const ValueKey('login_submit_button'));
  await tester.ensureVisible(submitBtn);
  await tester.tap(submitBtn);
  await _pumpFrames(tester, steps: 10);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('CurrencyFormatter & Database-Ready JSON Models', () {
    test('formats SAR amounts cleanly with commas and Arabic symbol', () {
      expect(formatSar(145000), '145,000 ر.س');
      expect(formatSar(125000), '125,000 ر.س');
      expect(CurrencyFormatter.formatMonthlySar(2150), '2,150 ر.س / شهرياً');
    });

    test('round-trips all 7 models through fromJson/toJson cleanly', () {
      final car = CarModel.fromJson(MockDatabase.carsTable.first);
      expect(CarModel.fromJson(car.toJson()), car);

      final brand = BrandModel.fromJson(MockDatabase.brandsTable.first);
      expect(BrandModel.fromJson(brand.toJson()), brand);

      final partner = PartnerModel.fromJson(MockDatabase.partnersTable.first);
      expect(PartnerModel.fromJson(partner.toJson()), partner);

      final banner = BannerModel.fromJson(MockDatabase.bannersTable.first);
      expect(BannerModel.fromJson(banner.toJson()), banner);

      final notif =
          NotificationModel.fromJson(MockDatabase.notificationsTable.first);
      expect(NotificationModel.fromJson(notif.toJson()), notif);

      final order = OrderModel.fromJson(MockDatabase.ordersTable.first);
      expect(OrderModel.fromJson(order.toJson()), order);

      final user = UserModel.fromJson(MockDatabase.usersTable.first);
      expect(UserModel.fromJson(user.toJson()), user);
    });

    test('hydrates full realistic Saudi market dataset from MockDatabase', () {
      expect(MockData.cars.length, greaterThanOrEqualTo(8));
      expect(MockData.brands.length, greaterThanOrEqualTo(8));
      expect(MockData.banners.length, inInclusiveRange(3, 5));
      expect(MockData.partners.length, 6);
      expect(MockData.notifications.length, greaterThanOrEqualTo(4));
      expect(
        MockData.orders.any((o) => o.type == OrderType.booking),
        isTrue,
      );
      expect(
        MockData.orders.any((o) => o.type == OrderType.financing),
        isTrue,
      );
    });
  });

  group('Riverpod Providers, ThemeMode & Seeded Demo State', () {
    test('themeModeProvider defaults to dark and toggles to light cleanly', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.dark);
      container.read(themeModeProvider.notifier).toggleTheme();
      expect(container.read(themeModeProvider), ThemeMode.light);
      container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
      expect(container.read(themeModeProvider), ThemeMode.dark);
    });

    test('favorites, notifications, brand filter, auth DB login, and orders', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final favNotifier = container.read(favoritesProvider.notifier);
      expect(container.read(favoritesProvider).length, 2);
      expect(favNotifier.isFavorite('car-toyota-camry-2026'), isTrue);
      favNotifier.toggleFavorite('car-toyota-camry-2026');
      expect(favNotifier.isFavorite('car-toyota-camry-2026'), isFalse);

      expect(container.read(unreadNotificationsCountProvider), 3);
      container.read(notificationsProvider.notifier).markAllAsRead();
      expect(container.read(unreadNotificationsCountProvider), 0);

      container.read(selectedBrandFilterProvider.notifier).selectBrand('lexus');
      expect(container.read(selectedBrandFilterProvider), 'lexus');
      container.read(selectedBrandFilterProvider.notifier).clear();
      expect(container.read(selectedBrandFilterProvider), isNull);

      final badLogin = container.read(authProvider.notifier).login(
            identifier: MockDatabase.demoUserPhone,
            password: 'wrongpassword',
          );
      expect(badLogin, isFalse);

      final goodLogin = container.read(authProvider.notifier).login(
            identifier: MockDatabase.demoUserEmail,
            password: MockDatabase.demoUserPassword,
          );
      expect(goodLogin, isTrue);
      expect(container.read(authProvider).user?.name, 'عبدالله العتيبي');

      final initialOrders = container.read(ordersProvider).length;
      expect(initialOrders, 4);
      final car = MockData.cars.first;
      container.read(ordersProvider.notifier).addBookingOrder(
            car: car,
            customerName: 'فيصل الحربي',
            customerPhone: '0559998887',
            preferredDate: DateTime(2026, 12, 30),
          );
      container.read(ordersProvider.notifier).addFinancingOrder(
            car: car,
            partnerName: 'مصرف الراجحي',
            downPaymentSar: 12950,
            months: 60,
            monthlyInstallmentSar: 2378,
          );
      expect(container.read(ordersProvider).length, initialOrders + 2);
    });
  });

  group('End-to-End Dark & Light Mode + App Flows', () {
    testWidgets(
      'launches on reference-styled Dark Login, toggles Light/Dark, logs in and completes Booking',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const ProviderScope(child: CarsApp()));
        await tester.pumpAndSettle();

        final directionality = tester.widget<Directionality>(
          find.byType(Directionality).first,
        );
        expect(directionality.textDirection, TextDirection.rtl);

        // Verify reference-inspired Login screen elements in Dark Mode.
        expect(find.text('النخبة'), findsOneWidget);
        expect(find.text('أهلاً بعودتك!'), findsOneWidget);
        expect(find.text('الدخول السريع'), findsOneWidget);
        expect(find.text('فتح حساب'), findsOneWidget);
        expect(find.text('اتصل بنا'), findsOneWidget);
        expect(find.text('دخول كزائر'), findsOneWidget);
        expect(find.text('نهاري'), findsOneWidget);

        // Toggle Light Mode directly from Login screen and verify switch.
        await tester.tap(find.byKey(const ValueKey('login_theme_toggle_button')));
        await tester.pumpAndSettle();
        expect(find.text('ليلي'), findsOneWidget);

        // Toggle back to Dark Mode.
        await tester.tap(find.byKey(const ValueKey('login_theme_toggle_button')));
        await tester.pumpAndSettle();
        expect(find.text('نهاري'), findsOneWidget);

        await _loginWithPreFilledDemoUser(tester);

        expect(find.text('مرحباً، عبدالله العتيبي'), findsOneWidget);

        // Toggle theme from Home header too.
        await tester.tap(find.byKey(const ValueKey('home_theme_toggle_button')));
        await _pumpFrames(tester, steps: 4);
        await tester.tap(find.byKey(const ValueKey('home_theme_toggle_button')));
        await _pumpFrames(tester, steps: 4);

        // Open Notifications and clear unread badge.
        await tester.tap(find.byKey(const ValueKey('home_notifications_bell')));
        await _pumpFrames(tester);
        await tester.tap(find.text('تحديد الكل كمقروء'));
        await _pumpFrames(tester, steps: 4);
        await tester.tap(find.byType(BackButton));
        await _pumpFrames(tester);
        expect(find.text('3'), findsNothing);

        // Search filter flow.
        await tester.tap(find.text('ابحث عن سيارتك المفضلة...'));
        await _pumpFrames(tester);
        await tester.enterText(
          find.byKey(const ValueKey('search_query_field')),
          'كامري',
        );
        await _pumpFrames(tester, steps: 4);
        expect(find.text('عرض النتائج (1)'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await _pumpFrames(tester);

        // Switch to Cars tab -> open Car Details -> rotate 360° -> book.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('السيارات'),
          ),
        );
        await _pumpFrames(tester);
        await tester.tap(find.text('تويوتا كامري GLE هايبرد').first);
        await _pumpFrames(tester);

        await tester.drag(
          find.byKey(const ValueKey('car_360_gesture_area')),
          const Offset(80, 0),
        );
        await _pumpFrames(tester, steps: 3);
        expect(find.text('0°'), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey('car_details_book_now_button')),
        );
        await _pumpFrames(tester);
        await tester.tap(find.byKey(const ValueKey('booking_confirm_button')));
        await _pumpFrames(tester);
        expect(find.text('تم استلام طلب الحجز بنجاح'), findsOneWidget);
        await tester.tap(find.text('عرض طلباتي'));
        await _pumpFrames(tester);
        expect(find.text('طلباتي'), findsOneWidget);
      },
    );

    testWidgets(
      'verifies Comparison, Financing Calculator, Favorites, Account Dark/Light Switch & Logout',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const ProviderScope(child: CarsApp()));
        await tester.pumpAndSettle();
        await _loginWithPreFilledDemoUser(tester);

        // Go to Cars tab and test Car Comparison (/compare).
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('السيارات'),
          ),
        );
        await _pumpFrames(tester);

        await tester.tap(find.text('مقارنة السيارات'));
        await _pumpFrames(tester);
        await tester.tap(find.byKey(const ValueKey('compare_slot_1')));
        await _pumpFrames(tester);
        await tester.tap(find.text('تويوتا كامري GLE هايبرد').first);
        await _pumpFrames(tester);
        await tester.tap(find.byKey(const ValueKey('compare_slot_2')));
        await _pumpFrames(tester);
        await tester.tap(find.text('هيونداي النترا سمارت').first);
        await _pumpFrames(tester);
        await tester.tap(find.byKey(const ValueKey('compare_now_button')));
        await _pumpFrames(tester);
        expect(find.text('VS'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await _pumpFrames(tester);

        // Test SAR Financing Calculator (/financing).
        await tester.tap(find.text('حاسبة التمويل'));
        await _pumpFrames(tester);
        expect(find.text('2,205 ر.س'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await _pumpFrames(tester);

        // Test Pre-seeded Favorites.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('المفضلة'),
          ),
        );
        await _pumpFrames(tester);
        expect(find.text('المفضلة (2)'), findsOneWidget);

        // Test Account tab, Dark/Light mode switch & Logout.
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('حسابي'),
          ),
        );
        await _pumpFrames(tester);
        expect(find.text('الوضع الليلي (Dark Mode)'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('account_theme_switch')));
        await _pumpFrames(tester, steps: 4);
        expect(find.text('المظهر النهاري مُفعّل حالياً'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('account_logout_button')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const ValueKey('account_logout_button')));
        await _pumpFrames(tester);
        await tester.tap(
          find.byKey(const ValueKey('confirm_logout_dialog_button')),
        );
        await _pumpFrames(tester);
        expect(find.text('أهلاً بعودتك!'), findsOneWidget);
      },
    );
  });
}
