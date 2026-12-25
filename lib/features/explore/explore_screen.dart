import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../core/widgets/section_header.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/category_card.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/search_bar_widget.dart';

/// Screen 3: Explore Marketplace screen.
class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref
        .watch(productsProvider)
        .where((p) => p.availability == ProductAvailability.available)
        .toList();
    final wishlist = ref.watch(wishlistProvider);

    final trending = products.where((p) => p.isTrending).toList();
    final recent = [...products]
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
    final recommended = products.where((p) => p.isRecommended).toList();
    final studyPicks = products
        .where((p) =>
            p.categoryId == 'engineering_books' ||
            p.categoryId == 'used_books' ||
            p.categoryId == 'notes')
        .toList();
    final techPicks = products
        .where((p) =>
            p.categoryId == 'laptops' ||
            p.categoryId == 'electronics' ||
            p.categoryId == 'headphones')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore'),
        actions: [
          IconButton(
            tooltip: 'Campus Deals',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.campusDeals),
            icon: const Icon(Icons.local_offer_outlined),
          ),
          IconButton(
            tooltip: 'Wishlist',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.wishlist),
            icon: const Icon(Icons.favorite_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
            child: SearchBarWidget(
              readOnly: true,
              hintText: 'Explore textbooks, gadgets, bikes...',
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.smartSearch),
              onFilterTap: () =>
                  Navigator.of(context).pushNamed(AppRoutes.advancedFilters),
            ),
          ),

          SectionHeader(
            title: 'Popular Categories',
            actionLabel: 'All 13',
            onAction: () =>
                Navigator.of(context).pushNamed(AppRoutes.categories),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 102,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: 8,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final cat = CategoriesData.all[index];
                return CategoryChipCard(
                  category: cat,
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.categoryProducts,
                    arguments: cat,
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),
          SectionHeader(
            title: 'Trending Products',
            actionLabel: 'See All',
            onAction: () =>
                Navigator.of(context).pushNamed(AppRoutes.smartSearch),
          ),
          const SizedBox(height: 10),
          _ProductCarousel(
            items: trending,
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          SectionHeader(
            title: 'Books & Study Material',
            actionLabel: 'View More',
            onAction: () => Navigator.of(context).pushNamed(
              AppRoutes.categoryProducts,
              arguments: CategoriesData.byId('engineering_books'),
            ),
          ),
          const SizedBox(height: 10),
          _ProductCarousel(
            items: studyPicks,
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          SectionHeader(
            title: 'Tech & Gadgets',
            actionLabel: 'View More',
            onAction: () => Navigator.of(context).pushNamed(
              AppRoutes.categoryProducts,
              arguments: CategoriesData.byId('electronics'),
            ),
          ),
          const SizedBox(height: 10),
          _ProductCarousel(
            items: techPicks,
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          const SectionHeader(title: 'Recently Added'),
          const SizedBox(height: 10),
          _ProductCarousel(
            items: recent.take(6).toList(),
            wishlist: wishlist,
            onToggle: (id) => ref.read(wishlistProvider.notifier).toggle(id),
          ),

          const SizedBox(height: 22),
          const SectionHeader(title: 'Recommended for You'),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recommended.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 266,
              ),
              itemBuilder: (context, index) {
                final item = recommended[index];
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
    );
  }
}

class _ProductCarousel extends StatelessWidget {
  final List<Product> items;
  final Set<String> wishlist;
  final ValueChanged<String> onToggle;

  const _ProductCarousel({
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
