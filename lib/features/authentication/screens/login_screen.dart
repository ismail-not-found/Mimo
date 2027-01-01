/// Mimo — Login screen (koyu tema).
/// E-posta/şifre ile Supabase Auth girişi. "Beni Hatırla" ile email/şifre
/// Hive'de lokal olarak saklanır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mimo/core/components/initial_avatar.dart';
import 'package:mimo/core/components/pill_button.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/authentication/auth_provider.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = false;

  static const _rememberMeBoxName = 'remember_me';

  @override
  void initState() {
    super.initState();
    _loadRememberMe();
  }

  Future<void> _loadRememberMe() async {
    final box = await Hive.openBox(_rememberMeBoxName);
    final saved = box.get('remember_me');
    if (saved != null && saved is Map) {
      setState(() {
        _emailController.text = saved['email'] ?? '';
        _passwordController.text = saved['password'] ?? '';
        _rememberMe = saved['enabled'] ?? false;
      });
    }
  }

  Future<void> _saveRememberMe() async {
    final box = await Hive.openBox(_rememberMeBoxName);
    await box.put('remember_me', {
      'email': _emailController.text.trim(),
      'password': _passwordController.text,
      'enabled': _rememberMe,
    });
  }

  Future<void> _clearRememberMe() async {
    final box = await Hive.openBox(_rememberMeBoxName);
    await box.delete('remember_me');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'E-posta adresi gereklidir';
    }
    if (!value.contains('@') || !value.contains('.')) {
      return 'Geçerli bir e-posta adresi girin';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre gereklidir';
    }
    return null;
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;

    final notifier = ref.read(authNotifierProvider.notifier);
    final success = await notifier.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (!success) {
      final state = ref.read(authNotifierProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.value?.error ?? 'Giriş yapılamadı'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    // Remember me kaydı
    if (_rememberMe) {
      await _saveRememberMe();
    } else {
      await _clearRememberMe();
    }

    if (!mounted) return;

    final inviteCode = GoRouterState.of(context).uri.queryParameters['invite'];
    if (inviteCode != null && inviteCode.isNotEmpty) {
      context.go(
        notifier.currentProfile?.onboardingCompleted == true
            ? '/invitation/$inviteCode'
            : '${AppRoutes.profileSetup}?invite=$inviteCode',
      );
    } else if (notifier.currentProfile?.onboardingCompleted == true) {
      context.go(AppRoutes.home);
    } else {
      context.go(AppRoutes.profileSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authNotifierProvider);
    final isLoading = authAsync.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimens.pagePadding),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const InitialAvatar(name: 'Mimo', size: 64),
                  const SizedBox(height: AppDimens.spacingL),
                  const Text(
                    'Hoş geldiniz!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingS),
                  Text(
                    'Sevdiğiniz birine not bırakmaya başlayın.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppDimens.spacingXxl),

                  // Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                    decoration: InputDecoration(
                      labelText: 'E-posta',
                      hintText: 'ornek@email.com',
                      prefixIcon: const Icon(Icons.email_rounded),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingM),

                  // Password
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    validator: _validatePassword,
                    decoration: InputDecoration(
                      labelText: 'Şifre',
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingS),

                  // Remember me row + forgot password (same row)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: isLoading
                                ? null
                                : (value) => setState(() => _rememberMe = value ?? false),
                            activeColor: AppColors.primary,
                          ),
                          const SizedBox(width: AppDimens.spacingS),
                          const Text(
                            'Beni Hatırla',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => context.go('/forgot-password'),
                        child: const Text(
                          'Şifrenizi mi unuttunuz?',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Submit
                  SizedBox(
                    height: AppDimens.buttonHeight,
                    child: PillButton(
                      text: 'Giriş yap',
                      variant: PillButtonVariant.primary,
                      onPressed: () {
                        _signIn();
                      },
                      enabled: !isLoading,
                    ),
                  ),
                  const SizedBox(height: AppDimens.spacingL),

                  // Sign up link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Hesabınız yok mu? ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => context.go('/register'),
                        child: const Text(
                          'Kayıt ol',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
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
      ),
    );
  }
}
