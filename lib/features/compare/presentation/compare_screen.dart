import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_model.dart';
import '../../../data/repositories/app_repository.dart';

class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({
    super.key,
    this.initialCarId,
  });

  final String? initialCarId;

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  final _scrollController = ScrollController();
  final _tableSectionKey = GlobalKey();

  CarModel? _firstCar;
  CarModel? _secondCar;
  bool _showComparison = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialCarId != null) {
      _firstCar =
          ref.read(appRepositoryProvider).getCarById(widget.initialCarId!);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openCarPicker({required bool isFirstSlot}) async {
    final allCars = ref.read(appRepositoryProvider).getCars();
    final otherSlotCar = isFirstSlot ? _secondCar : _firstCar;

    final picked = await showModalBottomSheet<CarModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _CarPickerBottomSheet(
        cars: allCars,
        title: isFirstSlot ? 'اختيار السيارة الأولى' : 'اختيار السيارة الثانية',
        selectedInOtherSlotId: otherSlotCar?.id,
      ),
    );

    if (picked == null || !mounted) return;

    if (otherSlotCar != null && picked.id == otherSlotCar.id) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('لا يمكن اختيار نفس السيارة في الخانتين للمقارنة'),
          ),
        );
      return;
    }

    setState(() {
      if (isFirstSlot) {
        _firstCar = picked;
      } else {
        _secondCar = picked;
      }
      if (_firstCar == null || _secondCar == null) {
        _showComparison = false;
      }
    });
  }

  void _triggerComparison() {
    if (_firstCar == null || _secondCar == null) return;
    setState(() {
      _showComparison = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _tableSectionKey.currentContext;
      if (ctx != null && mounted) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final canCompare = _firstCar != null && _secondCar != null;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('مقارنة السيارات'),
        actions: [
          if (_firstCar != null || _secondCar != null)
            TextButton(
              onPressed: () {
                setState(() {
                  _firstCar = null;
                  _secondCar = null;
                  _showComparison = false;
                });
              },
              child: const Text('مسح الكل'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'اختر سيارتين للمقارنة بينهما',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'قارن الأسعار بالريال السعودي، المواصفات الفنية، والمميزات جنباً إلى جنب',
              style: textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _CarSelectorCard(
                    key: const ValueKey('compare_slot_1'),
                    slotTitle: 'اختيار السيارة الأولى',
                    car: _firstCar,
                    onTap: () => _openCarPicker(isFirstSlot: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _CarSelectorCard(
                    key: const ValueKey('compare_slot_2'),
                    slotTitle: 'اختيار السيارة الثانية',
                    car: _secondCar,
                    onTap: () => _openCarPicker(isFirstSlot: false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            ElevatedButton.icon(
              key: const ValueKey('compare_now_button'),
              onPressed: canCompare ? _triggerComparison : null,
              icon: const Icon(Icons.compare_arrows_rounded),
              label: const Text('قارن الآن'),
            ),

            if (_showComparison && _firstCar != null && _secondCar != null) ...[
              const SizedBox(height: 24),
              KeyedSubtree(
                key: _tableSectionKey,
                child: _ComparisonTableSection(
                  firstCar: _firstCar!,
                  secondCar: _secondCar!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CarSelectorCard extends StatelessWidget {
  const _CarSelectorCard({
    super.key,
    required this.slotTitle,
    required this.car,
    required this.onTap,
  });

  final String slotTitle;
  final CarModel? car;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 186,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: car != null ? colors.primary : colors.border,
          width: car != null ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: car == null
              ? Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: colors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_rounded,
                          color: colors.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        slotTitle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'اضغط للاختيار',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 86,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: car!.mainImage,
                            fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: colors.surfaceMuted),
                            errorWidget: (_, _, _) => Container(
                              color: AppColors.midnightSurface,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.directions_car_filled_rounded,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            top: 6,
                            end: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.midnightBg
                                    .withValues(alpha: 0.84),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'تغيير',
                                style: textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              car!.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelLarge?.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              formatSar(car!.priceSar),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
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

class _ComparisonTableSection extends StatelessWidget {
  const _ComparisonTableSection({
    required this.firstCar,
    required this.secondCar,
  });

  final CarModel firstCar;
  final CarModel secondCar;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final firstLowerPrice = firstCar.priceSar < secondCar.priceSar;
    final secondLowerPrice = secondCar.priceSar < firstCar.priceSar;
    final firstNewer = firstCar.modelYear > secondCar.modelYear;
    final secondNewer = secondCar.modelYear > firstCar.modelYear;
    final firstLowerMileage = firstCar.mileage < secondCar.mileage;
    final secondLowerMileage = secondCar.mileage < firstCar.mileage;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
        boxShadow: [
          BoxShadow(
            color: colors.cardShadow,
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  AppColors.primaryOrangeDark,
                  AppColors.primaryOrange,
                  AppColors.primaryOrangeLight,
                ],
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    firstCar.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'VS',
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    secondCar.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          _ComparisonRow(
            label: 'السعر',
            firstValue: formatSar(firstCar.priceSar),
            secondValue: formatSar(secondCar.priceSar),
            highlightFirst: firstLowerPrice,
            highlightSecond: secondLowerPrice,
            shaded: false,
          ),
          _ComparisonRow(
            label: 'الماركة',
            firstValue: firstCar.brandName,
            secondValue: secondCar.brandName,
            shaded: true,
          ),
          _ComparisonRow(
            label: 'الموديل',
            firstValue: '${firstCar.modelYear}',
            secondValue: '${secondCar.modelYear}',
            highlightFirst: firstNewer,
            highlightSecond: secondNewer,
            shaded: false,
          ),
          _ComparisonRow(
            label: 'الحالة',
            firstValue: firstCar.condition,
            secondValue: secondCar.condition,
            shaded: true,
          ),
          _ComparisonRow(
            label: 'نوع الوقود',
            firstValue: firstCar.fuelType,
            secondValue: secondCar.fuelType,
            shaded: false,
          ),
          _ComparisonRow(
            label: 'ناقل الحركة',
            firstValue: firstCar.transmission,
            secondValue: secondCar.transmission,
            shaded: true,
          ),
          _ComparisonRow(
            label: 'المحرك',
            firstValue: firstCar.engine,
            secondValue: secondCar.engine,
            shaded: false,
          ),
          _ComparisonRow(
            label: 'الممشى',
            firstValue: CurrencyFormatter.formatMileage(firstCar.mileage),
            secondValue: CurrencyFormatter.formatMileage(secondCar.mileage),
            highlightFirst: firstLowerMileage,
            highlightSecond: secondLowerMileage,
            shaded: true,
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'المميزات',
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _FeaturesBulletList(features: firstCar.features),
                    ),
                    Container(
                      width: 1,
                      height: 120,
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      color: colors.divider,
                    ),
                    Expanded(
                      child: _FeaturesBulletList(features: secondCar.features),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push(AppRoutes.carDetails(firstCar.id)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('عرض التفاصيل'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push(AppRoutes.carDetails(secondCar.id)),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('عرض التفاصيل'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.label,
    required this.firstValue,
    required this.secondValue,
    required this.shaded,
    this.highlightFirst = false,
    this.highlightSecond = false,
  });

  final String label;
  final String firstValue;
  final String secondValue;
  final bool shaded;
  final bool highlightFirst;
  final bool highlightSecond;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: shaded ? colors.surfaceMuted : colors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        children: [
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _ComparisonCell(
                  value: firstValue,
                  highlighted: highlightFirst,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ComparisonCell(
                  value: secondValue,
                  highlighted: highlightSecond,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComparisonCell extends StatelessWidget {
  const _ComparisonCell({
    required this.value,
    required this.highlighted,
  });

  final String value;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted ? colors.successSoft : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        value,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: highlighted ? AppColors.success : colors.textPrimary,
              fontWeight: highlighted ? FontWeight.w800 : FontWeight.w700,
            ),
      ),
    );
  }
}

class _FeaturesBulletList extends StatelessWidget {
  const _FeaturesBulletList({required this.features});

  final List<String> features;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: features
          .map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      feature,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(growable: false),
    );
  }
}

class _CarPickerBottomSheet extends StatefulWidget {
  const _CarPickerBottomSheet({
    required this.cars,
    required this.title,
    this.selectedInOtherSlotId,
  });

  final List<CarModel> cars;
  final String title;
  final String? selectedInOtherSlotId;

  @override
  State<_CarPickerBottomSheet> createState() => _CarPickerBottomSheetState();
}

class _CarPickerBottomSheetState extends State<_CarPickerBottomSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final filtered = widget.cars.where((car) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return car.name.toLowerCase().contains(q) ||
          car.brandName.toLowerCase().contains(q);
    }).toList(growable: false);

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.78,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: colors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: colors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.title,
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'ابحث باسم السيارة أو الماركة...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final car = filtered[index];
                final isOtherSlot = car.id == widget.selectedInOtherSlotId;

                return Container(
                  decoration: BoxDecoration(
                    color: isOtherSlot ? colors.surfaceMuted : colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 64,
                          height: 48,
                          child: CachedNetworkImage(
                            imageUrl: car.mainImage,
                            fit: BoxFit.cover,
                            placeholder: (_, _) =>
                                Container(color: colors.surfaceMuted),
                            errorWidget: (_, _, _) => Container(
                              color: AppColors.midnightSurface,
                              child: const Icon(
                                Icons.directions_car_filled_rounded,
                                color: Colors.white70,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        car.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        '${car.brandName} • ${car.modelYear}${isOtherSlot ? ' (مختارة مسبقاً)' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        formatSar(car.priceSar),
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onTap: () => Navigator.of(context).pop(car),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
