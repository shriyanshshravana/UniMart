import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';

/// Screen 9: My Listings screen with status tabs & manage actions.
class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final all = ref.watch(productsProvider);
    final mine = all.where((p) => p.sellerId == user.id).toList();
    final active = mine
        .where((p) => p.availability == ProductAvailability.available)
        .toList();
    final reserved = mine
        .where((p) => p.availability == ProductAvailability.reserved)
        .toList();
    final sold =
        mine.where((p) => p.availability == ProductAvailability.sold).toList();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Listings'),
          actions: [
            IconButton(
              tooltip: 'New Listing',
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.sellProduct),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'All (${mine.length})'),
              Tab(text: 'Active (${active.length})'),
              Tab(text: 'Reserved (${reserved.length})'),
              Tab(text: 'Sold (${sold.length})'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
          children: [
            _ListingList(items: mine),
            _ListingList(items: active),
            _ListingList(items: reserved),
            _ListingList(items: sold),
          ],
          ),
        ),
      ),
    );
  }
}

class _ListingList extends ConsumerWidget {
  final List<Product> items;
  const _ListingList({required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (items.isEmpty) {
      return EmptyState.listings(
        onSell: () => Navigator.of(context).pushNamed(AppRoutes.sellProduct),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final p = items[index];
        final cat = CategoriesData.byId(p.categoryId);
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border(context)),
          ),
          child: Column(
            children: [
              InkWell(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.productDetails,
                  arguments: p.id,
                ),
                child: Row(
                  children: [
                    AppImage(
                      imageUrl: p.primaryImage,
                      width: 78,
                      height: 78,
                      borderRadius: BorderRadius.circular(12),
                      fallbackIcon: cat.icon,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.price(p.price),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              AvailabilityBadge(availability: p.availability),
                              const SizedBox(width: 8),
                              Text(
                                '${p.views} views',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Divider(color: AppColors.border(context)),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed(
                      AppRoutes.editProduct,
                      arguments: p,
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (val) async {
                      final notifier = ref.read(productsProvider.notifier);
                      if (val == 'available') {
                        notifier.updateAvailability(
                          p.id,
                          ProductAvailability.available,
                        );
                      } else if (val == 'reserved') {
                        notifier.updateAvailability(
                          p.id,
                          ProductAvailability.reserved,
                        );
                      } else if (val == 'sold') {
                        notifier.updateAvailability(
                          p.id,
                          ProductAvailability.sold,
                        );
                      } else if (val == 'delete') {
                        final ok = await ConfirmationDialog.show(
                          context,
                          title: 'Delete Listing?',
                          message:
                              'Are you sure you want to remove "${p.name}" permanently?',
                          confirmLabel: 'Delete',
                          isDestructive: true,
                          icon: Icons.delete_outline_rounded,
                        );
                        if (ok) {
                          notifier.deleteProduct(p.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Listing deleted')),
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'available',
                        child: Text('Mark as Available'),
                      ),
                      PopupMenuItem(
                        value: 'reserved',
                        child: Text('Mark as Reserved'),
                      ),
                      PopupMenuItem(
                        value: 'sold',
                        child: Text('Mark as Sold'),
                      ),
                      PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(
                          'Delete Listing',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Manage Status',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  color: AppColors.accent(context),
                                ),
                          ),
                          Icon(
                            Icons.arrow_drop_down_rounded,
                            color: AppColors.accent(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
