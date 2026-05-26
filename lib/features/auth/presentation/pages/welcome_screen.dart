import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_widgets.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    // Listen for errors
    ref.listen(authNotifierProvider, (_, next) {
      if (next.hasError && next.failure != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure!.message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: Stack(
        children: [
          // ── Background glow orbs ───────────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Main content ───────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 60),

                  // Logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primarySurface,
                      border: Border.all(color: AppColors.glassBorder, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGlow,
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'SN',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .scale(begin: const Offset(0.7, 0.7), curve: Curves.easeOutBack),

                  const SizedBox(height: 24),

                  // Title
                  Text(
                    'SkillNet',
                    style: AppTypography.headlineLarge.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                      .animate(delay: 150.ms)
                      .fadeIn(duration: 400.ms)
                      .slideY(begin: 0.3, end: 0),

                  const SizedBox(height: 8),

                  Text(
                    "India's Skill Economy Infrastructure",
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColors.textTertiary),
                  )
                      .animate(delay: 250.ms)
                      .fadeIn(duration: 400.ms),

                  const Spacer(),

                  // ── Glass card with auth buttons ─────────────────────
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusXl2),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          color: AppColors.glassWhite,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusXl2),
                          border: Border.all(
                              color: AppColors.glassBorder, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Get Started',
                              style: AppTypography.titleLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Find skills or showcase yours',
                              style: AppTypography.bodySmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),

                            // Phone
                            SrnPrimaryButton(
                              label: 'Continue with Phone',
                              icon: Icons.phone_android_rounded,
                              onPressed: () => context.push(AppRoutes.phoneInput),
                            ),

                            const SizedBox(height: 12),

                            // Google
                            SrnSocialButton(
                              label: 'Continue with Google',
                              iconPath: 'assets/icons/google.svg',
                              fallbackIcon: Icons.g_mobiledata_rounded,
                              isLoading: authState.isLoading,
                              onPressed: () async {
                                final ok = await ref
                                    .read(authNotifierProvider.notifier)
                                    .signInWithGoogle();
                                if (ok && context.mounted) {
                                  context.go(AppRoutes.accountType);
                                }
                              },
                            ),

                            const SizedBox(height: 12),

                            // Email
                            SrnSocialButton(
                              label: 'Continue with Email',
                              fallbackIcon: Icons.email_outlined,
                              onPressed: () => context.push(AppRoutes.emailLogin),
                            ),

                            const SizedBox(height: 20),

                            // T&C
                            Text(
                              'By continuing you agree to our Terms of Service & Privacy Policy',
                              textAlign: TextAlign.center,
                              style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.textDisabled,
                                  height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                      .animate(delay: 400.ms)
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.4, end: 0),

                  const SizedBox(height: AppSpacing.xl2),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
