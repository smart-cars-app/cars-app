import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _showChannelFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _submitMessage() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    _subjectController.clear();
    _messageController.clear();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم إرسال رسالتك بنجاح، سيتواصل معك فريق الدعم قريباً'),
          backgroundColor: AppColors.success,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('اتصل بنا'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'قنوات التواصل المباشرة',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ContactQuickCard(
                    icon: Icons.call_rounded,
                    color: colors.primary,
                    title: 'اتصال',
                    subtitle: '920012345',
                    onTap: () => _showChannelFeedback(
                      'جاري الاتصال بالرقم الموحد: 920012345',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ContactQuickCard(
                    icon: Icons.chat_rounded,
                    color: AppColors.success,
                    title: 'واتساب',
                    subtitle: 'خدمة فورية',
                    onTap: () => _showChannelFeedback(
                      'فتح محادثة واتساب مع مستشار المبيعات: +966 55 000 1234',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ContactQuickCard(
                    icon: Icons.email_rounded,
                    color: AppColors.warmAmber,
                    title: 'البريد',
                    subtitle: 'الدعم الفني',
                    onTap: () => _showChannelFeedback(
                      'البريد الرسمي للدعم: support@nokhba-cars.sa',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.border),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'أرسل لنا رسالة',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'يسعدنا استقبال استفساراتكم حول السيارات وعروض التمويل في جميع فروع المملكة.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 18),
                    TextFormField(
                      key: const ValueKey('contact_subject_field'),
                      controller: _subjectController,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if ((value?.trim() ?? '').length < 3) {
                          return 'يرجى إدخال موضوع الرسالة';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'موضوع الرسالة',
                        hintText: 'مثال: استفسار عن عرض تمويل',
                        prefixIcon: Icon(Icons.subject_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('contact_message_field'),
                      controller: _messageController,
                      maxLines: 4,
                      validator: (value) {
                        if ((value?.trim() ?? '').length < 10) {
                          return 'يرجى كتابة تفاصيل الرسالة (10 أحرف على الأقل)';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        labelText: 'نص الرسالة',
                        hintText: 'اكتب استفسارك أو ملاحظتك هنا...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      key: const ValueKey('contact_send_button'),
                      onPressed: _submitMessage,
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text('إرسال الرسالة'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactQuickCard extends StatelessWidget {
  const _ContactQuickCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
            child: Column(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
