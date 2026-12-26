import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../data/repositories/mock_database.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController(
    text: MockDatabase.demoUserPhone,
  );
  final _passwordController = TextEditingController(
    text: MockDatabase.demoUserPassword,
  );

  bool _obscurePassword = true;
  bool _isQuickLoginTab = false;
  bool _showIdentifierField = false;
  String? _authError;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateIdentifier(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'يرجى إدخال رقم الجوال أو البريد الإلكتروني';
    }
    final isEmail = RegExp(
      r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
    ).hasMatch(trimmed);
    final digitsOnly = trimmed.replaceAll(RegExp(r'[\s\-+]'), '');
    final isSaudiPhone = RegExp(
      r'^(05\d{8}|5\d{8}|9665\d{8})$',
    ).hasMatch(digitsOnly);

    if (!isEmail && !isSaudiPhone) {
      return 'أدخل رقم جوال سعودي صحيح (05xxxxxxxx) أو بريداً إلكترونياً صالحاً';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (text.length < 6) {
      return 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';
    }
    return null;
  }

  void _handleLogin() {
    setState(() => _authError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final rememberMe = ref.read(authProvider).rememberMe;
    final success = ref.read(authProvider.notifier).login(
          identifier: _identifierController.text,
          password: _passwordController.text,
          rememberMe: rememberMe,
        );

    if (!success) {
      setState(() {
        _authError =
            'بيانات الدخول غير صحيحة، جرّب 0554321987 وكلمة المرور 123456';
      });
      return;
    }

    context.go(AppRoutes.home);
  }

  void _handleQuickDemoLogin() {
    ref.read(authProvider.notifier).login(
          identifier: MockDatabase.demoUserPhone,
          password: MockDatabase.demoUserPassword,
          rememberMe: true,
        );
    context.go(AppRoutes.home);
  }

  void _handleGuestLogin() {
    ref.read(authProvider.notifier).loginAsGuest();
    context.go(AppRoutes.home);
  }

  void _toggleSwitchUser() {
    setState(() {
      _showIdentifierField = !_showIdentifierField;
      _authError = null;
      if (!_showIdentifierField) {
        _identifierController.text = MockDatabase.demoUserPhone;
        _passwordController.text = MockDatabase.demoUserPassword;
      }
    });
  }

  Future<void> _showForgotPasswordDialog() async {
    final colors = context.appColors;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('استعادة كلمة المرور'),
        content: Text(
          'للحساب التجريبي يمكنك استخدام كلمة المرور الافتراضية (${MockDatabase.demoUserPassword}) مع رقم الجوال ${MockDatabase.demoUserPhone}.',
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.5,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _identifierController.text = MockDatabase.demoUserPhone;
                _passwordController.text = MockDatabase.demoUserPassword;
                _authError = null;
              });
              Navigator.of(dialogContext).pop();
            },
            child: const Text('تعبئة البيانات التجريبية'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> _showQuickContactSheet() async {
    final colors = context.appColors;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: colors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SafeArea(
            top: false,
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
                  'خدمة عملاء النخبة للسيارات',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: Icon(Icons.call_outlined, color: colors.primary),
                  title: const Text('الرقم الموحد'),
                  subtitle: const Text('920012345'),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
                ListTile(
                  leading: Icon(Icons.chat_outlined, color: colors.primary),
                  title: const Text('واتساب المبيعات'),
                  subtitle: const Text('+966 55 000 1234'),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
                ListTile(
                  leading: Icon(Icons.email_outlined, color: colors.primary),
                  title: const Text('البريد الإلكتروني'),
                  subtitle: const Text('support@nokhba-cars.sa'),
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = context.isDarkMode;
    final textTheme = Theme.of(context).textTheme;
    final canSubmit = _passwordController.text.trim().isNotEmpty &&
        _identifierController.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: colors.scaffold,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 24,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Bar: Switch User (right) • Brand Mark (center) • Theme Toggle (left)
                    Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton(
                                  key: const ValueKey(
                                    'login_switch_user_button',
                                  ),
                                  onPressed: _toggleSwitchUser,
                                  style: TextButton.styleFrom(
                                    foregroundColor: colors.primary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 8,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    _showIdentifierField
                                        ? 'الحساب التجريبي'
                                        : 'تغيير المستخدم',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: _BrandWordmark(),
                            ),
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: InkWell(
                                  key: const ValueKey(
                                    'login_theme_toggle_button',
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () {
                                    ref
                                        .read(themeModeProvider.notifier)
                                        .toggleTheme();
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 6,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isDark
                                              ? Icons.light_mode_outlined
                                              : Icons.dark_mode_outlined,
                                          size: 18,
                                          color: colors.primary,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            isDark ? 'نهاري' : 'ليلي',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.labelMedium
                                                ?.copyWith(
                                              color: colors.primary,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),

                        // Main Elevated Card with Overlapping Circular Avatar
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 38),
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                52,
                                20,
                                24,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: colors.border,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.cardShadow,
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      'أهلاً بعودتك!',
                                      textAlign: TextAlign.center,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colors.textSecondary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _showIdentifierField
                                          ? 'مستخدم جديد'
                                          : 'عبدالله العتيبي',
                                      textAlign: TextAlign.center,
                                      style: textTheme.headlineSmall?.copyWith(
                                        color: colors.textPrimary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 20),

                                    // 2-Segment Mode Switcher (تسجيل الدخول / الدخول السريع)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _AuthModePill(
                                            key: const ValueKey(
                                              'login_tab_standard',
                                            ),
                                            label: 'تسجيل الدخول',
                                            icon: Icons.person_outline_rounded,
                                            isActive: !_isQuickLoginTab,
                                            onTap: () {
                                              setState(() {
                                                _isQuickLoginTab = false;
                                                _authError = null;
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: _AuthModePill(
                                            key: const ValueKey(
                                              'login_tab_quick',
                                            ),
                                            label: 'الدخول السريع',
                                            icon: Icons.bolt_rounded,
                                            isActive: _isQuickLoginTab,
                                            onTap: () {
                                              setState(() {
                                                _isQuickLoginTab = true;
                                                _authError = null;
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),

                                    if (!_isQuickLoginTab) ...[
                                      if (_showIdentifierField) ...[
                                        TextFormField(
                                          key: const ValueKey(
                                            'login_identifier_field',
                                          ),
                                          controller: _identifierController,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          textInputAction: TextInputAction.next,
                                          validator: _validateIdentifier,
                                          onChanged: (_) => setState(() {}),
                                          decoration: const InputDecoration(
                                            hintText:
                                                'رقم الجوال أو البريد الإلكتروني',
                                            prefixIcon: Icon(
                                              Icons.person_outline_rounded,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                      ],

                                      TextFormField(
                                        key: const ValueKey(
                                          'login_password_field',
                                        ),
                                        controller: _passwordController,
                                        obscureText: _obscurePassword,
                                        textInputAction: TextInputAction.done,
                                        validator: _validatePassword,
                                        onChanged: (_) => setState(() {}),
                                        onFieldSubmitted: (_) => _handleLogin(),
                                        decoration: InputDecoration(
                                          hintText: 'كلمة المرور',
                                          prefixIcon: const Icon(
                                            Icons.lock_outline_rounded,
                                          ),
                                          suffixIcon: IconButton(
                                            onPressed: () {
                                              setState(() {
                                                _obscurePassword =
                                                    !_obscurePassword;
                                              });
                                            },
                                            tooltip: _obscurePassword
                                                ? 'إظهار كلمة المرور'
                                                : 'إخفاء كلمة المرور',
                                            icon: Icon(
                                              _obscurePassword
                                                  ? Icons
                                                      .visibility_off_outlined
                                                  : Icons.visibility_outlined,
                                            ),
                                          ),
                                        ),
                                      ),

                                      if (_authError != null) ...[
                                        const SizedBox(height: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: colors.errorSoft,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: AppColors.error
                                                  .withValues(alpha: 0.4),
                                            ),
                                          ),
                                          child: Text(
                                            _authError!,
                                            textAlign: TextAlign.center,
                                            style: textTheme.bodySmall
                                                ?.copyWith(
                                              color: AppColors.error,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],

                                      const SizedBox(height: 18),
                                      ElevatedButton(
                                        key: const ValueKey(
                                          'login_submit_button',
                                        ),
                                        onPressed:
                                            canSubmit ? _handleLogin : null,
                                        child: const Text('تسجيل الدخول'),
                                      ),
                                      const SizedBox(height: 12),
                                      Center(
                                        child: TextButton(
                                          onPressed: _showForgotPasswordDialog,
                                          child: const Text('نسيت كلمة المرور؟'),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'حساب تجريبي: ${MockDatabase.demoUserPhone} • كلمة المرور: ${MockDatabase.demoUserPassword}',
                                        textAlign: TextAlign.center,
                                        style: textTheme.labelSmall?.copyWith(
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ] else ...[
                                      Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceMuted,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: colors.border,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.bolt_rounded,
                                              color: colors.primary,
                                              size: 36,
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'الدخول السريع للحساب التجريبي',
                                              textAlign: TextAlign.center,
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: colors.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'استعرض جميع السيارات وعروض التمويل بضغطة واحدة',
                                              textAlign: TextAlign.center,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                color: colors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      ElevatedButton.icon(
                                        key: const ValueKey(
                                          'login_quick_demo_button',
                                        ),
                                        onPressed: _handleQuickDemoLogin,
                                        icon: const Icon(Icons.bolt_rounded),
                                        label: const Text('الدخول الآن'),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),

                            // Overlapping Top Circular User Avatar
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF282D37)
                                    : colors.surfaceMuted,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colors.border,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.person_rounded,
                                size: 42,
                                color: isDark
                                    ? const Color(0xFF9EA5B1)
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Bottom 3 Quick Action Cards + App Version (Matching Reference)
                    Padding(
                      padding: const EdgeInsets.only(top: 28, bottom: 6),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _BottomQuickCard(
                                  key: const ValueKey('login_register_card'),
                                  icon: Icons.person_add_alt_1_outlined,
                                  label: 'فتح حساب',
                                  onTap: () => context.push(AppRoutes.register),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _BottomQuickCard(
                                  key: const ValueKey('login_contact_card'),
                                  icon: Icons.headset_mic_outlined,
                                  label: 'اتصل بنا',
                                  onTap: _showQuickContactSheet,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _BottomQuickCard(
                                  key: const ValueKey('login_guest_card'),
                                  icon: Icons.directions_car_outlined,
                                  label: 'دخول كزائر',
                                  onTap: _handleGuestLogin,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            '1.0.0 (241)',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Minimal geometric brand emblem matching the reference app's iconic simplicity,
/// tailored for our dealership brand ("النخبة للسيارات").
class _BrandWordmark extends StatelessWidget {
  const _BrandWordmark();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'النخبة',
              style: textTheme.headlineSmall?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 3),
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(top: 3),
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        Text(
          'للسيارات',
          style: textTheme.labelSmall?.copyWith(
            color: colors.textMuted,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AuthModePill extends StatelessWidget {
  const _AuthModePill({
    super.key,
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: isActive ? colors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isActive ? Colors.white : colors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isActive ? Colors.white : colors.textSecondary,
                        fontWeight: FontWeight.w700,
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

class _BottomQuickCard extends StatelessWidget {
  const _BottomQuickCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      height: 104,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: colors.primary, size: 30),
                const SizedBox(height: 10),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w700,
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
