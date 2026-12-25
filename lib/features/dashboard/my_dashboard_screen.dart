import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/order_item.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';

/// Screen 28: Personal Dashboard with dynamic local statistics & quick actions.
class MyDashboardScreen extends ConsumerWidget {
  const MyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final products = ref.watch(productsProvider);
    final orders = ref.watch(ordersProvider);
    final wishlist = ref.watch(wishlistProvider);

    final myListings = products.where((p) => p.sellerId == user.id).toList();
    final activeListings = myListings
        .where((p) => p.availability == ProductAvailability.available)
        .length;
    final soldProducts = myListings
        .where((p) => p.availability == ProductAvailability.sold)
        .length;
    final purchaseRequests = orders.where((o) => !o.isSale).toList();
    final mySales = orders.where((o) => o.isSale).toList();
    final completedTx =
        orders.where((o) => o.status == OrderStatus.completed).length;

    final stats = [
      (
        'Total Listings',
        '${myListings.length}',
        Icons.inventory_2_outlined,
        AppColors.primary,
      ),
      (
        'Active Listings',
        '$activeListings',
        Icons.check_circle_outline_rounded,
        AppColors.success,
      ),
      (
        'Sold Products',
        '$soldProducts',
        Icons.sell_outlined,
        const Color(0xFF7C3AED),
      ),
      (
        'Purchase Reqs',
        '${purchaseRequests.length}',
        Icons.shopping_bag_outlined,
        AppColors.warning,
      ),
      (
        'Wishlist Items',
        '${wishlist.length}',
        Icons.favorite_outline_rounded,
        AppColors.error,
      ),
      (
        'Completed Deals',
        '$completedTx',
        Icons.verified_outlined,
        AppColors.info,
      ),
    ];

    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('My Dashboard')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: stats.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 122,
              ),
              itemBuilder: (_, i) {
                final (label, value, icon, color) = stats[i];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, size: 19, color: color),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(value, style: textTheme.headlineSmall),
                          Text(
                            label,
                            style: textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Quick Actions
          const SectionHeader(title: 'Quick Actions'),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ActionChip(
                  icon: Icons.add_circle_outline_rounded,
                  label: 'Post Item',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.sellProduct),
                ),
                _ActionChip(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Create Exchange',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.createExchange),
                ),
                _ActionChip(
                  icon: Icons.auto_awesome_rounded,
                  label: 'AI Price Check',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.aiFeatures),
                ),
                _ActionChip(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Admin Demo',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.adminDashboard),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // My Listings preview
          SectionHeader(
            title: 'My Listings',
            actionLabel: 'Manage All',
            onAction: () =>
                Navigator.of(context).pushNamed(AppRoutes.myListings),
          ),
          const SizedBox(height: 10),
          ...myListings.take(3).map(
            (p) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: InkWell(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.productDetails,
                  arguments: p.id,
                ),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Row(
                    children: [
                      AppImage(
                        imageUrl: p.primaryImage,
                        width: 56,
                        height: 56,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              Formatters.price(p.price),
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      AvailabilityBadge(availability: p.availability),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),
          SectionHeader(
            title: 'Recent Activity',
            actionLabel: 'Orders',
            onAction: () =>
                Navigator.of(context).pushNamed(AppRoutes.myOrders),
          ),
          const SizedBox(height: 10),
          ...orders.take(4).map(
            (o) => ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: AppImage(
                imageUrl: o.productImage,
                width: 46,
                height: 46,
                borderRadius: BorderRadius.circular(10),
              ),
              title: Text(
                o.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall,
              ),
              subtitle: Text(
                '${o.isSale ? 'Sale to ${o.buyerName}' : 'Request to ${o.sellerName}'} · ${Formatters.timeAgo(o.requestDate)}',
                style: textTheme.bodySmall,
              ),
              trailing: OrderStatusBadge(status: o.status),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.orderDetails,
                arguments: o.id,
              ),
            ),
          ),

          const SizedBox(height: 12),
          if (mySales.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: AppColors.accent(context),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You have ${mySales.length} active or completed sale records on campus.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textPrimary(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: AppColors.accent(context)),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
