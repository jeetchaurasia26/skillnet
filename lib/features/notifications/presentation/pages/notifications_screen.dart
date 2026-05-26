import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:skillnet/core/constants/app_colors.dart';
import 'package:skillnet/core/constants/app_spacing.dart';
import 'package:skillnet/core/constants/app_typography.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final _items = [
    _NotifItem(
      id: '1',
      type: _NotifType.newBid,
      title: 'New Bid Received',
      body: 'Arjun Patel placed a bid of ₹65,000 on your Flutter project requirement.',
      time: DateTime.now().subtract(const Duration(minutes: 10)),
      isRead: false,
    ),
    _NotifItem(
      id: '2',
      type: _NotifType.newMessage,
      title: 'New Message',
      body: 'Priya Mehta: "I\'ve shared the Figma link. Please review the latest mockups."',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: false,
    ),
    _NotifItem(
      id: '3',
      type: _NotifType.bidAccepted,
      title: 'Bid Accepted! 🎉',
      body: 'Your bid on "Logo & brand identity design for startup" has been accepted.',
      time: DateTime.now().subtract(const Duration(hours: 3)),
      isRead: true,
    ),
    _NotifItem(
      id: '4',
      type: _NotifType.nearbyOpportunity,
      title: 'Nearby Opportunity',
      body: 'New requirement posted 2.3 km from you: AC repair and servicing needed.',
      time: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: true,
    ),
    _NotifItem(
      id: '5',
      type: _NotifType.reviewReceived,
      title: 'New Review ⭐',
      body: 'Rahul Gupta gave you a 5-star review: "Excellent work, very professional!"',
      time: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
    ),
    _NotifItem(
      id: '6',
      type: _NotifType.verificationUpdate,
      title: 'Verification Update',
      body: 'Your identity verification is under review. Usually takes 24 hours.',
      time: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
    ),
  ];

  void _markAllRead() {
    setState(() {
      for (final item in _items) {
        item.isRead = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _items.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.bgBase,
      appBar: AppBar(
        backgroundColor: AppColors.bgBase,
        title: Row(
          children: [
            Text('Notifications', style: AppTypography.titleLarge),
            if (unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('$unreadCount',
                    style: AppTypography.badge
                        .copyWith(color: AppColors.textInverse)),
              ),
            ],
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text('Mark all read',
                  style: AppTypography.labelSmall
                      .copyWith(color: AppColors.primary)),
            ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.notifications_none_rounded,
                      size: 72, color: AppColors.textDisabled),
                  const SizedBox(height: 16),
                  Text('No notifications yet',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.textTertiary)),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              separatorBuilder: (_, __) => Divider(
                height: 1,
                color: AppColors.borderSubtle,
                indent: AppSpacing.pagePadding,
              ),
              itemCount: _items.length,
              itemBuilder: (ctx, i) => _NotificationTile(
                item: _items[i],
                onTap: () => setState(() => _items[i].isRead = true),
              ).animate(delay: Duration(milliseconds: i * 50))
                  .fadeIn()
                  .slideX(begin: 0.05, end: 0),
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final _NotifItem item;
  final VoidCallback onTap;
  const _NotificationTile({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        color: item.isRead
            ? Colors.transparent
            : AppColors.primarySurface.withValues(alpha: 0.3),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding, vertical: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.type.bgColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(item.type.icon, color: item.type.bgColor, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.title,
                            style: AppTypography.labelLarge.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            )),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(item.body,
                      style: AppTypography.bodySmall.copyWith(
                        color: item.isRead
                            ? AppColors.textTertiary
                            : AppColors.textSecondary,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    timeago.format(item.time),
                    style: AppTypography.labelSmall
                        .copyWith(color: AppColors.textDisabled),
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

enum _NotifType {
  newLead,
  newBid,
  bidAccepted,
  bidRejected,
  newMessage,
  nearbyOpportunity,
  verificationUpdate,
  reviewReceived,
  system;

  IconData get icon {
    switch (this) {
      case _NotifType.newLead: return Icons.campaign_rounded;
      case _NotifType.newBid: return Icons.gavel_rounded;
      case _NotifType.bidAccepted: return Icons.check_circle_rounded;
      case _NotifType.bidRejected: return Icons.cancel_rounded;
      case _NotifType.newMessage: return Icons.chat_bubble_rounded;
      case _NotifType.nearbyOpportunity: return Icons.location_on_rounded;
      case _NotifType.verificationUpdate: return Icons.verified_user_rounded;
      case _NotifType.reviewReceived: return Icons.star_rounded;
      case _NotifType.system: return Icons.info_rounded;
    }
  }

  Color get bgColor {
    switch (this) {
      case _NotifType.newLead: return AppColors.primary;
      case _NotifType.newBid: return AppColors.info;
      case _NotifType.bidAccepted: return AppColors.success;
      case _NotifType.bidRejected: return AppColors.error;
      case _NotifType.newMessage: return AppColors.roleBusiness;
      case _NotifType.nearbyOpportunity: return AppColors.roleCustomer;
      case _NotifType.verificationUpdate: return AppColors.warning;
      case _NotifType.reviewReceived: return AppColors.starFilled;
      case _NotifType.system: return AppColors.charcoal30;
    }
  }
}

class _NotifItem {
  final String id;
  final _NotifType type;
  final String title;
  final String body;
  final DateTime time;
  bool isRead;

  _NotifItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    required this.isRead,
  });
}
