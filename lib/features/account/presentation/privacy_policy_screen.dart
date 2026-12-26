import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const List<({String title, String body})> _sections = [
    (
      title: '1. جمع البيانات الشخصية',
      body:
          'نقوم بجمع البيانات الأساسية اللازمة لتقديم خدماتنا، مثل الاسم الكامل، رقم الجوال السعودي، البريد الإلكتروني، وبيانات الدخل الشهري عند التقدم بطلب تمويل سيارات فقط.',
    ),
    (
      title: '2. سرية طلبات التمويل والبيانات المالية',
      body:
          'تُعامل جميع بيانات طلبات التمويل بأقصى درجات السرية ولا تتم مشاركتها إلا مع البنك أو شركة التمويل المعتمدة التي يختارها العميل صراحةً لغرض دراسة الأهلية والموافقة.',
    ),
    (
      title: '3. حماية البيانات وأمن المعلومات',
      body:
          'نطبق معايير تشفير وحماية حديثة متوافقة مع نظام حماية البيانات الشخصية في المملكة العربية السعودية لضمان عدم الوصول غير المصرح به إلى معلومات حسابك أو طلباتك.',
    ),
    (
      title: '4. حقوق المستخدم',
      body:
          'يحق لك في أي وقت الاطلاع على بياناتك الشخصية وتعديلها من صفحة "بيانات العميل"، أو طلب حذف حسابك والتوقف عن تلقي الإشعارات التسويقية عبر التواصل مع فريق الدعم.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('سياسة الخصوصية'),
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
                  'التزامنا بخصوصية بياناتك',
                  style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'آخر تحديث: ديسمبر 2026 • تطبيق النخبة للسيارات والتمويل',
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
