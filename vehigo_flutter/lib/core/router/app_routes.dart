/// Route path constants mapped 1:1 from `src/navigation/types.ts`.
abstract final class AppRoutes {
  // Public & Auth
  static const logoSplash = '/logo-splash';
  static const splash = '/splash';
  static const onboarding1 = '/onboarding-1';
  static const onboarding2 = '/onboarding-2';
  static const onboarding3 = '/onboarding-3';
  static const login = '/login';
  static const signup = '/signup';
  static const pilihRole = '/pilih-role';

  // Owner Registration (5 steps)
  static const ownerReg1 = '/owner-reg/1';
  static const ownerReg2 = '/owner-reg/2';
  static const ownerReg3 = '/owner-reg/3';
  static const ownerReg4 = '/owner-reg/4';
  static const ownerReg5 = '/owner-reg/5';

  // Owner Tabs
  static const ownerDashboard = '/owner/dashboard';
  static const ownerOrders = '/owner/orders';
  static const ownerFleet = '/owner/fleet';
  static const ownerChat = '/owner/chat';
  static const ownerProfile = '/owner/profile';

  // Owner Stack Screens
  static const ownerVerification = '/owner/verification';
  static const ownerBusinessProfile = '/owner/business-profile';
  static const ownerAlerts = '/owner/alerts';
  static const ownerOrderDetail = '/owner/order/:id';
  static const ownerVehicleDetail = '/owner/vehicle/:id';
  static const ownerAvailability = '/owner/availability/:id';
  static const ownerAddVehicle = '/owner/vehicle-add';
  static const ownerChatDetail = '/owner/chat/:id';

  // Renter Tabs
  static const renterHome = '/renter/home';
  static const renterOrders = '/renter/orders';
  static const renterChat = '/renter/chat';
  static const renterNotifications = '/renter/notifications';
  static const renterProfile = '/renter/profile';

  // Renter Stack Screens
  static const vehicleDetail = '/vehicle/:id';
  static const searchResults = '/search';
  static const datePicker = '/date-picker';
  static const mitraProfile = '/mitra/:id';
  static const reviews = '/reviews';
  static const bookingGateway = '/booking/gateway';
  static const bookingIdentity = '/booking/identity';
  static const bookingCheckout = '/booking/checkout';
  static const bookingPayment = '/booking/payment';
  static const terms = '/terms';
  static const renterOrderDetail = '/renter/order/:id';
  static const inspection = '/inspection/:id';
  static const rating = '/rating/:id';
  static const chatDetail = '/chat/:id';
  static const renterProfileEdit = '/renter/profile/edit';
  static const renterVerification = '/renter/verification';
  static const appSettings = '/settings';
  static const helpCenter = '/help';

  // Admin
  static const adminApp = '/admin';
}
