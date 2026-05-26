import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';
import 'package:skillnet/core/router/app_router.dart';
import 'package:skillnet/features/auth/presentation/widgets/auth_widgets.dart';

class MessagesScreen extends ConsumerStatefulWidget {
  const MessagesScreen({super.key});

  @override
  ConsumerState<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends ConsumerState<MessagesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  static final _chats = [
    _ChatItem(
      id: 'c1',
      name: 'Arjun Patel',
      role: 'Flutter Developer',
      preview: 'Yes, I can start Monday. Let me know if you need the NDA signed first.',
      time: DateTime.now().subtract(const Duration(minutes: 5)),
      unread: 2,
      isOnline: true,
      isVerified: true,
    ),
    _ChatItem(
      id: 'c2',
      name: 'Priya Mehta',
      role: 'UI/UX Designer',
      preview: 'I\'ve shared the Figma link. Please review the latest mockups.',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      unread: 0,
      isOnline: false,
      isVerified: true,
    ),
    _ChatItem(
      id: 'c3',
      name: 'Ravi Kumar',
      role: 'Electrician',
      preview: 'Will be there at 10 AM tomorrow. Charges confirmed ₹800.',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      unread: 1,
      isOnline: true,
      isVerified: false,
    ),
    _ChatItem(
      id: 'c4',
      name: 'Sneha Rao',
      role: 'Photographer',
      preview: 'The edited photos are ready! Uploading to Drive now.',
      time: DateTime.now().subtract(const Duration(hours: 8)),
      unread: 0,
      isOnline: false,
      isVerified: true,
    ),
    _ChatItem(
      id: 'c5',
      name: 'Rahul Gupta',
      role: 'Plumber',
      preview: 'Thanks for the rating! Happy to help anytime 🙏',
      time: DateTime.now().subtract(const Duration(days: 1)),
      unread: 0,
      isOnline: false,
      isVerified: true,
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _chats.where((c) =>
        _query.isEmpty ||
        c.name.toLowerCase().contains(_query.toLowerCase()) ||
        c.preview.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding, AppSpacing.base,
                  AppSpacing.pagePadding, 0),
              child: Row(
                children: [
                  Text('Messages',
                      style: AppTypography.headlineSmall
                          .copyWith(fontWeight: FontWeight.w700)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: AppColors.primary, size: 22),
                    onPressed: () {},
                  ),
                ],
              ).animate().fadeIn(duration: 300.ms),
            ),

            // ── Search bar ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding, AppSpacing.md,
                  AppSpacing.pagePadding, 0),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                style: AppTypography.bodyMedium
                    .copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Search conversations…',
                  hintStyle: AppTypography.bodyMedium
                      .copyWith(color: AppColors.textDisabled),
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textTertiary, size: 20),
                  filled: true,
                  fillColor: AppColors.bgSurface,
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base, vertical: 10),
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
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 1.5),
                  ),
                ),
              ).animate(delay: 100.ms).fadeIn(),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Chat list ─────────────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.chat_bubble_outline_rounded,
                              size: 64, color: AppColors.textDisabled),
                          const SizedBox(height: 16),
                          Text('No conversations yet',
                              style: AppTypography.bodyMedium
                                  .copyWith(color: AppColors.textTertiary)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm),
                      separatorBuilder: (_, __) => Divider(
                        color: AppColors.borderSubtle,
                        height: 1,
                        indent: AppSpacing.pagePadding + 64,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final chat = filtered[i];
                        return _ChatTile(chat: chat)
                            .animate(
                                delay: Duration(milliseconds: i * 50))
                            .fadeIn()
                            .slideX(begin: 0.05, end: 0);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final _ChatItem chat;
  const _ChatTile({required this.chat});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(
          AppRoutes.chatDetail.replaceAll(':chatId', chat.id)),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding, vertical: AppSpacing.md),
        color: Colors.transparent,
        child: Row(
          children: [
            // Avatar with online indicator
            SrnAvatar(
              initials: chat.name[0],
              size: 52,
              showOnline: chat.isOnline,
            ),
            const SizedBox(width: AppSpacing.md),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(chat.name, style: AppTypography.titleSmall),
                      if (chat.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded,
                            color: AppColors.primary, size: 14),
                      ],
                      const Spacer(),
                      Text(
                        timeago.format(chat.time, locale: 'en_short'),
                        style: AppTypography.labelSmall.copyWith(
                          color: chat.unread > 0
                              ? AppColors.primary
                              : AppColors.textDisabled,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.preview,
                          style: AppTypography.bodySmall.copyWith(
                            color: chat.unread > 0
                                ? AppColors.textSecondary
                                : AppColors.textTertiary,
                            fontWeight: chat.unread > 0
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (chat.unread > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusFull),
                          ),
                          child: Text(
                            '${chat.unread}',
                            style: AppTypography.badge
                                .copyWith(color: AppColors.textInverse),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatItem {
  final String id;
  final String name;
  final String role;
  final String preview;
  final DateTime time;
  final int unread;
  final bool isOnline;
  final bool isVerified;

  const _ChatItem({
    required this.id,
    required this.name,
    required this.role,
    required this.preview,
    required this.time,
    required this.unread,
    required this.isOnline,
    required this.isVerified,
  });
}
