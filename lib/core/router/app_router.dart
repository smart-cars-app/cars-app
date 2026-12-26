import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/account/presentation/account_screen.dart';
import '../../features/account/presentation/contact_us_screen.dart';
import '../../features/account/presentation/orders_screen.dart';
import '../../features/account/presentation/privacy_policy_screen.dart';
import '../../features/account/presentation/profile_screen.dart';
import '../../features/account/presentation/social_accounts_screen.dart';
import '../../features/account/presentation/terms_conditions_screen.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/cars/presentation/car_details_screen.dart';
import '../../features/cars/presentation/cars_screen.dart';
import '../../features/compare/presentation/compare_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/financing/presentation/financing_calculator_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/shell/main_shell_screen.dart';

abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String cars = '/cars';
  static const String favorites = '/favorites';
  static const String account = '/account';
  static const String search = '/search';
  static const String carDetailsPath = '/car/:id';
  static const String compare = '/compare';
  static const String financing = '/financing';
  static const String notifications = '/notifications';
  static const String accountProfile = '/account/profile';
  static const String accountOrders = '/account/orders';
  static const String accountContact = '/account/contact';
  static const String accountSocial = '/account/social';
  static const String accountPrivacy = '/account/privacy';
  static const String accountTerms = '/account/terms';

  static String carDetails(String id) => '/car/$id';

  static String compareWithCar(String carId) =>
      Uri(path: compare, queryParameters: {'carId': carId}).toString();

  static String financingWithParams({
    required double priceSar,
    String? carId,
  }) {
    final params = <String, String>{
      'price': priceSar.round().toString(),
      'carId': ?carId,
    };
    return Uri(path: financing, queryParameters: params).toString();
  }
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void trigger() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final homeBranchKey = GlobalKey<NavigatorState>(debugLabel: 'homeBranch');
  final carsBranchKey = GlobalKey<NavigatorState>(debugLabel: 'carsBranch');
  final favoritesBranchKey = GlobalKey<NavigatorState>(
    debugLabel: 'favoritesBranch',
  );
  final accountBranchKey = GlobalKey<NavigatorState>(
    debugLabel: 'accountBranch',
  );
  final refreshNotifier = _RouterRefreshNotifier();

  ref.listen<AuthState>(authProvider, (_, _) {
    refreshNotifier.trigger();
  });

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.login,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isAuthenticated = ref.read(authProvider).isAuthenticated;
      final location = state.matchedLocation;
      final isAuthRoute =
          location == AppRoutes.login || location == AppRoutes.register;

      if (!isAuthenticated && !isAuthRoute) {
        return AppRoutes.login;
      }
      if (isAuthenticated && isAuthRoute) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: homeBranchKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: carsBranchKey,
            routes: [
              GoRoute(
                path: AppRoutes.cars,
                name: 'cars',
                builder: (context, state) => const CarsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: favoritesBranchKey,
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                name: 'favorites',
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: accountBranchKey,
            routes: [
              GoRoute(
                path: AppRoutes.account,
                name: 'account',
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.search,
        name: 'search',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.carDetailsPath,
        name: 'carDetails',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => CarDetailsScreen(
          carId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.compare,
        name: 'compare',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => CompareScreen(
          initialCarId: state.uri.queryParameters['carId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.financing,
        name: 'financing',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) {
          final priceParam = state.uri.queryParameters['price'];
          final parsedPrice =
              priceParam != null ? double.tryParse(priceParam) : null;
          return FinancingCalculatorScreen(
            initialPriceSar: parsedPrice,
            initialCarId: state.uri.queryParameters['carId'],
          );
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: 'notifications',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountProfile,
        name: 'accountProfile',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountOrders,
        name: 'accountOrders',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const OrdersScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountContact,
        name: 'accountContact',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const ContactUsScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountSocial,
        name: 'accountSocial',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SocialAccountsScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountPrivacy,
        name: 'accountPrivacy',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountTerms,
        name: 'accountTerms',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TermsConditionsScreen(),
      ),
    ],
  );

  ref.onDispose(() {
    refreshNotifier.dispose();
    router.dispose();
  });

  return router;
});
