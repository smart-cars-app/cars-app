import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/app_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../orders/providers/orders_provider.dart';
import 'widgets/car_360_viewer.dart';

class CarDetailsScreen extends ConsumerWidget {
  const CarDetailsScreen({
    super.key,
    required this.carId,
  });

  final String carId;

  Future<void> _shareCar(BuildContext context, CarModel car) async {
    final shareText =
        'شاهد هذه السيارة في النخبة للسيارات:\n'
        '${car.name} (${car.modelYear})\n'
        'الماركة: ${car.brandName} | الوقود: ${car.fuelType} | الحالة: ${car.condition}\n'
        'السعر النقدي: ${formatSar(car.priceSar)}';

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: '${car.name} ${car.modelYear}',
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر فتح نافذة المشاركة على هذا الجهاز'),
        ),
      );
    }
  }

  Future<void> _openBookingSheet(
    BuildContext context,
    WidgetRef ref,
    CarModel car,
  ) async {
    final createdOrder = await showModalBottomSheet<OrderModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _BookingBottomSheet(car: car),
    );

    if (createdOrder == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.appColors;
        final textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: colors.successSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.success,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'تم استلام طلب الحجز بنجاح',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'سيتواصل معك فريق المبيعات لتأكيد موعد المعاينة لسيارة ${car.name}.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'رقم الطلب',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        createdOrder.id,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('إغلاق'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      context.push(AppRoutes.accountOrders);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('عرض طلباتي'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final car = ref.watch(appRepositoryProvider).getCarById(carId);
    final textTheme = Theme.of(context).textTheme;

    if (car == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل السيارة')),
        body: Center(
          child: Text(
            'لم يتم العثور على السيارة المطلوبة',
            style: textTheme.titleMedium,
          ),
        ),
      );
    }

    final isFavorite = ref.watch(
      favoritesProvider.select((ids) => ids.contains(car.id)),
    );
    final estimatedMonthly = (car.priceSar * 0.9 * 1.15) / 60;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: Text(car.brandName),
        actions: [
          IconButton(
            key: const ValueKey('car_details_share_button'),
            tooltip: 'مشاركة',
            onPressed: () => _shareCar(context, car),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            key: const ValueKey('car_details_favorite_button'),
            tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggleFavorite(car.id);
            },
            icon: AnimatedScale(
              scale: isFavorite ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey<bool>(isFavorite),
                  color: isFavorite ? AppColors.error : colors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // A. Interactive 360° Car Viewer
          SliverToBoxAdapter(
            child: Car360Viewer(
              images: car.images360,
              brandName: car.brandName,
              height: 268,
            ),
          ),

          // B. Header, Badges & Price
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colors.border),
                  boxShadow: [
                    BoxShadow(
                      color: colors.cardShadow,
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _DetailPill(
                          label: car.brandName,
                          backgroundColor: colors.surfaceMuted,
                          textColor: colors.textPrimary,
                        ),
                        _DetailPill(
                          label: '${car.modelYear}',
                          backgroundColor: colors.primary,
                          textColor: Colors.white,
                        ),
                        _DetailPill(
                          label: car.condition,
                          backgroundColor: car.isNew
                              ? colors.primarySoft
                              : colors.amberSoft,
                          textColor:
                              car.isNew ? colors.primary : AppColors.warmAmber,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      car.name,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 14),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'السعر النقدي (شامل الضريبة)',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                formatSar(car.priceSar),
                                style: textTheme.headlineSmall?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.amberSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'قسط من ${CurrencyFormatter.formatMonthlySar(estimatedMonthly)}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.warmAmber,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // C. Specifications Grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المواصفات الرئيسية',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.15,
                    children: [
                      _SpecCard(
                        icon: Icons.verified_outlined,
                        label: 'الماركة',
                        value: car.brandName,
                      ),
                      _SpecCard(
                        icon: Icons.calendar_today_outlined,
                        label: 'الموديل',
                        value: '${car.modelYear}',
                      ),
                      _SpecCard(
                        icon: Icons.local_gas_station_rounded,
                        label: 'نوع الوقود',
                        value: car.fuelType,
                      ),
                      _SpecCard(
                        icon: Icons.settings_outlined,
                        label: 'ناقل الحركة',
                        value: car.transmission,
                      ),
                      _SpecCard(
                        icon: Icons.speed_rounded,
                        label: 'المحرك',
                        value: car.engine,
                      ),
                      _SpecCard(
                        icon: Icons.route_rounded,
                        label: 'الممشى',
                        value: CurrencyFormatter.formatMileage(car.mileage),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Features
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المميزات',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: car.features
                        .map(
                          (feature) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: colors.border),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: AppColors.success,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    feature,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
              ),
            ),
          ),

          // Description
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الوصف',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      car.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        height: 1.65,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // D. Financing & Comparison Shortcuts
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('car_details_financing_shortcut'),
                    onPressed: () {
                      context.push(
                        AppRoutes.financingWithParams(
                          priceSar: car.priceSar,
                          carId: car.id,
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: colors.surface,
                      foregroundColor: AppColors.warmAmber,
                      side: const BorderSide(
                        color: AppColors.warmAmber,
                        width: 1.4,
                      ),
                    ),
                    icon: const Icon(Icons.calculate_rounded),
                    label: const Text('احسب التمويل لهذه السيارة'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    key: const ValueKey('car_details_compare_shortcut'),
                    onPressed: () {
                      context.push(AppRoutes.compareWithCar(car.id));
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: colors.surface,
                      foregroundColor: colors.primary,
                      side: BorderSide(
                        color: colors.primary,
                        width: 1.4,
                      ),
                    ),
                    icon: const Icon(Icons.compare_arrows_rounded),
                    label: const Text('قارن مع سيارة أخرى'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // E. Sticky Bottom Bar with "احجز الآن"
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(color: colors.border, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: colors.cardShadow,
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'السعر الإجمالي',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      formatSar(car.priceSar),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ElevatedButton.icon(
                  key: const ValueKey('car_details_book_now_button'),
                  onPressed: () => _openBookingSheet(context, ref, car),
                  icon: const Icon(Icons.event_available_rounded, size: 20),
                  label: const Text('احجز الآن'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPill extends StatelessWidget {
  const _DetailPill({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  const _SpecCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: colors.primary, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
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

class _BookingBottomSheet extends ConsumerStatefulWidget {
  const _BookingBottomSheet({required this.car});

  final CarModel car;

  @override
  ConsumerState<_BookingBottomSheet> createState() =>
      _BookingBottomSheetState();
}

class _BookingBottomSheetState extends ConsumerState<_BookingBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _notesController = TextEditingController();
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    final hasRealUser = user != null && !user.isGuest;
    _nameController = TextEditingController(
      text: hasRealUser ? user.name : '',
    );
    _phoneController = TextEditingController(
      text: hasRealUser ? user.phone : '',
    );
    _selectedDate = DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      locale: const Locale('ar'),
      helpText: 'اختر التاريخ المفضل للمعاينة أو الاستلام',
      cancelText: 'إلغاء',
      confirmText: 'تأكيد',
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitBooking() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final order = ref.read(ordersProvider.notifier).addBookingOrder(
          car: widget.car,
          customerName: _nameController.text,
          customerPhone: _phoneController.text,
          preferredDate: _selectedDate,
          notes: _notesController.text,
        );

    Navigator.of(context).pop(order);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final formattedDate = DateFormat('yyyy/MM/dd', 'en_US').format(
      _selectedDate,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: colors.border)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(height: 16),
                Text(
                  'حجز سيارة',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.car.name} (${widget.car.modelYear}) • ${formatSar(widget.car.priceSar)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const ValueKey('booking_name_field'),
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if ((value?.trim() ?? '').length < 3) {
                      return 'يرجى إدخال الاسم الكامل';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey('booking_phone_field'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final digits = (value ?? '').replaceAll(
                      RegExp(r'[\s\-+]'),
                      '',
                    );
                    if (!RegExp(r'^(05\d{8}|5\d{8}|9665\d{8})$')
                        .hasMatch(digits)) {
                      return 'يرجى إدخال رقم جوال سعودي صحيح (05XXXXXXXX)';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'رقم الجوال',
                    hintText: '05XXXXXXXX',
                    prefixIcon: Icon(Icons.phone_android_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'التاريخ المفضل للمعاينة / الاستلام',
                      prefixIcon: Icon(Icons.calendar_month_rounded),
                      suffixIcon: Icon(Icons.keyboard_arrow_down_rounded),
                    ),
                    child: Text(
                      formattedDate,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey('booking_notes_field'),
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظات إضافية (اختياري)',
                    hintText: 'مثال: اللون المفضل أو فرع الاستلام',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  key: const ValueKey('booking_confirm_button'),
                  onPressed: _submitBooking,
                  child: const Text('تأكيد الحجز'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
