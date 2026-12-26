import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class SocialAccountsScreen extends StatelessWidget {
  const SocialAccountsScreen({super.key});

  static const List<_SocialChannel> _channels = [
    _SocialChannel(
      platform: 'Instagram',
      arabicName: 'إنستغرام',
      handle: '@nokhba_cars_sa',
      description: 'صور يومية وتغطيات حية لأحدث وصولات 2026',
      icon: Icons.camera_alt_rounded,
      color: Color(0xFFE1306C),
    ),
    _SocialChannel(
      platform: 'X / Twitter',
      arabicName: 'إكس (تويتر)',
      handle: '@NokhbaCarsSA',
      description: 'أخبار المعرض، عروض التمويل وخدمة العملاء السريعة',
      icon: Icons.alternate_email_rounded,
      color: Color(0xFFE85D1A),
    ),
    _SocialChannel(
      platform: 'Snapchat',
      arabicName: 'سناب شات',
      handle: 'nokhba.cars',
      description: 'تغطيات مباشرة من صالات العرض في الرياض وجدة والدمام',
      icon: Icons.bolt_rounded,
      color: Color(0xFFF59E0B),
    ),
    _SocialChannel(
      platform: 'TikTok',
      arabicName: 'تيك توك',
      handle: '@nokhba.cars.sa',
      description: 'مراجعات سريعة وتجارب قيادة قصيرة لأشهر الموديلات',
      icon: Icons.music_note_rounded,
      color: Color(0xFF06B6D4),
    ),
    _SocialChannel(
      platform: 'Facebook',
      arabicName: 'فيسبوك',
      handle: 'NokhbaCarsKSA',
      description: 'عروض المواسم وبرامج التقسيط مع البنوك السعودية',
      icon: Icons.public_rounded,
      color: Color(0xFF1877F2),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('حسابات التواصل'),
      ),
      body: ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        itemCount: _channels.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final channel = _channels[index];
          return Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.border),
              boxShadow: [
                BoxShadow(
                  color: colors.cardShadow,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: channel.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(channel.icon, color: channel.color, size: 24),
                ),
                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        channel.arabicName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${channel.platform})',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      channel.handle,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      channel.description,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                trailing: Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: colors.textMuted,
                ),
                onTap: () {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          'جاري فتح حساب ${channel.arabicName} (${channel.handle})',
                        ),
                      ),
                    );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SocialChannel {
  const _SocialChannel({
    required this.platform,
    required this.arabicName,
    required this.handle,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String platform;
  final String arabicName;
  final String handle;
  final String description;
  final IconData icon;
  final Color color;
}
