import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/booking/domain/entities/booking.dart';
import '../../features/booking/presentation/pages/booking_detail_page.dart';
import '../../features/booking/presentation/pages/booking_page.dart';
import '../../features/profile/presentation/pages/history_page.dart';
import '../shell/main_shell.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      GoRoute(path: '/dashboard', builder: (_, __) => const MainShell()),
      GoRoute(path: '/history', builder: (_, __) => const HistoryPage()),
      GoRoute(
        path: '/booking',
        builder: (_, state) => BookingPage(preselectedServiceId: state.extra as String?),
      ),
      GoRoute(
        path: '/booking-detail',
        builder: (_, state) => BookingDetailPage(booking: state.extra as Booking),
      ),
    ],
  );
}
