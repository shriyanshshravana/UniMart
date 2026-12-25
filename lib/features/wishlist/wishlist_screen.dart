import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/product_card.dart';

/// Screen 12: Wishlist screen showing saved products locally.
class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistProvider);
    final products = ref
        .watch(productsProvider)
        .where((p) => wishlist.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Wishlist (${products.length})'),
      ),
      body: SafeArea(
        top: false,
        child: products.isEmpty
          ? EmptyState.wishlist(
              onExplore: () {
                ref.read(bottomNavIndexProvider.notifier).setIndex(1);
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 266,
              ),
              itemBuilder: (context, index) {
                final p = products[index];
                return ProductCard(
                  product: p,
                  isWishlisted: true,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.productDetails,
                    arguments: p.id,
                  ),
                  onWishlistToggle: () {
                    ref.read(wishlistProvider.notifier).remove(p.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Removed from wishlist'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                );
              },
            ),
      ),
    );
  }
}
