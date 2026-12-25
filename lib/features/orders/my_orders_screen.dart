import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/order_item.dart';
import '../../data/state/app_providers.dart';

/// Screen 23: My Orders screen with Purchase Requests, Sales, and Completed tabs.
class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final purchaseReqs = orders
        .where((o) => !o.isSale && o.status != OrderStatus.completed)
        .toList();
    final sales = orders
        .where((o) => o.isSale && o.status != OrderStatus.completed)
        .toList();
    final completed =
        orders.where((o) => o.status == OrderStatus.completed).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Requests (${purchaseReqs.length})'),
              Tab(text: 'Sales (${sales.length})'),
              Tab(text: 'Completed (${completed.length})'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
          children: [
            _OrderList(items: purchaseReqs),
            _OrderList(items: sales),
            _OrderList(items: completed),
          ],
          ),
        ),
      ),
    );
  }
}

class _OrderList extends ConsumerWidget {
  final List<OrderItem> items;
  const _OrderList({required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return EmptyState.orders(
        onBrowse: () {
          ref.read(bottomNavIndexProvider.notifier).setIndex(0);
          Navigator.of(context).popUntil((r) => r.isFirst);
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final o = items[index];
        return InkWell(
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.orderDetails,
            arguments: o.id,
          ),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Row(
              children: [
                AppImage(
                  imageUrl: o.productImage,
                  width: 72,
                  height: 72,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        o.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.price(o.price),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${o.isSale ? 'Buyer: ${o.buyerName}' : 'Seller: ${o.sellerName}'} · ${Formatters.dayMonth(o.requestDate)}',
                        style: Theme.of(context).textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OrderStatusBadge(status: o.status),
              ],
            ),
          ),
        );
      },
    );
  }
}
