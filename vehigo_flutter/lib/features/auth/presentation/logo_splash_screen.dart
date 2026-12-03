import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../core/models/user_profile.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../auth_provider.dart';

class LogoSplashScreen extends ConsumerStatefulWidget {
  const LogoSplashScreen({super.key});

  @override
  ConsumerState<LogoSplashScreen> createState() => _LogoSplashScreenState();
}

class _LogoSplashScreenState extends ConsumerState<LogoSplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1200), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final auth = ref.read(authProvider);
    if (auth.isAuthenticated) {
      switch (auth.role) {
        case UserRole.penyewa:
          context.go(AppRoutes.renterHome);
        case UserRole.mitra:
          context.go(AppRoutes.ownerDashboard);
        case UserRole.admin:
          context.go(AppRoutes.adminApp);
        case null:
          context.go(AppRoutes.pilihRole);
      }
    } else {
      context.go(AppRoutes.splash);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Image.asset(
          'assets/images/vehigo_logo.png',
          width: 220,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
