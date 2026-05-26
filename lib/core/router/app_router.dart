import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillnet/features/auth/presentation/pages/account_type_screen.dart';
import 'package:skillnet/features/auth/presentation/pages/onboarding_screens.dart';
import 'package:skillnet/features/auth/presentation/pages/otp_verify_screen.dart';
import 'package:skillnet/features/auth/presentation/pages/phone_input_screen.dart';
import 'package:skillnet/features/auth/presentation/pages/splash_screen.dart';
import 'package:skillnet/features/auth/presentation/pages/welcome_screen.dart';
import 'package:skillnet/features/home/presentation/pages/home_screen.dart';
import 'package:skillnet/features/search/presentation/pages/search_screen.dart';
import 'package:skillnet/features/chat/presentation/pages/messages_screen.dart';
import 'package:skillnet/features/profile/presentation/pages/profile_screen.dart';
import 'package:skillnet/features/requirements/presentation/pages/post_requirement_screen.dart';
import 'package:skillnet/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:skillnet/features/verification/presentation/pages/verification_screen.dart';
import 'package:skillnet/core/constants/app_colors.dart';

part 'app_router.g.dart';

// ── Route names ───────────────────────────────────────────────────────────────
abstract final class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String phoneInput = '/auth/phone';
  static const String otpVerify = '/auth/otp';
  static const String emailLogin = '/auth/email';
  static const String accountType = '/auth/account-type';
  static const String onboardingBusiness = '/onboarding/business';
  static const String onboardingCustomer = '/onboarding/customer';
  static const String onboardingDigital = '/onboarding/digital';
  static const String onboardingService = '/onboarding/service';
  static const String home = '/home';
  static const String search = '/search';
  static const String postRequirement = '/requirements/post';
  static const String requirementDetail = '/requirements/:id';
  static const String messages = '/messages';
  static const String chatDetail = '/messages/:chatId';
  static const String profile = '/profile';
  static const String profileDetail = '/profile/:userId';
  static const String editProfile = '/profile/edit';
  static const String verification = '/verification';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String myRequirements = '/my-requirements';
  static const String myBids = '/my-bids';
}

// ── Router provider ───────────────────────────────────────────────────────────
@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    routes: [
      // ── Auth ──────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.splash,
        builder: (ctx, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (ctx, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.phoneInput,
        builder: (ctx, state) => const PhoneInputScreen(),
      ),
      GoRoute(
        path: AppRoutes.otpVerify,
        builder: (ctx, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          return OtpVerifyScreen(phoneNumber: phone);
        },
      ),
      GoRoute(
        path: AppRoutes.emailLogin,
        builder: (ctx, state) => const _PlaceholderScreen(label: 'Email Login'),
      ),
      GoRoute(
        path: AppRoutes.accountType,
        builder: (ctx, state) => const AccountTypeScreen(),
      ),
      // ── Onboarding ────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.onboardingBusiness,
        builder: (ctx, state) => const OnboardingBusinessScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingCustomer,
        builder: (ctx, state) => const OnboardingCustomerScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingDigital,
        builder: (ctx, state) =>
            const OnboardingProviderScreen(isDigital: true),
      ),
      GoRoute(
        path: AppRoutes.onboardingService,
        builder: (ctx, state) =>
            const OnboardingProviderScreen(isDigital: false),
      ),
      // ── Main shell ────────────────────────────────────────────────
      ShellRoute(
        builder: (ctx, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (ctx, state) => const HomeScreen(),
          ),
          GoRoute(
            path: AppRoutes.search,
            builder: (ctx, state) => const SearchScreen(),
          ),
          GoRoute(
            path: AppRoutes.messages,
            builder: (ctx, state) => const MessagesScreen(),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (ctx, state) => const ProfileScreen(),
          ),
        ],
      ),
      // ── Requirement ───────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.postRequirement,
        builder: (ctx, state) => const PostRequirementScreen(),
      ),
      GoRoute(
        path: AppRoutes.requirementDetail,
        builder: (ctx, state) => _PlaceholderScreen(
            label: 'Requirement ${state.pathParameters['id']}'),
      ),
      // ── Chat ──────────────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.chatDetail,
        builder: (ctx, state) =>
            _PlaceholderScreen(label: 'Chat ${state.pathParameters['chatId']}'),
      ),
      // ── Profile detail ────────────────────────────────────────────
      GoRoute(
        path: AppRoutes.profileDetail,
        builder: (ctx, state) => _PlaceholderScreen(
            label: 'Profile ${state.pathParameters['userId']}'),
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (ctx, state) => const _PlaceholderScreen(label: 'Edit Profile'),
      ),
      GoRoute(
        path: AppRoutes.verification,
        builder: (ctx, state) => const VerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (ctx, state) => const _PlaceholderScreen(label: 'Settings'),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (ctx, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.myRequirements,
        builder: (ctx, state) =>
            const _PlaceholderScreen(label: 'My Requirements'),
      ),
      GoRoute(
        path: AppRoutes.myBids,
        builder: (ctx, state) => const _PlaceholderScreen(label: 'My Bids'),
      ),
    ],
    errorBuilder: (ctx, state) =>
        _PlaceholderScreen(label: 'Error: ${state.error}'),
  );
}

// ── Bottom nav shell ──────────────────────────────────────────────────────────
class _MainShell extends StatelessWidget {
  final Widget child;
  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    int selectedIndex() {
      if (location.startsWith('/search')) return 1;
      if (location.startsWith('/messages')) return 2;
      if (location.startsWith('/profile')) return 3;
      return 0;
    }

    void onTabTap(int i) {
      switch (i) {
        case 0: context.go(AppRoutes.home);
        case 1: context.go(AppRoutes.search);
        case 2: context.go(AppRoutes.messages);
        case 3: context.go(AppRoutes.profile);
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F1419),
          border: Border(
              top: BorderSide(color: Color(0xFF1E2832), width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex(),
          onDestinationSelected: onTabTap,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'Explore',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: Icon(Icons.chat_bubble_rounded),
              label: 'Messages',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ── Generic placeholder for unimplemented screens ─────────────────────────────
class _PlaceholderScreen extends StatelessWidget {
  final String label;
  const _PlaceholderScreen({required this.label});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(title: Text(label)),
      body: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primary,
            fontFamily: 'Inter',
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}
