import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../features/admin/presentation/admin_dashboard_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/logo_splash_screen.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/pilih_role_screen.dart';
import '../../features/auth/presentation/signup_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/owner/presentation/owner_add_vehicle_screen.dart';
import '../../features/owner/presentation/owner_dashboard_screen.dart';
import '../../features/owner/presentation/owner_fleet_screen.dart';
import '../../features/owner/presentation/owner_order_detail_screen.dart';
import '../../features/owner/presentation/owner_orders_screen.dart';
import '../../features/owner/presentation/owner_profile_screen.dart';
import '../../features/renter/presentation/booking_flow_screen.dart';
import '../../features/renter/presentation/booking_gateway_screen.dart';
import '../../features/renter/presentation/booking_payment_screen.dart';
import '../../features/renter/presentation/chat_detail_screen.dart';
import '../../features/renter/presentation/inspection_screen.dart';
import '../../features/renter/presentation/renter_chat_list_screen.dart';
import '../../features/renter/presentation/renter_home_screen.dart';
import '../../features/renter/presentation/renter_notifications_screen.dart';
import '../../features/renter/presentation/renter_order_detail_screen.dart';
import '../../features/renter/presentation/renter_orders_screen.dart';
import '../../features/renter/presentation/renter_profile_screen.dart';
import '../../features/renter/presentation/renter_profile_confirm_screen.dart';
import '../../features/renter/presentation/terms_screen.dart';
import '../../features/renter/presentation/renter_verification_screen.dart';
import '../../features/renter/presentation/search_results_screen.dart';
import '../../features/renter/presentation/vehicle_detail_screen.dart';
import '../../shared/widgets/app_placeholder_screen.dart';
import '../../shared/widgets/main_shell_scaffold.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.logoSplash,
    routes: [
      GoRoute(
        path: AppRoutes.logoSplash,
        builder: (_, _) => const LogoSplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding1,
        builder: (_, _) => const OnboardingScreen(initialPage: 0),
      ),
      GoRoute(
        path: AppRoutes.onboarding2,
        builder: (_, _) => const OnboardingScreen(initialPage: 1),
      ),
      GoRoute(
        path: AppRoutes.onboarding3,
        builder: (_, _) => const OnboardingScreen(initialPage: 2),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, _) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.pilihRole,
        builder: (_, _) => const PilihRoleScreen(),
      ),

      // Renter 5-tab Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShellScaffold(
          navigationShell: navigationShell,
          items: const [
            ShellTabItem(
              label: 'Beranda',
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
            ),
            ShellTabItem(
              label: 'Pesanan',
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long,
            ),
            ShellTabItem(
              label: 'Chat',
              icon: Icons.chat_bubble_outline,
              activeIcon: Icons.chat_bubble,
            ),
            ShellTabItem(
              label: 'Notifikasi',
              icon: Icons.notifications_outlined,
              activeIcon: Icons.notifications,
            ),
            ShellTabItem(
              label: 'Profil',
              icon: Icons.person_outline,
              activeIcon: Icons.person,
            ),
          ],
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.renterHome,
                builder: (_, _) => const RenterHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.renterOrders,
                builder: (_, _) => const RenterOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.renterChat,
                builder: (_, _) => const RenterChatListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.renterNotifications,
                builder: (_, _) => const RenterNotificationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.renterProfile,
                builder: (_, _) => const RenterProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Renter Stack Screens
      GoRoute(
        path: AppRoutes.vehicleDetail,
        builder: (_, state) => VehicleDetailScreen(
          vehicleId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.searchResults,
        builder: (_, _) => const SearchResultsScreen(),
      ),
      GoRoute(
        path: AppRoutes.bookingGateway,
        builder: (_, state) => BookingGatewayScreen(
          vehicleId: state.uri.queryParameters['vehicleId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingCheckout,
        builder: (_, state) => BookingCheckoutScreen(
          vehicleId: state.uri.queryParameters['vehicleId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.bookingPayment,
        builder: (_, state) => BookingPaymentScreen(
          orderId: state.uri.queryParameters['orderId'] ?? '',
          total: num.tryParse(state.uri.queryParameters['total'] ?? '') ?? 705000,
          code: state.uri.queryParameters['code'] ?? '#PKP-2026042501',
        ),
      ),
      GoRoute(
        path: AppRoutes.inspection,
        builder: (_, state) => InspectionScreen(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.renterOrderDetail,
        builder: (_, state) => RenterOrderDetailScreen(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.chatDetail,
        builder: (_, state) => ChatDetailScreen(
          chatId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.renterProfileEdit,
        builder: (_, _) => const RenterProfileConfirmScreen(),
      ),
      GoRoute(
        path: AppRoutes.renterVerification,
        builder: (_, _) => const RenterVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.appSettings,
        builder: (_, _) => const AppPlaceholderScreen(title: 'Pengaturan'),
      ),
      GoRoute(
        path: AppRoutes.helpCenter,
        builder: (_, _) => const AppPlaceholderScreen(title: 'Pusat Bantuan'),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (_, _) => const TermsScreen(),
      ),

      // Owner 5-tab Shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShellScaffold(
          navigationShell: navigationShell,
          items: const [
            ShellTabItem(
              label: 'Dashboard',
              icon: Icons.dashboard_outlined,
              activeIcon: Icons.dashboard,
            ),
            ShellTabItem(
              label: 'Pesanan',
              icon: Icons.receipt_long_outlined,
              activeIcon: Icons.receipt_long,
            ),
            ShellTabItem(
              label: 'Armada',
              icon: Icons.directions_car_outlined,
              activeIcon: Icons.directions_car,
            ),
            ShellTabItem(
              label: 'Chat',
              icon: Icons.chat_bubble_outline,
              activeIcon: Icons.chat_bubble,
            ),
            ShellTabItem(
              label: 'Profil',
              icon: Icons.storefront_outlined,
              activeIcon: Icons.storefront,
            ),
          ],
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ownerDashboard,
                builder: (_, _) => const OwnerDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ownerOrders,
                builder: (_, _) => const OwnerOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ownerFleet,
                builder: (_, _) => const OwnerFleetScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ownerChat,
                builder: (_, _) => const RenterChatListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.ownerProfile,
                builder: (_, _) => const OwnerProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Owner Stack Screens
      GoRoute(
        path: AppRoutes.ownerAddVehicle,
        builder: (_, _) => const OwnerAddVehicleScreen(),
      ),
      GoRoute(
        path: AppRoutes.ownerOrderDetail,
        builder: (_, state) => OwnerOrderDetailScreen(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.ownerBusinessProfile,
        builder: (_, _) =>
            const AppPlaceholderScreen(title: 'Profil Usaha & Legalitas'),
      ),
      GoRoute(
        path: AppRoutes.ownerVerification,
        builder: (_, _) =>
            const AppPlaceholderScreen(title: 'Verifikasi Mitra'),
      ),

      // Admin
      GoRoute(
        path: AppRoutes.adminApp,
        builder: (_, _) => const AdminDashboardScreen(),
      ),
    ],
  );
});
