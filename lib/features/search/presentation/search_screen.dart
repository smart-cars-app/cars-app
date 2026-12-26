import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_model.dart';
import '../../../data/repositories/app_repository.dart';
import '../../cars/presentation/widgets/car_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const double _minPriceSar = 50000;
  static const double _maxPriceSar = 500000;
  static const List<int> _availableYears = [2026, 2025, 2024, 2023];

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  String _query = '';
  String? _selectedBrandId;
  int? _selectedYear;
  String? _selectedFuelType;
  RangeValues _priceRange = const RangeValues(_minPriceSar, _maxPriceSar);
  bool _filtersExpanded = true;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int get _activeFiltersCount {
    var count = 0;
    if (_selectedBrandId != null) count++;
    if (_selectedYear != null) count++;
    if (_selectedFuelType != null) count++;
    if (_priceRange.start > _minPriceSar || _priceRange.end < _maxPriceSar) {
      count++;
    }
    return count;
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _selectedBrandId = null;
      _selectedYear = null;
      _selectedFuelType = null;
      _priceRange = const RangeValues(_minPriceSar, _maxPriceSar);
    });
  }

  List<CarModel> _filterCars(List<CarModel> allCars) {
    final normalizedQuery = _query.trim().toLowerCase();
    return allCars.where((car) {
      if (normalizedQuery.isNotEmpty) {
        final matchesName = car.name.toLowerCase().contains(normalizedQuery);
        final matchesBrand =
            car.brandName.toLowerCase().contains(normalizedQuery);
        final matchesYear = car.modelYear.toString().contains(normalizedQuery);
        if (!matchesName && !matchesBrand && !matchesYear) {
          return false;
        }
      }
      if (_selectedBrandId != null && car.brandId != _selectedBrandId) {
        return false;
      }
      if (_selectedYear != null && car.modelYear != _selectedYear) {
        return false;
      }
      if (_selectedFuelType != null && car.fuelType != _selectedFuelType) {
        return false;
      }
      if (car.priceSar < _priceRange.start || car.priceSar > _priceRange.end) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final repository = ref.watch(appRepositoryProvider);
    final brands = repository.getBrands();
    final filteredCars = _filterCars(repository.getCars());
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('البحث والتصفية'),
        actions: [
          if (_activeFiltersCount > 0 || _query.isNotEmpty)
            TextButton(
              onPressed: _resetFilters,
              child: const Text('إعادة تعيين'),
            ),
        ],
      ),
      body: CustomScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Search Input
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: TextField(
                key: const ValueKey('search_query_field'),
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'ابحث باسم السيارة أو الماركة...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: colors.primary,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                            });
                          },
                          icon: const Icon(Icons.close_rounded),
                        )
                      : null,
                ),
              ),
            ),
          ),

          // Collapsible Filter Controls Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.border),
                  boxShadow: [
                    BoxShadow(
                      color: colors.cardShadow,
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        setState(() {
                          _filtersExpanded = !_filtersExpanded;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: colors.primarySoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                color: colors.primary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'خيارات التصفية',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                            if (_activeFiltersCount > 0)
                              Container(
                                margin:
                                    const EdgeInsetsDirectional.only(end: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$_activeFiltersCount',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            Icon(
                              _filtersExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 1),
                            const SizedBox(height: 14),

                            // Brand filter
                            Text(
                              'الماركة',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 40,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _FilterChipItem(
                                    label: 'الكل',
                                    selected: _selectedBrandId == null,
                                    onSelected: () {
                                      setState(() => _selectedBrandId = null);
                                    },
                                  ),
                                  ...brands.map(
                                    (brand) => Padding(
                                      padding:
                                          const EdgeInsetsDirectional.only(
                                        start: 8,
                                      ),
                                      child: _FilterChipItem(
                                        label: brand.name,
                                        selected: _selectedBrandId == brand.id,
                                        onSelected: () {
                                          setState(
                                            () => _selectedBrandId = brand.id,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Model year filter
                            Text(
                              'الموديل / سنة الصنع',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _FilterChipItem(
                                  label: 'الكل',
                                  selected: _selectedYear == null,
                                  onSelected: () {
                                    setState(() => _selectedYear = null);
                                  },
                                ),
                                ..._availableYears.map(
                                  (year) => _FilterChipItem(
                                    label: '$year',
                                    selected: _selectedYear == year,
                                    onSelected: () {
                                      setState(() => _selectedYear = year);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Fuel type filter
                            Text(
                              'نوع الوقود',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _FilterChipItem(
                                  label: 'الكل',
                                  selected: _selectedFuelType == null,
                                  onSelected: () {
                                    setState(() => _selectedFuelType = null);
                                  },
                                ),
                                ...CarFuelTypes.all.map(
                                  (fuel) => _FilterChipItem(
                                    label: fuel,
                                    selected: _selectedFuelType == fuel,
                                    onSelected: () {
                                      setState(() => _selectedFuelType = fuel);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // SAR Price Range Slider
                            Text(
                              'نطاق السعر بالريال',
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      formatSar(_priceRange.start),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Text('—'),
                                ),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.primarySoft,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      formatSar(_priceRange.end),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            RangeSlider(
                              values: _priceRange,
                              min: _minPriceSar,
                              max: _maxPriceSar,
                              divisions: 45,
                              activeColor: colors.primary,
                              inactiveColor: colors.border,
                              labels: RangeLabels(
                                formatSar(_priceRange.start),
                                formatSar(_priceRange.end),
                              ),
                              onChanged: (values) {
                                setState(() {
                                  _priceRange = values;
                                });
                              },
                            ),
                            const SizedBox(height: 10),

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    key: const ValueKey(
                                      'search_show_results_button',
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _filtersExpanded = false;
                                      });
                                    },
                                    child: Text(
                                      'عرض النتائج (${filteredCars.length})',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    key: const ValueKey('search_reset_button'),
                                    onPressed: _resetFilters,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 54),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                    ),
                                    child: const Text('إعادة تعيين'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      crossFadeState: _filtersExpanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 220),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Results Count Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'نتائج البحث',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primarySoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${filteredCars.length} سيارة',
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Results List or Empty State
          if (filteredCars.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                child: Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: colors.surfaceMuted,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.search_off_rounded,
                          size: 38,
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد سيارات مطابقة لخيارات البحث',
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'جرّب تعديل الماركة أو نطاق السعر أو إعادة تعيين الفلاتر لاستعراض جميع السيارات المتاحة.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 200,
                        child: OutlinedButton.icon(
                          onPressed: _resetFilters,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('إعادة تعيين'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: filteredCars.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  return CarCard(car: filteredCars[index]);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      selectedColor: colors.primary,
      backgroundColor: colors.surfaceMuted,
      side: BorderSide(
        color: selected ? colors.primary : colors.border,
      ),
      labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: selected ? Colors.white : colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
