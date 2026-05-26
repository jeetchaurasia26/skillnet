import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import '../../domain/entities/user_entity.dart';
import '../widgets/auth_widgets.dart';

class AccountTypeScreen extends ConsumerStatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  ConsumerState<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends ConsumerState<AccountTypeScreen> {
  AccountType? _selected;

  final List<_AccountTypeCard> _cards = const [
    _AccountTypeCard(
      type: AccountType.business,
      icon: Icons.business_center_rounded,
      gradient: [Color(0xFF00FF87), Color(0xFF00C9FF)],
    ),
    _AccountTypeCard(
      type: AccountType.customer,
      icon: Icons.person_search_rounded,
      gradient: [Color(0xFFFFD700), Color(0xFFFF8C00)],
    ),
    _AccountTypeCard(
      type: AccountType.digitalSkill,
      icon: Icons.laptop_mac_rounded,
      gradient: [Color(0xFFAA00FF), Color(0xFF00C9FF)],
    ),
    _AccountTypeCard(
      type: AccountType.serviceProvider,
      icon: Icons.handyman_rounded,
      gradient: [Color(0xFFFF006E), Color(0xFFFF8C00)],
    ),
  ];

  Future<void> _proceed() async {
    if (_selected == null) return;

    switch (_selected!) {
      case AccountType.business:
        context.go(AppRoutes.onboardingBusiness);
      case AccountType.customer:
        context.go(AppRoutes.onboardingCustomer);
      case AccountType.digitalSkill:
        context.go(AppRoutes.onboardingDigital);
      case AccountType.serviceProvider:
        context.go(AppRoutes.onboardingService);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xl2),

              Text('I am a...',
                  style: AppTypography.headlineMedium
                      .copyWith(fontWeight: FontWeight.w700))
                  .animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),

              const SizedBox(height: 8),

              Text(
                'Choose your primary role on SkillNet',
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textTertiary),
              ).animate(delay: 100.ms).fadeIn(),

              const SizedBox(height: AppSpacing.xl2),

              // ── Account type cards grid ──────────────────────────────
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: _cards.length,
                  itemBuilder: (ctx, i) {
                    final card = _cards[i];
                    final isSelected = _selected == card.type;
                    return _AccountTypeCardWidget(
                      card: card,
                      isSelected: isSelected,
                      onTap: () => setState(() => _selected = card.type),
                    ).animate(delay: Duration(milliseconds: 150 + i * 80))
                        .fadeIn(duration: 400.ms)
                        .slideY(begin: 0.3, end: 0);
                  },
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              SrnPrimaryButton(
                label: 'Continue',
                isDisabled: _selected == null,
                onPressed: _proceed,
              ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.3, end: 0),

              const SizedBox(height: AppSpacing.xl2),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTypeCard {
  final AccountType type;
  final IconData icon;
  final List<Color> gradient;
  const _AccountTypeCard({
    required this.type,
    required this.icon,
    required this.gradient,
  });
}

class _AccountTypeCardWidget extends StatelessWidget {
  final _AccountTypeCard card;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeCardWidget({
    required this.card,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderDefault,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: AppColors.primaryGlow, blurRadius: 20)]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Gradient icon container
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: card.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(card.icon, color: Colors.white, size: 28),
            ),

            const SizedBox(height: 12),

            Text(
              card.type.label,
              textAlign: TextAlign.center,
              style: AppTypography.titleSmall.copyWith(
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              card.type.sublabel,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textTertiary,
                height: 1.4,
              ),
            ),

            if (isSelected) ...[
              const SizedBox(height: 8),
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}
