import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import 'package:skillnet/features/auth/presentation/widgets/auth_widgets.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';

  static const _categories = [
    'All', 'Development', 'Design', 'Marketing',
    'Home Services', 'Photography', 'Writing', 'Video',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            // ── Search Bar ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding, AppSpacing.base,
                  AppSpacing.pagePadding, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Explore', style: AppTypography.headlineSmall
                      .copyWith(fontWeight: FontWeight.w700))
                      .animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: AppSpacing.md),
                  _SearchBar(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                  ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.1, end: 0),
                ],
              ),
            ),

            // ── Tab bar ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Requirements'),
                  Tab(text: 'Providers'),
                ],
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textTertiary,
                labelStyle: AppTypography.labelLarge,
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.label,
                dividerColor: AppColors.borderDefault,
              ).animate(delay: 150.ms).fadeIn(),
            ),

            // ── Category chips ─────────────────────────────────────────
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pagePadding, vertical: 6),
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemCount: _categories.length,
                itemBuilder: (ctx, i) {
                  final cat = _categories[i];
                  final selected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: 4),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                        border: Border.all(
                          color: selected ? AppColors.primary : AppColors.borderDefault,
                        ),
                      ),
                      child: Text(
                        cat,
                        style: AppTypography.labelMedium.copyWith(
                          color: selected ? AppColors.textInverse : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ).animate(delay: 200.ms).fadeIn(),

            // ── Results ────────────────────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _RequirementsTab(
                      query: _query, category: _selectedCategory),
                  _ProvidersTab(
                      query: _query, category: _selectedCategory),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Search bar widget ─────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchBar({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search requirements, providers…',
        hintStyle: AppTypography.bodyMedium.copyWith(color: AppColors.textDisabled),
        prefixIcon: const Icon(Icons.search_rounded,
            color: AppColors.textTertiary, size: 22),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear_rounded,
                    color: AppColors.textTertiary, size: 18),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              )
            : const Icon(Icons.tune_rounded,
                color: AppColors.textTertiary, size: 20),
        filled: true,
        fillColor: AppColors.bgSurface,
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.base, vertical: AppSpacing.md),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

// ── Requirements tab ──────────────────────────────────────────────────────────
class _RequirementsTab extends StatelessWidget {
  final String query;
  final String category;

  static const _items = [
    {'title': 'Need Flutter developer for e-commerce app', 'budget': '₹60K–1.2L', 'category': 'Development', 'location': 'Remote', 'urgency': 'Urgent', 'time': '1h ago', 'bids': '4'},
    {'title': 'Logo + brand identity design for startup', 'budget': '₹8K–20K', 'category': 'Design', 'location': 'Remote', 'urgency': 'Flexible', 'time': '3h ago', 'bids': '11'},
    {'title': 'Home electrician needed in Bangalore', 'budget': '₹1K–3K', 'category': 'Home Services', 'location': 'Bangalore', 'urgency': 'Within 3 days', 'time': '5h ago', 'bids': '6'},
    {'title': 'Wedding photographer for Nov 15th', 'budget': '₹20K–50K', 'category': 'Photography', 'location': 'Mumbai', 'urgency': 'Within a week', 'time': '7h ago', 'bids': '8'},
    {'title': 'Content writer for SaaS blog (ongoing)', 'budget': '₹5K–12K/mo', 'category': 'Writing', 'location': 'Remote', 'urgency': 'Flexible', 'time': '10h ago', 'bids': '15'},
    {'title': 'React.js developer for 3-month project', 'budget': '₹80K–1.5L', 'category': 'Development', 'location': 'Remote', 'urgency': 'Urgent', 'time': '12h ago', 'bids': '3'},
  ];

  const _RequirementsTab({required this.query, required this.category});

  @override
  Widget build(BuildContext context) {
    final filtered = _items.where((item) {
      final matchQuery = query.isEmpty ||
          item['title']!.toLowerCase().contains(query.toLowerCase());
      final matchCat = category == 'All' || item['category'] == category;
      return matchQuery && matchCat;
    }).toList();

    if (filtered.isEmpty) {
      return const _EmptyState(
          icon: Icons.search_off_rounded, message: 'No requirements found');
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.md, AppSpacing.pagePadding, 80),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: filtered.length,
      itemBuilder: (ctx, i) {
        final item = filtered[i];
        final isUrgent = item['urgency'] == 'Urgent';
        return GestureDetector(
          onTap: () => context.push(
              AppRoutes.requirementDetail.replaceAll(':id', 'req-$i')),
          child: Container(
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
                    SrnBadge(label: item['category']!),
                    if (isUrgent) ...[
                      const SizedBox(width: 6),
                      SrnBadge(label: '🔥 Urgent', color: AppColors.error),
                    ],
                    const Spacer(),
                    Text(item['time']!,
                        style: AppTypography.labelSmall
                            .copyWith(color: AppColors.textDisabled)),
                  ],
                ),
                const SizedBox(height: 8),
                Text(item['title']!,
                    style: AppTypography.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined,
                        size: 13, color: AppColors.textTertiary),
                    const SizedBox(width: 3),
                    Text(item['location']!,
                        style: AppTypography.labelSmall),
                    const SizedBox(width: 12),
                    const Icon(Icons.currency_rupee_rounded,
                        size: 13, color: AppColors.primary),
                    const SizedBox(width: 2),
                    Text(item['budget']!,
                        style: AppTypography.labelMedium
                            .copyWith(color: AppColors.primary)),
                    const Spacer(),
                    const Icon(Icons.people_outline_rounded,
                        size: 13, color: AppColors.textTertiary),
                    const SizedBox(width: 3),
                    Text('${item['bids']} bids',
                        style: AppTypography.labelSmall),
                  ],
                ),
              ],
            ),
          ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideY(begin: 0.1, end: 0),
        );
      },
    );
  }
}

// ── Providers tab ─────────────────────────────────────────────────────────────
class _ProvidersTab extends StatelessWidget {
  final String query;
  final String category;

  static const _providers = [
    {'name': 'Arjun Patel', 'role': 'Flutter Developer', 'rating': '4.9', 'jobs': '87', 'location': 'Bangalore', 'verified': 'true', 'category': 'Development'},
    {'name': 'Priya Mehta', 'role': 'UI/UX Designer', 'rating': '4.8', 'jobs': '62', 'location': 'Mumbai', 'verified': 'true', 'category': 'Design'},
    {'name': 'Ravi Kumar', 'role': 'Electrician', 'rating': '4.7', 'jobs': '134', 'location': 'Delhi', 'verified': 'true', 'category': 'Home Services'},
    {'name': 'Sneha Rao', 'role': 'Photographer', 'rating': '5.0', 'jobs': '45', 'location': 'Chennai', 'verified': 'false', 'category': 'Photography'},
    {'name': 'Rahul Gupta', 'role': 'Plumber', 'rating': '4.6', 'jobs': '98', 'location': 'Hyderabad', 'verified': 'true', 'category': 'Home Services'},
    {'name': 'Meera Sharma', 'role': 'Content Writer', 'rating': '4.9', 'jobs': '156', 'location': 'Remote', 'verified': 'true', 'category': 'Writing'},
  ];

  const _ProvidersTab({required this.query, required this.category});

  @override
  Widget build(BuildContext context) {
    final filtered = _providers.where((p) {
      final matchQuery = query.isEmpty ||
          p['name']!.toLowerCase().contains(query.toLowerCase()) ||
          p['role']!.toLowerCase().contains(query.toLowerCase());
      final matchCat = category == 'All' || p['category'] == category;
      return matchQuery && matchCat;
    }).toList();

    if (filtered.isEmpty) {
      return const _EmptyState(
          icon: Icons.person_off_outlined, message: 'No providers found');
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding, AppSpacing.md, AppSpacing.pagePadding, 80),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: filtered.length,
      itemBuilder: (ctx, i) {
        final p = filtered[i];
        return GestureDetector(
          onTap: () => context.push(
              AppRoutes.profileDetail.replaceAll(':userId', 'user-$i')),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.base),
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.borderDefault),
            ),
            child: Row(
              children: [
                SrnAvatar(
                  initials: p['name']![0],
                  size: 52,
                  showOnline: i % 2 == 0,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(p['name']!, style: AppTypography.titleSmall),
                          if (p['verified'] == 'true') ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified_rounded,
                                color: AppColors.primary, size: 15),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(p['role']!,
                          style: AppTypography.bodySmall
                              .copyWith(color: AppColors.textTertiary)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: AppColors.starFilled, size: 13),
                          const SizedBox(width: 2),
                          Text(p['rating']!,
                              style: AppTypography.labelSmall
                                  .copyWith(color: AppColors.textPrimary)),
                          const SizedBox(width: 10),
                          const Icon(Icons.check_circle_outline_rounded,
                              size: 13, color: AppColors.textTertiary),
                          const SizedBox(width: 3),
                          Text('${p['jobs']} jobs',
                              style: AppTypography.labelSmall),
                          const SizedBox(width: 10),
                          const Icon(Icons.location_on_outlined,
                              size: 13, color: AppColors.textTertiary),
                          const SizedBox(width: 2),
                          Text(p['location']!,
                              style: AppTypography.labelSmall),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textTertiary),
              ],
            ),
          ).animate(delay: Duration(milliseconds: i * 50)).fadeIn().slideX(begin: 0.1, end: 0),
        );
      },
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: AppColors.textDisabled),
          const SizedBox(height: 16),
          Text(message,
              style: AppTypography.bodyMedium
                  .copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}
