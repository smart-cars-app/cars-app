import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/car_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/partner_model.dart';
import '../../../data/repositories/app_repository.dart';
import '../../auth/providers/auth_provider.dart';
import '../../orders/providers/orders_provider.dart';

class FinancingCalculatorScreen extends ConsumerStatefulWidget {
  const FinancingCalculatorScreen({
    super.key,
    this.initialPriceSar,
    this.initialCarId,
  });

  final double? initialPriceSar;
  final String? initialCarId;

  @override
  ConsumerState<FinancingCalculatorScreen> createState() =>
      _FinancingCalculatorScreenState();
}

class _FinancingCalculatorScreenState
    extends ConsumerState<FinancingCalculatorScreen> {
  static const double _minCarPrice = 50000;
  static const double _maxCarPrice = 500000;
  static const List<int> _tenureOptions = [12, 24, 36, 48, 60];

  late final TextEditingController _priceController;
  late double _carPriceSar;
  double _downPaymentPercent = 10;
  int _months = 60;
  double _annualRatePercent = 4.5;

  @override
  void initState() {
    super.initState();
    _carPriceSar = (widget.initialPriceSar ?? 120000).clamp(
      _minCarPrice,
      _maxCarPrice,
    );
    _priceController = TextEditingController(
      text: _carPriceSar.round().toString(),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  double get _downPaymentSar => _carPriceSar * (_downPaymentPercent / 100);
  double get _financedAmount => (_carPriceSar - _downPaymentSar).clamp(0, 1e9);
  double get _totalProfit =>
      _financedAmount * (_annualRatePercent / 100) * (_months / 12);
  double get _totalPayable => _financedAmount + _totalProfit;
  double get _monthlyInstallment => _totalPayable / _months;

  void _onPriceFieldChanged(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
    final parsed = double.tryParse(cleaned);
    if (parsed != null && parsed >= 10000 && parsed <= 2000000) {
      setState(() {
        _carPriceSar = parsed;
      });
    }
  }

  void _onPriceSliderChanged(double value) {
    setState(() {
      _carPriceSar = value;
      _priceController.text = value.round().toString();
    });
  }

  Future<void> _openFinancingRequestSheet(CarModel? linkedCar) async {
    final partners = ref.read(appRepositoryProvider).getPartners();
    final createdOrder = await showModalBottomSheet<OrderModel>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _FinancingRequestBottomSheet(
        linkedCar: linkedCar,
        carPriceSar: _carPriceSar,
        downPaymentSar: _downPaymentSar,
        months: _months,
        monthlyInstallmentSar: _monthlyInstallment,
        partners: partners,
      ),
    );

    if (createdOrder == null || !mounted) return;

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
                'تم تقديم طلب التمويل بنجاح',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'تم إرسال طلبك إلى ${createdOrder.partnerName ?? 'جهة التمويل'} وجارٍ المراجعة المبدئية.',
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
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final linkedCar = widget.initialCarId == null
        ? null
        : ref.watch(appRepositoryProvider).getCarById(widget.initialCarId!);

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('حاسبة التمويل'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (linkedCar != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_car_filled_rounded,
                      color: colors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'التمويل لسيارة: ${linkedCar.name} (${linkedCar.modelYear})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Prominent Signature Burnt Orange Live Calculation Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    AppColors.primaryOrangeDark,
                    AppColors.primaryOrange,
                    AppColors.primaryOrangeLight,
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryOrange.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          'حساب فوري بالريال السعودي',
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'القسط الشهري التقريبي',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatSar(_monthlyInstallment),
                    key: const ValueKey('financing_monthly_installment'),
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: Colors.white.withValues(alpha: 0.2)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryMetric(
                          label: 'مبلغ التمويل',
                          value: formatSar(_financedAmount),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryMetric(
                          label: 'إجمالي المبلغ التقريبي',
                          value: formatSar(_totalPayable),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'الأرقام تقريبية وتخضع لشروط الجهة التمويلية',
                    style: textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Interactive Inputs Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سعر السيارة (ر.س)',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const ValueKey('financing_price_field'),
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    onChanged: _onPriceFieldChanged,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.payments_outlined),
                      suffixText: 'ر.س',
                    ),
                  ),
                  Slider(
                    value: _carPriceSar.clamp(_minCarPrice, _maxCarPrice),
                    min: _minCarPrice,
                    max: _maxCarPrice,
                    divisions: 45,
                    activeColor: colors.primary,
                    onChanged: _onPriceSliderChanged,
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'الدفعة الأولى (اختياري)',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_downPaymentPercent.round()}% (${formatSar(_downPaymentSar)})',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _downPaymentPercent,
                    min: 0,
                    max: 50,
                    divisions: 10,
                    activeColor: colors.primary,
                    onChanged: (value) {
                      setState(() => _downPaymentPercent = value);
                    },
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'مدة التمويل (بالأشهر)',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _tenureOptions.map((months) {
                      final isSelected = _months == months;
                      return ChoiceChip(
                        label: Text('$months شهراً'),
                        selected: isSelected,
                        showCheckmark: false,
                        selectedColor: colors.primary,
                        backgroundColor: colors.surfaceMuted,
                        side: BorderSide(
                          color: isSelected ? colors.primary : colors.border,
                        ),
                        labelStyle: textTheme.labelMedium?.copyWith(
                          color:
                              isSelected ? Colors.white : colors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) {
                          setState(() => _months = months);
                        },
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'معدل الربح السنوي التقديري',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_annualRatePercent.toStringAsFixed(1)}%',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.warmAmber,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _annualRatePercent,
                    min: 2.0,
                    max: 10.0,
                    divisions: 16,
                    activeColor: AppColors.warmAmber,
                    onChanged: (value) {
                      setState(() => _annualRatePercent = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            ElevatedButton.icon(
              key: const ValueKey('financing_submit_request_button'),
              onPressed: () => _openFinancingRequestSheet(linkedCar),
              icon: const Icon(Icons.send_rounded, size: 20),
              label: const Text('تقديم طلب التمويل'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _FinancingRequestBottomSheet extends ConsumerStatefulWidget {
  const _FinancingRequestBottomSheet({
    required this.linkedCar,
    required this.carPriceSar,
    required this.downPaymentSar,
    required this.months,
    required this.monthlyInstallmentSar,
    required this.partners,
  });

  final CarModel? linkedCar;
  final double carPriceSar;
  final double downPaymentSar;
  final int months;
  final double monthlyInstallmentSar;
  final List<PartnerModel> partners;

  @override
  ConsumerState<_FinancingRequestBottomSheet> createState() =>
      _FinancingRequestBottomSheetState();
}

class _FinancingRequestBottomSheetState
    extends ConsumerState<_FinancingRequestBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _salaryController = TextEditingController();
  late String _selectedPartnerName;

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
    _selectedPartnerName = widget.partners.isNotEmpty
        ? widget.partners.first.name
        : 'مصرف الراجحي';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final salary = double.tryParse(
      _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
    );

    final createdOrder = ref.read(ordersProvider.notifier).addFinancingOrder(
          car: widget.linkedCar,
          customPriceSar: widget.carPriceSar,
          partnerName: _selectedPartnerName,
          downPaymentSar: widget.downPaymentSar,
          months: widget.months,
          monthlyInstallmentSar: widget.monthlyInstallmentSar,
          customerName: _nameController.text,
          customerPhone: _phoneController.text,
          monthlySalarySar: salary,
        );

    Navigator.of(context).pop(createdOrder);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                  'تقديم طلب التمويل',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'قسط شهري تقديري: ${formatSar(widget.monthlyInstallmentSar)} لمدة ${widget.months} شهراً',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const ValueKey('financing_req_name'),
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
                  key: const ValueKey('financing_req_phone'),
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
                TextFormField(
                  key: const ValueKey('financing_req_salary'),
                  controller: _salaryController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    final parsed = double.tryParse(
                      (value ?? '').replaceAll(RegExp(r'[^0-9.]'), ''),
                    );
                    if (parsed == null || parsed < 3000) {
                      return 'يرجى إدخال الراتب الشهري بشكل صحيح (3,000 ر.س فأكثر)';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'الراتب الشهري (ر.س)',
                    hintText: 'مثال: 12000',
                    prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    suffixText: 'ر.س',
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: const ValueKey('financing_req_partner'),
                  initialValue: _selectedPartnerName,
                  dropdownColor: colors.surface,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'جهة التمويل المفضلة',
                    prefixIcon: Icon(Icons.account_balance_rounded),
                  ),
                  items: widget.partners
                      .map(
                        (partner) => DropdownMenuItem<String>(
                          value: partner.name,
                          child: Text(
                            partner.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedPartnerName = value);
                    }
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  key: const ValueKey('financing_req_confirm'),
                  onPressed: _submit,
                  child: const Text('إرسال طلب التمويل'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
