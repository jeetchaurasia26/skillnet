import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/features/auth/domain/entities/user_entity.dart';
import 'package:skillnet/features/auth/presentation/providers/auth_provider.dart';
import 'package:skillnet/features/auth/presentation/widgets/auth_widgets.dart';

class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  int _step = 0; // 0=intro, 1=aadhaar input, 2=pending, 3=done
  bool _isLoading = false;
  final _aadhaarCtrl = TextEditingController();

  @override
  void dispose() {
    _aadhaarCtrl.dispose();
    super.dispose();
  }

  Future<void> _startAadhaarVerification() async {
    if (_aadhaarCtrl.text.replaceAll(' ', '').length != 12) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Enter a valid 12-digit Aadhaar number'),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ));
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _step = 2; // pending
    });
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final level = userAsync.valueOrNull?.verificationLevel ?? VerificationLevel.none;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        backgroundColor: AppColors.bgBase,
        title: Text('Verification', style: AppTypography.titleMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _step == 0
            ? _IntroStep(
                key: const ValueKey(0),
                level: level,
                onStartAadhaar: () => setState(() => _step = 1),
              )
            : _step == 1
                ? _AadhaarStep(
                    key: const ValueKey(1),
                    controller: _aadhaarCtrl,
                    isLoading: _isLoading,
                    onSubmit: _startAadhaarVerification,
                  )
                : _step == 2
                    ? _PendingStep(key: const ValueKey(2))
                    : _DoneStep(key: const ValueKey(3)),
      ),
    );
  }
}

// ── Intro step ────────────────────────────────────────────────────────────────
class _IntroStep extends StatelessWidget {
  final VerificationLevel level;
  final VoidCallback onStartAadhaar;

  const _IntroStep({super.key, required this.level, required this.onStartAadhaar});

  @override
  Widget build(BuildContext context) {
    final tiers = [
      _Tier(
        icon: Icons.phone_iphone_rounded,
        title: 'Phone Verified',
        desc: 'Your phone number is verified via OTP',
        color: AppColors.success,
        isDone: true,
      ),
      _Tier(
        icon: Icons.badge_outlined,
        title: 'Aadhaar / Govt ID',
        desc: 'Verify your government ID to become identity-verified',
        color: AppColors.primary,
        isDone: level.index >= VerificationLevel.identity.index,
      ),
      _Tier(
        icon: Icons.workspace_premium_rounded,
        title: 'Premium Trust Badge',
        desc: 'Complete business registration for premium status',
        color: AppColors.verifiedPremium,
        isDone: level == VerificationLevel.premium,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      children: [
        // Hero
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 2),
            ),
            child: const Icon(Icons.verified_user_rounded,
                color: AppColors.primary, size: 48),
          ).animate().scale(delay: 100.ms, duration: 400.ms,
              curve: Curves.elasticOut),
        ),

        const SizedBox(height: AppSpacing.xl),

        Text('Build Trust on SkillNet',
            textAlign: TextAlign.center,
            style: AppTypography.headlineSmall
                .copyWith(fontWeight: FontWeight.w700))
            .animate(delay: 150.ms).fadeIn(),

        const SizedBox(height: 8),

        Text(
          'Verified profiles get 5x more leads and unlock premium features.',
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.textTertiary),
        ).animate(delay: 200.ms).fadeIn(),

        const SizedBox(height: AppSpacing.xl2),

        // Tiers
        ...tiers.asMap().entries.map((e) => _TierCard(
              tier: e.value,
              index: e.key,
            )),

        const SizedBox(height: AppSpacing.xl2),

        if (level.index < VerificationLevel.identity.index)
          SrnPrimaryButton(
            label: 'Verify with Aadhaar',
            icon: Icons.fingerprint_rounded,
            onPressed: onStartAadhaar,
          ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2, end: 0),

        if (level != VerificationLevel.none) ...[
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Current status: ${level.label}',
              style: AppTypography.labelMedium
                  .copyWith(color: AppColors.success),
            ),
          ),
        ],
      ],
    );
  }
}

class _TierCard extends StatelessWidget {
  final _Tier tier;
  final int index;
  const _TierCard({required this.tier, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: tier.isDone
            ? tier.color.withValues(alpha: 0.08)
            : AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: tier.isDone
              ? tier.color.withValues(alpha: 0.3)
              : AppColors.borderDefault,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: tier.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(tier.icon, color: tier.color, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tier.title, style: AppTypography.titleSmall),
                const SizedBox(height: 2),
                Text(tier.desc,
                    style: AppTypography.bodySmall
                        .copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Icon(
            tier.isDone ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
            color: tier.isDone ? tier.color : AppColors.textTertiary,
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: 250 + index * 80))
        .fadeIn()
        .slideX(begin: 0.1, end: 0);
  }
}

class _Tier {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  final bool isDone;
  const _Tier({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
    required this.isDone,
  });
}

// ── Aadhaar input step ────────────────────────────────────────────────────────
class _AadhaarStep extends StatelessWidget {
  final TextEditingController controller;
  final bool isLoading;
  final VoidCallback onSubmit;

  const _AadhaarStep({
    super.key,
    required this.controller,
    required this.isLoading,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Enter Aadhaar Number',
              style: AppTypography.headlineSmall
                  .copyWith(fontWeight: FontWeight.w700))
              .animate().fadeIn().slideY(begin: 0.1, end: 0),

          const SizedBox(height: 8),

          Text(
            'Your Aadhaar number is encrypted and stored securely. We never share it.',
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textTertiary),
          ).animate(delay: 80.ms).fadeIn(),

          const SizedBox(height: AppSpacing.xl2),

          SrnTextField(
            label: 'Aadhaar Number',
            hint: 'XXXX XXXX XXXX',
            controller: controller,
            keyboardType: TextInputType.number,
            prefixIcon: const Icon(Icons.badge_outlined,
                color: AppColors.textTertiary),
          ).animate(delay: 120.ms).fadeIn().slideY(begin: 0.1, end: 0),

          const SizedBox(height: AppSpacing.xl),

          Container(
            padding: const EdgeInsets.all(AppSpacing.base),
            decoration: BoxDecoration(
              color: AppColors.infoSurface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.lock_outline_rounded,
                    color: AppColors.info, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Powered by Digio — India\'s trusted eKYC platform. Your data is end-to-end encrypted.',
                    style: AppTypography.labelSmall
                        .copyWith(color: AppColors.info, height: 1.5),
                  ),
                ),
              ],
            ),
          ).animate(delay: 200.ms).fadeIn(),

          const Spacer(),

          SrnPrimaryButton(
            label: 'Send OTP to Aadhaar Mobile',
            isLoading: isLoading,
            onPressed: onSubmit,
          ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2, end: 0),

          const SizedBox(height: AppSpacing.base),
        ],
      ),
    );
  }
}

// ── Pending step ──────────────────────────────────────────────────────────────
class _PendingStep extends StatelessWidget {
  const _PendingStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.warningSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.hourglass_top_rounded,
                  color: AppColors.warning, size: 48),
            ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),

            const SizedBox(height: AppSpacing.xl),

            Text('Verification In Progress',
                style: AppTypography.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center)
                .animate(delay: 150.ms).fadeIn(),

            const SizedBox(height: 10),

            Text(
              'Your Aadhaar verification is being processed. This usually takes 5–30 minutes. We\'ll notify you when done.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textTertiary, height: 1.6),
            ).animate(delay: 200.ms).fadeIn(),

            const SizedBox(height: AppSpacing.xl2),

            SrnPrimaryButton(
              label: 'Back to Profile',
              onPressed: () => context.pop(),
            ).animate(delay: 350.ms).fadeIn(),
          ],
        ),
      ),
    );
  }
}

// ── Done step ─────────────────────────────────────────────────────────────────
class _DoneStep extends StatelessWidget {
  const _DoneStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: AppColors.successSurface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.verified_user_rounded,
                  color: AppColors.success, size: 48),
            ).animate().scale(duration: 500.ms, curve: Curves.elasticOut),

            const SizedBox(height: AppSpacing.xl),

            Text('Identity Verified! 🎉',
                style: AppTypography.headlineSmall
                    .copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center)
                .animate(delay: 150.ms).fadeIn(),

            const SizedBox(height: 10),

            Text(
              'You now have an Identity Verified badge. This will be visible on your profile.',
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textTertiary, height: 1.6),
            ).animate(delay: 200.ms).fadeIn(),

            const SizedBox(height: AppSpacing.xl2),

            SrnPrimaryButton(
              label: 'View My Profile',
              onPressed: () => context.pop(),
            ).animate(delay: 350.ms).fadeIn(),
          ],
        ),
      ),
    );
  }
}
