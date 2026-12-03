import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_primary_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Email dan kata sandi wajib diisi.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await supabase.auth.signInWithPassword(email: email, password: password);
      await ref.read(authProvider.notifier).refreshProfile();
      if (!mounted) return;
      final role = ref.read(authProvider).role;
      switch (role) {
        case UserRole.penyewa:
          context.go(AppRoutes.renterHome);
        case UserRole.mitra:
          context.go(AppRoutes.ownerDashboard);
        case UserRole.admin:
          context.go(AppRoutes.adminApp);
        case null:
          context.go(AppRoutes.pilihRole);
      }
    } catch (err) {
      if (mounted) {
        setState(() => _error = err.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text('Selamat datang\nkembali!', style: AppTypography.h1),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Sewa kendaraan impian Anda dengan lebih cepat dan aman dengan Vehigo!',
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppTextField(
                controller: _emailController,
                label: 'Email atau No. Telepon',
                hintText: 'nama@email.com',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.base),
              AppTextField(
                controller: _passwordController,
                label: 'Kata Sandi',
                hintText: 'Masukkan kata sandi Anda',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _handleLogin(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    'Lupa Sandi?',
                    style: AppTypography.bodySm.copyWith(color: AppColors.secondary),
                  ),
                ),
              ),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: AppTypography.bodySm.copyWith(color: AppColors.danger),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'LOGIN',
                loading: _loading,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: AppSpacing.md),
              AppPrimaryButton(
                label: 'LOGIN SEBAGAI TAMU*',
                variant: AppButtonVariant.secondary,
                onPressed: () => context.go(AppRoutes.renterHome),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Text(
                  '*Jelajahi aplikasi tanpa akun. Beberapa fitur mungkin terbatas.',
                  style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Belum punya akun? ', style: AppTypography.bodySm),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.signup),
                    child: Text(
                      'Daftar Sekarang',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
