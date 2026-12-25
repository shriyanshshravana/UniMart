import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/notification_item.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 27: Notifications screen with read/unread dots and Mark All as Read.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  (IconData, Color) _meta(NotificationType type) {
    return switch (type) {
      NotificationType.message => (
          Icons.chat_bubble_outline_rounded,
          AppColors.primary,
        ),
      NotificationType.purchaseRequest => (
          Icons.shopping_bag_outlined,
          AppColors.warning,
        ),
      NotificationType.requestAccepted => (
          Icons.check_circle_outline_rounded,
          AppColors.success,
        ),
      NotificationType.requestRejected => (
          Icons.cancel_outlined,
          AppColors.error,
        ),
      NotificationType.priceDrop => (
          Icons.trending_down_rounded,
          AppColors.success,
        ),
      NotificationType.newListing => (
          Icons.new_releases_outlined,
          AppColors.info,
        ),
      NotificationType.exchangeRequest => (
          Icons.swap_horiz_rounded,
          const Color(0xFF7C3AED),
        ),
      NotificationType.rentalRequest => (
          Icons.schedule_rounded,
          const Color(0xFF0EA5E9),
        ),
    };
  }

  String _senderInitialName(NotificationItem n) {
    final fromIdx = n.title.indexOf('from ');
    if (fromIdx != -1) {
      return n.title.substring(fromIdx + 5).trim();
    }
    return n.body.trim();
  }

  void _handleTap(
    BuildContext context,
    WidgetRef ref,
    NotificationItem n,
  ) {
    ref.read(notificationsProvider.notifier).markRead(n.id);
    if (n.relatedId == null) return;
    switch (n.type) {
      case NotificationType.message:
        Navigator.of(context)
            .pushNamed(AppRoutes.chatDetail, arguments: n.relatedId);
      case NotificationType.purchaseRequest:
      case NotificationType.requestAccepted:
        Navigator.of(context)
            .pushNamed(AppRoutes.orderDetails, arguments: n.relatedId);
      case NotificationType.priceDrop:
      case NotificationType.newListing:
        Navigator.of(context)
            .pushNamed(AppRoutes.productDetails, arguments: n.relatedId);
      case NotificationType.exchangeRequest:
        Navigator.of(context)
            .pushNamed(AppRoutes.exchangeRequest, arguments: n.relatedId);
      case NotificationType.rentalRequest:
        Navigator.of(context)
            .pushNamed(AppRoutes.rentalDetails, arguments: n.relatedId);
      case NotificationType.requestRejected:
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final unread = items.where((n) => !n.isRead).length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificationsProvider.notifier).markAllRead(),
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: items.isEmpty
          ? EmptyState.notifications()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final n = items[index];
                final (icon, color) = _meta(n.type);
                return InkWell(
                  onTap: () => _handleTap(context, ref, n),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.isRead
                          ? AppColors.surface(context)
                          : AppColors.accentSoft(context)
                              .withValues(alpha: AppColors.isDark(context) ? 0.5 : 0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: n.isRead
                            ? AppColors.border(context)
                            : AppColors.accent(context).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (n.type == NotificationType.message ||
                            n.type == NotificationType.purchaseRequest ||
                            n.type == NotificationType.exchangeRequest ||
                            n.type == NotificationType.rentalRequest)
                          UserAvatar(
                            name: _senderInitialName(n),
                            radius: 19,
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, size: 20, color: color),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      n.title,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: n.isRead
                                            ? FontWeight.w600
                                            : FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  if (!n.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppColors.accent(context),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(n.body, style: textTheme.bodySmall),
                              const SizedBox(height: 6),
                              Text(
                                Formatters.timeAgo(n.createdAt),
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}
