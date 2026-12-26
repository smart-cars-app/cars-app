import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../cars/presentation/widgets/car_card.dart';
import '../../cars/providers/selected_brand_filter_provider.dart';
import '../providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final favoriteCars = ref.watch(favoriteCarsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: Text(
          favoriteCars.isEmpty
              ? 'المفضلة'
              : 'المفضلة (${favoriteCars.length})',
        ),
      ),
      body: favoriteCars.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: colors.primarySoft,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Icon(
                        Icons.favorite_outline_rounded,
                        size: 46,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'لا توجد سيارات في المفضلة حالياً',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'احفظ السيارات التي تهمك للرجوع إليها بسهولة ومقارنة أسعارها وعروض التمويل الخاصة بها.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 220,
                      child: ElevatedButton.icon(
                        key: const ValueKey('favorites_browse_cars_button'),
                        onPressed: () {
                          ref
                              .read(selectedBrandFilterProvider.notifier)
                              .clear();
                          context.go(AppRoutes.cars);
                        },
                        icon: const Icon(Icons.directions_car_rounded),
                        label: const Text('تصفح السيارات'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: favoriteCars.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final car = favoriteCars[index];
                return CarCard(
                  car: car,
                  onFavoriteToggle: () {
                    ref.read(favoritesProvider.notifier).toggleFavorite(car.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: const Text('تمت الإزالة من المفضلة'),
                          action: SnackBarAction(
                            label: 'تراجع',
                            onPressed: () {
                              ref
                                  .read(favoritesProvider.notifier)
                                  .toggleFavorite(car.id);
                            },
                          ),
                        ),
                      );
                  },
                );
              },
            ),
    );
  }
}
