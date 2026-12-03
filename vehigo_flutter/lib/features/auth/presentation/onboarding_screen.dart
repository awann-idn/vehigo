import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/app_primary_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});

  final int initialPage;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage.clamp(0, 2);
    _controller = PageController(initialPage: _page);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    } else {
      context.go(AppRoutes.login);
    }
  }

  void _prev() {
    if (_page > 0) {
      _controller.previousPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  Widget _twoToneTitle(List<(String, bool)> parts) {
    return Text.rich(
      TextSpan(
        children: [
          for (final (text, dark) in parts)
            TextSpan(
              text: text,
              style: AppTypography.h2.copyWith(
                color: dark ? AppColors.primary : AppColors.textMuted,
              ),
            ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _checkCard(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.success, width: 1.5),
            ),
            child: const Icon(Icons.check, size: 16, color: AppColors.success),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slide(int idx) {
    switch (idx) {
      case 0:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/onboarding_phone.jpg',
                height: 210,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _twoToneTitle(const [
              ('Temukan Kendaraan\n', true),
              ('Impian Anda', false),
            ]),
            const SizedBox(height: AppSpacing.base),
            Text(
              'Ribuan pilihan kendaraan siap menemani perjalanan Anda. Sewa lebih cepat dan mudah dari mana saja',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        );
      case 1:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/car_onboarding2.png',
                height: 190,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _twoToneTitle(const [
              ('Sewa Kendaraan\natau ', true),
              ('Jadi Pemilik?', false),
            ]),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Butuh kendaraan untuk perjalanan? Atau punya kendaraan yang ingin disewakan? Di Vehigo, Anda bisa melakukan keduanya dengan mudah!',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.base),
            _checkCard(
              'Akses ribuan pilihan kendaraan berkualitas dan mitra rental terpercaya',
            ),
            _checkCard(
              'Dapatkan laporan dan grafik analitik otomatis dari hasil penyewaan kendaraan Anda',
            ),
          ],
        );
      default:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.success.withValues(alpha: 0.06),
                border: Border.all(color: AppColors.success, width: 2),
              ),
              child: const Icon(
                Icons.verified_user_outlined,
                size: 68,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _twoToneTitle(const [
              ('Transaksi\n', true),
              ('Aman ', false),
              ('& ', true),
              ('Terpercaya', false),
            ]),
            const SizedBox(height: AppSpacing.base),
            Text(
              'Semua transaksi dilindungi oleh sistem keamanan kami. Nikmati penyewaan kendaraan tanpa rasa khawatir.',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Image.asset('assets/images/vehigo_mark.png', height: 28),
                  if (_page < 2)
                    TextButton(
                      onPressed: () => context.go(AppRoutes.login),
                      child: Text(
                        'Lewati',
                        style: AppTypography.body.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: 3,
                  onPageChanged: (idx) => setState(() => _page = idx),
                  itemBuilder: (context, idx) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 420),
                      child: _slide(idx),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (idx) {
                  final active = idx == _page;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 10 : 8,
                    height: active ? 10 : 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active ? AppColors.primary : AppColors.border,
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_page == 1)
                Row(
                  children: [
                    Expanded(
                      child: AppPrimaryButton(
                        label: '< KEMBALI',
                        variant: AppButtonVariant.secondary,
                        onPressed: _prev,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppPrimaryButton(label: 'LANJUT', onPressed: _next),
                    ),
                  ],
                )
              else
                AppPrimaryButton(
                  label: _page == 2 ? 'MULAI SEKARANG' : 'LANJUT',
                  onPressed: _next,
                ),
              const SizedBox(height: AppSpacing.base),
              Text(
                _page == 2
                    ? 'Dengan melanjutkan, Anda menyetujui Syarat & Ketentuan kami.'
                    : '© 2026 Vehigo Indonesia. Seluruh Hak Cipta Dilindungi.',
                style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.base),
            ],
          ),
        ),
      ),
    );
  }
}
