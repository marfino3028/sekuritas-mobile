import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../constants/app_routes.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/check_email_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/invitation_code_screen.dart';
import '../../features/home/presentation/screens/main_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/explore/presentation/screens/explore_screen.dart';
import '../../features/portfolio/presentation/screens/portfolio_screen.dart';
import '../../features/transaction/presentation/screens/transaction_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/kyc/presentation/screens/risk_profile_screen.dart';
import '../../features/kyc/presentation/screens/risk_result_screen.dart';
import '../../features/kyc/presentation/screens/ekyc_screen.dart';
import '../../features/kyc/presentation/screens/ktp_guide_screen.dart';
// personal_data_screen.dart, bank_data_screen.dart, signature_screen.dart:
// alur lama, sudah digabung ke EkycScreen (PART 6). File belum dihapus,
// hanya dilepas dari routing di bawah ini sampai dikonfirmasi aman dihapus.
import '../../features/kyc/presentation/screens/kyc_success_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/products/presentation/screens/product_detail_screen.dart';
import '../../features/products/presentation/screens/subscribe_screen.dart';
import '../../features/info/presentation/screens/article_detail_screen.dart';
import '../../features/info/presentation/screens/event_detail_screen.dart';
import '../../features/info/presentation/screens/about_screen.dart';
import '../../features/info/presentation/screens/contact_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Jangan recreate GoRouter saat auth berubah (penyebab layar hitam saat logout).
  // Router dibuat SEKALI; refreshListenable memicu evaluasi ulang redirect.
  final authRefresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, __) => authRefresh.value++);
  ref.onDispose(authRefresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isOnSplash = state.matchedLocation == AppRoutes.splash;
      final isOnAuth = state.matchedLocation.startsWith('/register') ||
          state.matchedLocation.startsWith('/check-email') ||
          state.matchedLocation.startsWith('/login') ||
          state.matchedLocation.startsWith('/invitation-code');

      if (authState.status == AuthStatus.unknown) return null;

      if (authState.status == AuthStatus.unauthenticated) {
        if (!isOnAuth && !isOnSplash) return AppRoutes.login;
        return null;
      }

      if (authState.status == AuthStatus.authenticated) {
        if (isOnAuth || isOnSplash) return AppRoutes.main;
        return null;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkEmail,
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return CheckEmailScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.invitationCode,
        builder: (context, state) => const InvitationCodeScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.main,
            redirect: (_, __) => AppRoutes.home,
          ),
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.portfolio,
            builder: (context, state) => const PortfolioScreen(),
          ),
          GoRoute(
            path: AppRoutes.explore,
            builder: (context, state) => const ExploreScreen(),
          ),
          GoRoute(
            path: AppRoutes.transaction,
            builder: (context, state) => const TransactionScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.riskProfile,
        builder: (context, state) => const RiskProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.riskResult,
        builder: (context, state) {
          final result = state.extra as String? ?? 'Moderat';
          return RiskResultScreen(riskType: result);
        },
      ),
      GoRoute(
        path: AppRoutes.ekyc,
        builder: (context, state) => const EkycScreen(),
      ),
      GoRoute(
        path: AppRoutes.ktpGuide,
        builder: (context, state) => const KtpGuideScreen(),
      ),
      // personalData / bankData / signature: route dinonaktifkan, lihat catatan import di atas.
      GoRoute(
        path: AppRoutes.kycSuccess,
        builder: (context, state) => const KycSuccessScreen(),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.productDetail,
        builder: (context, state) =>
            ProductDetailScreen(fundId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0),
      ),
      GoRoute(
        path: AppRoutes.subscribe,
        builder: (context, state) =>
            SubscribeScreen(fundId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0),
      ),
      GoRoute(
        path: AppRoutes.articleDetail,
        builder: (context, state) => ArticleDetailScreen(slug: state.pathParameters['slug'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.eventDetail,
        builder: (context, state) => EventDetailScreen(code: state.pathParameters['code'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.about,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: AppRoutes.contact,
        builder: (context, state) => const ContactScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Halaman tidak ditemukan: ${state.error}'),
      ),
    ),
  );
});
