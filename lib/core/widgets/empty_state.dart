import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import 'app_buttons.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  // Convenient domain presets (Screen 36)
  factory EmptyState.wishlist({VoidCallback? onExplore}) => EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Your wishlist is empty',
        subtitle:
            'Save laptops, books, and hostel finds you like to track price drops easily.',
        actionLabel: onExplore != null ? 'Explore Products' : null,
        onAction: onExplore,
      );

  factory EmptyState.search({VoidCallback? onReset}) => EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No matching products',
        subtitle:
            'Try checking your spelling, clearing filters, or browsing another category.',
        actionLabel: onReset != null ? 'Reset Filters' : null,
        onAction: onReset,
      );

  factory EmptyState.chats() => const EmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: 'No messages yet',
        subtitle:
            'Start a conversation with a seller to ask details, negotiate prices, or arrange pickup.',
      );

  factory EmptyState.orders({VoidCallback? onBrowse}) => EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders here yet',
        subtitle:
            'Your purchase requests, active sales, and completed campus deals will appear here.',
        actionLabel: onBrowse != null ? 'Browse Marketplace' : null,
        onAction: onBrowse,
      );

  factory EmptyState.listings({VoidCallback? onSell}) => EmptyState(
        icon: Icons.storefront_outlined,
        title: 'No listings yet',
        subtitle:
            'Turn unused books, notes, or gadgets into extra pocket money in under a minute.',
        actionLabel: onSell != null ? 'Post Your First Listing' : null,
        onAction: onSell,
      );

  factory EmptyState.notifications() => const EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'All caught up!',
        subtitle:
            'You have no notifications right now. We will alert you when something happens.',
      );

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: AppColors.accentSoft(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 36,
                color: AppColors.accent(context),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 22),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
                height: 44,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
