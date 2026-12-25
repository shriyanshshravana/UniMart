import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/product_card.dart';

/// Screen 13: Campus Deals screen showcasing discounted finds.
class CampusDealsScreen extends ConsumerWidget {
  const CampusDealsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref
        .watch(productsProvider)
        .where((p) => p.availability == ProductAvailability.available)
        .toList();
    final wishlist = ref.watch(wishlistProvider);

    final hotDeals = [...products]
      ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    final bestOffers =
        products.where((p) => p.isFeaturedDeal).toList();
    final budgetFinds =
        products.where((p) => p.price <= 500).toList();
    final limitedTime =
        products.where((p) => p.discountPercent >= 55).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Deals'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Promo banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Semester Saver Sale',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Save up to 70% on verified student books, gadgets & hostel essentials.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),

          const SectionHeader(
            title: 'Hot Deals',
            subtitle: 'Biggest percentage drops right now',
          ),
          const SizedBox(height: 10),
          _DealRow(
            items: hotDeals.take(6).toList(),
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Limited-Time Deals',
            subtitle: '55% off or more — grab before they go',
          ),
          const SizedBox(height: 10),
          _DealRow(
            items: limitedTime,
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Budget Finds',
            subtitle: 'Quality essentials under ₹500',
          ),
          const SizedBox(height: 10),
          _DealRow(
            items: budgetFinds,
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          const SectionHeader(title: 'Best Offers'),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bestOffers.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 266,
              ),
              itemBuilder: (context, index) {
                final item = bestOffers[index];
                return ProductCard(
                  product: item,
                  isWishlisted: wishlist.contains(item.id),
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.productDetails,
                    arguments: item.id,
                  ),
                  onWishlistToggle: () =>
                      ref.read(wishlistProvider.notifier).toggle(item.id),
                );
              },
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _DealRow extends StatelessWidget {
  final List<Product> items;
  final Set<String> wishlist;
  final ValueChanged<String> onToggle;

  const _DealRow({
    required this.items,
    required this.wishlist,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 252,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final p = items[index];
          return ProductCard(
            product: p,
            width: 168,
            isWishlisted: wishlist.contains(p.id),
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.productDetails,
              arguments: p.id,
            ),
            onWishlistToggle: () => onToggle(p.id),
          );
        },
      ),
    );
  }
}
