import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  static const List<({String title, String body})> _sections = [
    (
      title: '1. استخدام التطبيق والمنصة',
      body:
          'باستخدامك لتطبيق النخبة للسيارات، فإنك توافق على الالتزام بهذه الشروط والأحكام وتقديم بيانات صحيحة عند حجز السيارات أو إرسال طلبات التمويل.',
    ),
    (
      title: '2. الأسعار وحجوزات السيارات',
      body:
          'جميع الأسعار المعروضة بالريال السعودي (ر.س) تشمل ضريبة القيمة المضافة ما لم يُذكر خلاف ذلك. يُعد طلب الحجز حجزاً مبدئياً لمدة 48 ساعة لحين التواصل وتأكيد المعاينة أو إتمام الدفع.',
    ),
    (
      title: '3. حسابات التمويل التقديرية',
      body:
          'الأقساط الشهرية ومعدلات الربح المعروضة في حاسبة التمويل هي أرقام استرشادية وتقريبية، وتخضع الموافقة النهائية والشروط الائتمانية للبنك أو شركة التمويل المختارة.',
    ),
    (
      title: '4. الضمان والفحص للسيارات',
      body:
          'تخضع السيارات الجديدة لضمان الوكيل المعتمد داخل المملكة العربية السعودية، بينما تأتي السيارات المستعملة المعتمدة مع تقرير فحص فني شامل وموثق قبل التسليم.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('الشروط والأحكام'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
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
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الشروط والأحكام العامة',
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'تنظيم خدمات العرض والحجز والتمويل داخل المملكة العربية السعودية',
                  style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._sections.map(
            (section) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      section.body,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        height: 1.65,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
