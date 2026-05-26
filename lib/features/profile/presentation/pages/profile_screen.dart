import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import 'package:skillnet/features/auth/domain/entities/user_entity.dart';
import 'package:skillnet/features/auth/presentation/providers/auth_provider.dart';
import 'package:skillnet/features/auth/presentation/widgets/auth_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: userAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
            child: Text('Error: $e',
                style: AppTypography.bodyMedium)),
        data: (user) => user == null
            ? const _SignedOutPlaceholder()
            : _ProfileBody(user: user),
      ),
    );
  }
}

// ── Signed-out state ──────────────────────────────────────────────────────────
class _SignedOutPlaceholder extends StatelessWidget {
  const _SignedOutPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person_outline_rounded,
              size: 80, color: AppColors.textDisabled),
          const SizedBox(height: 16),
          Text('Not signed in',
              style: AppTypography.titleMedium
                  .copyWith(color: AppColors.textTertiary)),
          const SizedBox(height: 24),
          SizedBox(
            width: 200,
            child: SrnPrimaryButton(
              label: 'Sign In',
              onPressed: () => context.go(AppRoutes.welcome),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Profile body ──────────────────────────────────────────────────────────────
class _ProfileBody extends ConsumerWidget {
  final UserEntity user;
  const _ProfileBody({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── Hero header ───────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _ProfileHeader(user: user),
        ),

        // ── Stats row ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: _StatsRow(user: user)
              .animate(delay: 200.ms).fadeIn().slideY(begin: 0.1, end: 0),
        ),

        // ── Verification badge ────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding, AppSpacing.base,
                AppSpacing.pagePadding, 0),
            child: _VerificationBanner(level: user.verificationLevel),
          ).animate(delay: 300.ms).fadeIn(),
        ),

        // ── Account types ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding, AppSpacing.xl,
                AppSpacing.pagePadding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Account Types', style: AppTypography.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: user.accountTypes
                      .map((t) => SrnBadge(label: t.label))
                      .toList(),
                ),
              ],
            ),
          ).animate(delay: 350.ms).fadeIn(),
        ),

        // ── Menu items ────────────────────────────────────────────────
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding, AppSpacing.xl,
              AppSpacing.pagePadding, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _MenuSection(title: 'Account', items: [
                _MenuItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Edit Profile',
                  onTap: () => context.push(AppRoutes.editProfile),
                ),
                _MenuItem(
                  icon: Icons.verified_user_outlined,
                  label: 'Get Verified',
                  badge: user.verificationLevel == VerificationLevel.none
                      ? 'New'
                      : null,
                  onTap: () => context.push(AppRoutes.verification),
                ),
                _MenuItem(
                  icon: Icons.assignment_outlined,
                  label: 'My Requirements',
                  onTap: () => context.push(AppRoutes.myRequirements),
                ),
                _MenuItem(
                  icon: Icons.gavel_outlined,
                  label: 'My Bids',
                  onTap: () => context.push(AppRoutes.myBids),
                ),
              ]),
              const SizedBox(height: AppSpacing.base),
              _MenuSection(title: 'Preferences', items: [
                _MenuItem(
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () => context.push(AppRoutes.notifications),
                ),
                _MenuItem(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () => context.push(AppRoutes.settings),
                ),
                _MenuItem(
                  icon: Icons.help_outline_rounded,
                  label: 'Help & Support',
                  onTap: () {},
                ),
              ]),
              const SizedBox(height: AppSpacing.base),
              _MenuSection(title: 'Session', items: [
                _MenuItem(
                  icon: Icons.logout_rounded,
                  label: 'Sign Out',
                  color: AppColors.error,
                  onTap: () async {
                    final confirmed = await _confirmSignOut(context);
                    if (confirmed && context.mounted) {
                      await ref
                          .read(authNotifierProvider.notifier)
                          .signOut();
                      if (context.mounted) context.go(AppRoutes.welcome);
                    }
                  },
                ),
              ]),
            ]),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 80)),
      ],
    );
  }

  Future<bool> _confirmSignOut(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.bgElevated,
            title: Text('Sign Out', style: AppTypography.titleLarge),
            content: Text(
              'Are you sure you want to sign out?',
              style: AppTypography.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text('Cancel',
                    style: AppTypography.labelLarge
                        .copyWith(color: AppColors.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Sign Out',
                    style: AppTypography.labelLarge
                        .copyWith(color: AppColors.error)),
              ),
            ],
          ),
        ) ??
        false;
  }
}

// ── Profile header ────────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final UserEntity user;
  const _ProfileHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.xl,
          AppSpacing.pagePadding, AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.bgBase,
            AppColors.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          // Avatar
          Stack(
            children: [
              SrnAvatar(
                imageUrl: user.avatarUrl,
                initials: user.initials,
                size: 88,
                showOnline: true,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: () => context.push(AppRoutes.editProfile),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.bgBase, width: 2),
                    ),
                    child: const Icon(Icons.edit_rounded,
                        color: AppColors.textInverse, size: 14),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Name + verified
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(user.fullName,
                  style: AppTypography.headlineSmall
                      .copyWith(fontWeight: FontWeight.w700)),
              if (user.isVerified) ...[
                const SizedBox(width: 6),
                const Icon(Icons.verified_rounded,
                    color: AppColors.primary, size: 20),
              ],
            ],
          ),

          const SizedBox(height: 4),

          // Role
          Text(
            user.primaryAccountType.label,
            style: AppTypography.bodyMedium
                .copyWith(color: AppColors.textTertiary),
          ),

          if (user.phone != null || user.email != null) ...[
            const SizedBox(height: 4),
            Text(
              user.phone ?? user.email ?? '',
              style: AppTypography.labelSmall
                  .copyWith(color: AppColors.textDisabled),
            ),
          ],
        ],
      ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1),
    );
  }
}

// ── Stats row ─────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final UserEntity user;
  const _StatsRow({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.md, horizontal: AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCell(label: 'Jobs Done', value: '0'),
          _VDivider(),
          _StatCell(label: 'Rating', value: '—'),
          _VDivider(),
          _StatCell(label: 'Reviews', value: '0'),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  const _StatCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTypography.titleLarge
                .copyWith(color: AppColors.primary, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 36, color: AppColors.borderDefault);
}

// ── Verification banner ───────────────────────────────────────────────────────
class _VerificationBanner extends StatelessWidget {
  final VerificationLevel level;
  const _VerificationBanner({required this.level});

  @override
  Widget build(BuildContext context) {
    if (level != VerificationLevel.none) {
      return Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.successSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_user_rounded,
                color: AppColors.success, size: 20),
            const SizedBox(width: 10),
            Text(level.label,
                style: AppTypography.labelMedium
                    .copyWith(color: AppColors.success)),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () => context.push(AppRoutes.verification),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.warningSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined,
                color: AppColors.warning, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text('Verify your identity to get more leads',
                  style: AppTypography.labelMedium
                      .copyWith(color: AppColors.warning)),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.warning, size: 18),
          ],
        ),
      ),
    );
  }
}

// ── Menu section ──────────────────────────────────────────────────────────────
class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(title,
              style: AppTypography.labelMedium
                  .copyWith(color: AppColors.textTertiary,
                      letterSpacing: 0.8)),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgSurface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.borderDefault),
          ),
          child: Column(
            children: items
                .map((item) => _MenuItemTile(item: item,
                    isLast: items.last == item))
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  final _MenuItem item;
  final bool isLast;
  const _MenuItemTile({required this.item, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.base, vertical: AppSpacing.md),
            child: Row(
              children: [
                Icon(item.icon,
                    color: item.color ?? AppColors.textSecondary, size: 22),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(item.label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: item.color ?? AppColors.textPrimary,
                      )),
                ),
                if (item.badge != null) ...[
                  SrnBadge(label: item.badge!, color: AppColors.primary),
                  const SizedBox(width: 8),
                ],
                Icon(Icons.chevron_right_rounded,
                    color: item.color?.withValues(alpha: 0.6) ??
                        AppColors.textTertiary,
                    size: 18),
              ],
            ),
          ),
        ),
        if (!isLast)
          Divider(
              height: 1,
              color: AppColors.borderSubtle,
              indent: AppSpacing.base + 22 + AppSpacing.md),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final String? badge;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.badge,
  });
}
