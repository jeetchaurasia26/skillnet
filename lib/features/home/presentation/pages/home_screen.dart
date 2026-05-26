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

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // ── App Bar ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _HomeHeader(userAsync: userAsync),
            ),

            // ── Quick actions ─────────────────────────────────────────
            SliverToBoxAdapter(
              child: _QuickActions().animate(delay: 200.ms).fadeIn().slideY(begin: 0.2, end: 0),
            ),

            // ── Stats strip ───────────────────────────────────────────
            SliverToBoxAdapter(
              child: _StatsStrip().animate(delay: 300.ms).fadeIn(),
            ),

            // ── Section: Recent requirements ─────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding, AppSpacing.xl, AppSpacing.pagePadding, 12),
                child: SrnSectionHeader(
                  title: 'Recent Requirements',
                  action: 'See all',
                  onAction: () => context.go(AppRoutes.search),
                ),
              ).animate(delay: 350.ms).fadeIn(),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pagePadding),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => _RequirementCard(index: i)
                      .animate(delay: Duration(milliseconds: 400 + i * 60))
                      .fadeIn()
                      .slideY(begin: 0.2, end: 0),
                  childCount: 5,
                ),
              ),
            ),

            // ── Section: Featured providers ───────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding, AppSpacing.xl, AppSpacing.pagePadding, 12),
                child: SrnSectionHeader(
                  title: 'Top Verified Providers',
                  action: 'Explore',
                  onAction: () => context.go(AppRoutes.search),
                ),
              ).animate(delay: 600.ms).fadeIn(),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                height: 160,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pagePadding),
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemCount: 6,
                  itemBuilder: (ctx, i) => _ProviderChip(index: i)
                      .animate(delay: Duration(milliseconds: 650 + i * 50))
                      .fadeIn()
                      .slideX(begin: 0.2, end: 0),
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl2)),
          ],
        ),
      ),

      // ── FAB — Post requirement ─────────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.postRequirement),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textInverse,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('Post Requirement',
            style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w700)),
        elevation: 0,
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _HomeHeader extends ConsumerWidget {
  final AsyncValue<UserEntity?> userAsync;
  const _HomeHeader({required this.userAsync});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = userAsync.valueOrNull;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.base, AppSpacing.pagePadding, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting 👋',
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.textTertiary),
                ),
                const SizedBox(height: 2),
                Text(
                  user?.fullName.split(' ').first ?? 'Skillnetter',
                  style: AppTypography.headlineSmall
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),

          // Notification bell
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined,
                    color: AppColors.textPrimary, size: 26),
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            onPressed: () => context.push(AppRoutes.notifications),
          ),

          // Avatar
          GestureDetector(
            onTap: () => context.push(AppRoutes.profile),
            child: SrnAvatar(
              imageUrl: user?.avatarUrl,
              initials: user?.initials ?? '?',
              size: 40,
              showOnline: true,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.1);
  }
}

// ── Quick Actions ─────────────────────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      _Action(Icons.search_rounded, 'Find\nProviders', AppColors.primary, AppRoutes.search),
      _Action(Icons.post_add_rounded, 'Post\nRequirement', const Color(0xFF29B6F6),
          AppRoutes.postRequirement),
      _Action(Icons.chat_bubble_outline_rounded, 'My\nChats', const Color(0xFFAB47BC),
          AppRoutes.messages),
      _Action(Icons.assignment_outlined, 'My\nProjects', const Color(0xFFFFB300),
          AppRoutes.myRequirements),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.xl, AppSpacing.pagePadding, 0),
      child: Row(
        children: actions
            .map((a) => Expanded(
                  child: GestureDetector(
                    onTap: () => context.push(a.route),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.borderDefault),
                      ),
                      child: Column(
                        children: [
                          Icon(a.icon, color: a.color, size: 24),
                          const SizedBox(height: 6),
                          Text(
                            a.label,
                            textAlign: TextAlign.center,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

class _Action {
  final IconData icon;
  final String label;
  final Color color;
  final String route;
  const _Action(this.icon, this.label, this.color, this.route);
}

// ── Stats Strip ───────────────────────────────────────────────────────────────
class _StatsStrip extends StatelessWidget {
  const _StatsStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.xl, AppSpacing.pagePadding, 0),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F2E1A), Color(0xFF081A10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _StatItem(label: 'Active Jobs', value: '2,430+'),
          _Divider(),
          _StatItem(label: 'Verified Pros', value: '18K+'),
          _Divider(),
          _StatItem(label: 'Cities', value: '120+'),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: AppTypography.titleMedium
                .copyWith(color: AppColors.primary, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: AppTypography.labelSmall),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: AppColors.borderDefault);
  }
}

// ── Requirement Card ──────────────────────────────────────────────────────────
class _RequirementCard extends StatelessWidget {
  final int index;

  static const _sampleData = [
    {'title': 'React Native Developer needed for fintech app', 'budget': '₹40K–80K', 'category': 'Development', 'urgency': 'Urgent', 'time': '2h ago', 'bids': '7'},
    {'title': 'Interior designer for 3BHK apartment', 'budget': '₹25K–50K', 'category': 'Design', 'urgency': 'Within a week', 'time': '4h ago', 'bids': '3'},
    {'title': 'Social media content creator for fashion brand', 'budget': '₹15K–30K/mo', 'category': 'Marketing', 'urgency': 'Flexible', 'time': '6h ago', 'bids': '12'},
    {'title': 'AC repair and servicing at home', 'budget': '₹800–2000', 'category': 'Home Services', 'urgency': 'Within 3 days', 'time': '8h ago', 'bids': '5'},
    {'title': 'Video editing for YouTube channel (weekly)', 'budget': '₹8K–15K/mo', 'category': 'Video', 'urgency': 'Flexible', 'time': '12h ago', 'bids': '9'},
  ];

  const _RequirementCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final data = _sampleData[index % _sampleData.length];
    final isUrgent = data['urgency'] == 'Urgent';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isUrgent
              ? AppColors.error.withValues(alpha: 0.3)
              : AppColors.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SrnBadge(label: data['category']!),
              const SizedBox(width: 8),
              if (isUrgent)
                SrnBadge(label: '🔥 Urgent', color: AppColors.error),
              const Spacer(),
              Text(data['time']!,
                  style: AppTypography.labelSmall
                      .copyWith(color: AppColors.textDisabled)),
            ],
          ),
          const SizedBox(height: 10),
          Text(data['title']!,
              style: AppTypography.titleSmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.currency_rupee_rounded,
                  size: 14, color: AppColors.primary),
              const SizedBox(width: 2),
              Text(data['budget']!,
                  style: AppTypography.labelMedium
                      .copyWith(color: AppColors.primary)),
              const Spacer(),
              const Icon(Icons.people_outline_rounded,
                  size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 4),
              Text('${data['bids']} bids',
                  style: AppTypography.labelSmall),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Provider Chip (horizontal scroll) ────────────────────────────────────────
class _ProviderChip extends StatelessWidget {
  final int index;

  static const _names = ['Arjun P.', 'Priya M.', 'Ravi K.', 'Sneha R.', 'Rahul G.', 'Meera S.'];
  static const _roles = ['Flutter Dev', 'UI/UX Designer', 'Electrician', 'Photographer', 'Plumber', 'Interior'];
  static const _ratings = ['4.9', '4.8', '4.7', '5.0', '4.6', '4.9'];

  const _ProviderChip({required this.index});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('${AppRoutes.profileDetail.replaceAll(':userId', 'user-$index')}'),
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.borderDefault),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SrnAvatar(
              initials: _names[index % _names.length][0],
              size: 52,
              showOnline: index % 3 == 0,
            ),
            const SizedBox(height: 8),
            Text(
              _names[index % _names.length],
              style: AppTypography.labelMedium
                  .copyWith(color: AppColors.textPrimary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              _roles[index % _roles.length],
              style: AppTypography.labelSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.star_rounded,
                    color: AppColors.starFilled, size: 13),
                const SizedBox(width: 2),
                Text(_ratings[index % _ratings.length],
                    style: AppTypography.labelSmall
                        .copyWith(color: AppColors.textPrimary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
