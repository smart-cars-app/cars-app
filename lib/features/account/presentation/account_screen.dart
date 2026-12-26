import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../orders/providers/orders_provider.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  String _initialsFromName(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'ز';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return '${parts.first.substring(0, 1)}${parts[1].substring(0, 1)}';
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.appColors;
        final textTheme = Theme.of(dialogContext).textTheme;
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'تسجيل الخروج',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          content: const Text(
            'هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('إلغاء'),
            ),
            TextButton(
              key: const ValueKey('confirm_logout_dialog_button'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('تسجيل الخروج'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      ref.read(authProvider.notifier).logout();
      context.go(AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final favoritesCount = ref.watch(favoritesProvider).length;
    final unreadNotifications = ref.watch(unreadNotificationsCountProvider);
    final ordersCount = ref.watch(ordersProvider).length;
    final textTheme = Theme.of(context).textTheme;

    final displayName = user?.name ?? 'زائر';
    final isGuest = authState.isGuest;

    return Scaffold(
      backgroundColor: colors.scaffold,
      appBar: AppBar(
        title: const Text('حسابي'),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          // Profile Header Card (Signature Dark/Orange Accent Card)
          Container(
            padding: const EdgeInsets.all(20),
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
                  color: AppColors.primaryOrange.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: isGuest
                      ? Icon(
                          Icons.person_outline_rounded,
                          color: colors.primary,
                          size: 30,
                        )
                      : Text(
                          _initialsFromName(displayName),
                          style: textTheme.titleLarge?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (isGuest) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'زائر',
                                style: textTheme.labelSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isGuest
                            ? 'تتصفح التطبيق حالياً بوضع الزائر'
                            : (user?.phone.isNotEmpty == true
                                ? user!.phone
                                : (user?.email ?? '')),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                      if (!isGuest && (user?.email.isNotEmpty ?? false)) ...[
                        const SizedBox(height: 2),
                        Text(
                          user!.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.72),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Appearance Toggle (Dark & Light Mode)
          const _MenuGroupTitle(title: 'المظهر'),
          const SizedBox(height: 8),
          _MenuCard(
            children: [
              SwitchListTile(
                key: const ValueKey('account_theme_switch'),
                value: isDarkMode,
                onChanged: (dark) {
                  ref.read(themeModeProvider.notifier).setThemeMode(
                        dark ? ThemeMode.dark : ThemeMode.light,
                      );
                },
                activeThumbColor: Colors.white,
                activeTrackColor: colors.primary,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                secondary: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isDarkMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: colors.primary,
                    size: 21,
                  ),
                ),
                title: Text(
                  'الوضع الليلي (Dark Mode)',
                  style: textTheme.titleSmall?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  isDarkMode
                      ? 'المظهر الداكن مُفعّل حالياً'
                      : 'المظهر النهاري مُفعّل حالياً',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Group 1 — الحساب والنشاط
          const _MenuGroupTitle(title: 'الحساب والنشاط'),
          const SizedBox(height: 8),
          _MenuCard(
            children: [
              _AccountMenuTile(
                icon: Icons.badge_outlined,
                iconColor: colors.primary,
                title: 'بيانات العميل',
                subtitle: 'عرض وتعديل الاسم، الجوال والبريد الإلكتروني',
                onTap: () => context.push(AppRoutes.accountProfile),
              ),
              const Divider(height: 1, indent: 60),
              _AccountMenuTile(
                icon: Icons.receipt_long_rounded,
                iconColor: AppColors.warmAmber,
                title: 'طلباتي',
                subtitle: 'متابعة حجوزات السيارات وطلبات التمويل',
                badgeCount: ordersCount,
                badgeColor: colors.primary,
                onTap: () => context.push(AppRoutes.accountOrders),
              ),
              const Divider(height: 1, indent: 60),
              _AccountMenuTile(
                icon: Icons.favorite_outline_rounded,
                iconColor: AppColors.error,
                title: 'المفضلة',
                subtitle: 'السيارات التي قمت بحفظها',
                badgeCount: favoritesCount,
                badgeColor: colors.primary,
                onTap: () => context.go(AppRoutes.favorites),
              ),
              const Divider(height: 1, indent: 60),
              _AccountMenuTile(
                icon: Icons.notifications_outlined,
                iconColor: colors.primary,
                title: 'الإشعارات الجديدة',
                subtitle: 'عروض التمويل والسيارات المضافة حديثاً',
                badgeCount: unreadNotifications,
                badgeColor: AppColors.error,
                onTap: () => context.push(AppRoutes.notifications),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Group 2 — الدعم والتواصل
          const _MenuGroupTitle(title: 'الدعم والتواصل'),
          const SizedBox(height: 8),
          _MenuCard(
            children: [
              _AccountMenuTile(
                icon: Icons.headset_mic_outlined,
                iconColor: AppColors.success,
                title: 'اتصل بنا',
                subtitle: 'تواصل معنا عبر الهاتف أو واتساب أو رسالة مباشرة',
                onTap: () => context.push(AppRoutes.accountContact),
              ),
              const Divider(height: 1, indent: 60),
              _AccountMenuTile(
                icon: Icons.share_outlined,
                iconColor: colors.primary,
                title: 'حسابات التواصل',
                subtitle: 'تابع أحدث عروضنا على منصات التواصل الاجتماعي',
                onTap: () => context.push(AppRoutes.accountSocial),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Group 3 — القانونية
          const _MenuGroupTitle(title: 'القانونية'),
          const SizedBox(height: 8),
          _MenuCard(
            children: [
              _AccountMenuTile(
                icon: Icons.privacy_tip_outlined,
                iconColor: colors.textSecondary,
                title: 'سياسة الخصوصية',
                onTap: () => context.push(AppRoutes.accountPrivacy),
              ),
              const Divider(height: 1, indent: 60),
              _AccountMenuTile(
                icon: Icons.description_outlined,
                iconColor: colors.textSecondary,
                title: 'الشروط والأحكام',
                onTap: () => context.push(AppRoutes.accountTerms),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Logout Button
          OutlinedButton.icon(
            key: const ValueKey('account_logout_button'),
            onPressed: () => _confirmLogout(context, ref),
            style: OutlinedButton.styleFrom(
              backgroundColor: colors.errorSoft.withValues(alpha: 0.65),
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error, width: 1.2),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }
}

class _MenuGroupTitle extends StatelessWidget {
  const _MenuGroupTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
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
        child: Column(children: children),
      ),
    );
  }
}

class _AccountMenuTile extends StatelessWidget {
  const _AccountMenuTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badgeCount = 0,
    this.badgeColor = AppColors.primaryOrange,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final int badgeCount;
  final Color badgeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 21),
      ),
      title: Text(
        title,
        style: textTheme.titleSmall?.copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badgeCount > 0)
            Container(
              margin: const EdgeInsetsDirectional.only(end: 8),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 15,
            color: colors.textMuted,
          ),
        ],
      ),
    );
  }
}
