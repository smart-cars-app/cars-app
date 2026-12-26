import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/car_model.dart';
import '../../../data/repositories/app_repository.dart';
import '../providers/selected_brand_filter_provider.dart';
import 'widgets/car_card.dart';

enum _CarsSortOption {
  latest('الأحدث'),
  lowestPrice('الأقل سعراً'),
  highestPrice('الأعلى سعراً');

  const _CarsSortOption(this.label);

  final String label;
}

class CarsScreen extends ConsumerStatefulWidget {
  const CarsScreen({super.key});

  @override
  ConsumerState<CarsScreen> createState() => _CarsScreenState();
}

class _CarsScreenState extends ConsumerState<CarsScreen> {
  _CarsSortOption _selectedSort = _CarsSortOption.latest;

  List<CarModel> _sortCars(List<CarModel> cars) {
    final sorted = List<CarModel>.from(cars);
    switch (_selectedSort) {
      case _CarsSortOption.latest:
        sorted.sort((a, b) {
          final yearCompare = b.modelYear.compareTo(a.modelYear);
          if (yearCompare != 0) return yearCompare;
          if (a.isLatest == b.isLatest) return 0;
          return a.isLatest ? -1 : 1;
        });
      case _CarsSortOption.lowestPrice:
        sorted.sort((a, b) => a.priceSar.compareTo(b.priceSar));
      case _CarsSortOption.highestPrice:
        sorted.sort((a, b) => b.priceSar.compareTo(a.priceSar));
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final repository = ref.watch(appRepositoryProvider);
    final selectedBrandId = ref.watch(selectedBrandFilterProvider);
    final brands = repository.getBrands();
    final filteredCars = selectedBrandId == null
        ? repository.getCars()
        : repository.getCarsByBrand(selectedBrandId);
    final displayedCars = _sortCars(filteredCars);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('السيارات'),
        actions: [
          IconButton(
            key: const ValueKey('cars_search_icon_button'),
            tooltip: 'بحث',
            onPressed: () => context.push(AppRoutes.search),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // Quick Tool Pills & Brand Filter Bar
          Container(
            color: colors.surface,
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _QuickActionPill(
                          icon: Icons.compare_arrows_rounded,
                          label: 'مقارنة السيارات',
                          accentColor: colors.primary,
                          backgroundColor: colors.primarySoft,
                          onTap: () => context.push(AppRoutes.compare),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickActionPill(
                          icon: Icons.calculate_rounded,
                          label: 'حاسبة التمويل',
                          accentColor: AppColors.warmAmber,
                          backgroundColor: colors.amberSoft,
                          onTap: () => context.push(AppRoutes.financing),
                        ),
                      ),
                    ],
                  ),
                ),

                // Brand filter strip synced with selectedBrandFilterProvider
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      ChoiceChip(
                        label: const Text('الكل'),
                        selected: selectedBrandId == null,
                        showCheckmark: false,
                        selectedColor: colors.primary,
                        backgroundColor: colors.surfaceMuted,
                        side: BorderSide(
                          color: selectedBrandId == null
                              ? colors.primary
                              : colors.border,
                        ),
                        labelStyle: textTheme.labelMedium?.copyWith(
                          color: selectedBrandId == null
                              ? Colors.white
                              : colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) {
                          ref
                              .read(selectedBrandFilterProvider.notifier)
                              .clear();
                        },
                      ),
                      ...brands.map((brand) {
                        final isSelected = selectedBrandId == brand.id;
                        return Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8),
                          child: ChoiceChip(
                            label: Text(brand.name),
                            selected: isSelected,
                            showCheckmark: false,
                            selectedColor: colors.primary,
                            backgroundColor: colors.surfaceMuted,
                            side: BorderSide(
                              color: isSelected
                                  ? colors.primary
                                  : colors.border,
                            ),
                            labelStyle: textTheme.labelMedium?.copyWith(
                              color: isSelected
                                  ? Colors.white
                                  : colors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            onSelected: (_) {
                              ref
                                  .read(selectedBrandFilterProvider.notifier)
                                  .selectBrand(brand.id);
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Count & Sort Selector Row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${displayedCars.length} سيارة متاحة',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<_CarsSortOption>(
                      key: const ValueKey('cars_sort_dropdown'),
                      value: _selectedSort,
                      dropdownColor: colors.surface,
                      isDense: true,
                      icon: Icon(
                        Icons.swap_vert_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                      items: _CarsSortOption.values
                          .map(
                            (option) => DropdownMenuItem<_CarsSortOption>(
                              value: option,
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: Text(option.label),
                              ),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedSort = value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Cars List
          Expanded(
            child: displayedCars.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.directions_car_outlined,
                            size: 52,
                            color: colors.textMuted,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'لا توجد سيارات متاحة لهذه الماركة حالياً',
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: 190,
                            child: OutlinedButton(
                              onPressed: () {
                                ref
                                    .read(selectedBrandFilterProvider.notifier)
                                    .clear();
                              },
                              child: const Text('عرض جميع السيارات'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: displayedCars.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      return CarCard(car: displayedCars[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accentColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
