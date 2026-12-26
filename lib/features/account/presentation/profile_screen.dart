import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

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
    _emailController = TextEditingController(
      text: hasRealUser ? user.email : '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ref.read(authProvider.notifier).updateProfile(
          name: _nameController.text,
          phone: _phoneController.text,
          email: _emailController.text,
        );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('تم حفظ بيانات العميل بنجاح'),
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
        title: const Text('بيانات العميل'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Container(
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
                  'معلوماتك الشخصية',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'تُستخدم هذه البيانات تلقائياً عند حجز السيارات وتقديم طلبات التمويل.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const ValueKey('profile_name_field'),
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if ((value?.trim() ?? '').length < 3) {
                      return 'يرجى إدخال الاسم الكامل (3 أحرف على الأقل)';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile_phone_field'),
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
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile_email_field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    final trimmed = value?.trim() ?? '';
                    if (!RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$')
                        .hasMatch(trimmed)) {
                      return 'يرجى إدخال بريد إلكتروني صحيح';
                    }
                    return null;
                  },
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  key: const ValueKey('profile_save_button'),
                  onPressed: _saveProfile,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('حفظ التغييرات'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
