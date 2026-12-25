import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/section_header.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/category_card.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/profile_avatar.dart';
import '../../shared/widgets/search_bar_widget.dart';

/// Screen 2: Main UniMart Home Dashboard.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final products = ref.watch(productsProvider);
    final wishlist = ref.watch(wishlistProvider);
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);
    final textTheme = Theme.of(context).textTheme;

    final available = products
        .where((p) => p.availability == ProductAvailability.available)
        .toList();
    final recent = [...available]
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
    final trending = available.where((p) => p.isTrending).toList();
    final recommended = available.where((p) => p.isRecommended).toList();
    final budgetFinds =
        available.where((p) => p.price <= 500).take(8).toList();

    final firstName = user.name.split(' ').first;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Top greeting bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello, $firstName!',
                            style: textTheme.headlineMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: AppColors.accent(context),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${user.college} Campus',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary(context),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Notifications icon
                    IconButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.notifications),
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: AppColors.surface(context),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border(context)),
                            ),
                            child: Icon(
                              Icons.notifications_outlined,
                              size: 20,
                              color: AppColors.textPrimary(context),
                            ),
                          ),
                          if (unreadNotifs > 0)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.error,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '$unreadNotifs',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () =>
                          ref.read(bottomNavIndexProvider.notifier).setIndex(4),
                      child: UserAvatar(
                        name: user.name,
                        radius: 20,
                        showBorder: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search + Filter shortcut
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
                child: SearchBarWidget(
                  readOnly: true,
                  hintText: 'Search books, laptops, notes...',
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.smartSearch),
                  onFilterTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.advancedFilters),
                ),
              ),
            ),

            // Promotional Campus Deals banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _CampusDealBanner(
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.campusDeals),
                ),
              ),
            ),

            // Quick Campus Modes (Exchange, Rent & Borrow, AI Tools, Wishlist)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _QuickModePill(
                        icon: Icons.swap_horiz_rounded,
                        label: 'Exchange',
                        color: AppColors.primary,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.exchangeDashboard),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickModePill(
                        icon: Icons.schedule_rounded,
                        label: 'Rent',
                        color: AppColors.success,
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.rentDashboard),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickModePill(
                        icon: Icons.auto_awesome_rounded,
                        label: 'AI Tools',
                        color: const Color(0xFF7C3AED),
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.aiFeatures),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _QuickModePill(
                        icon: Icons.favorite_outline_rounded,
                        label: 'Wishlist',
                        color: AppColors.error,
                        onTap: () =>
                            Navigator.of(context).pushNamed(AppRoutes.wishlist),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Categories
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 10),
                child: SectionHeader(
                  title: 'Categories',
                  actionLabel: 'See All',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.categories),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 102,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: CategoriesData.all.length,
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
            ),

            // Recently Listed
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 10),
                child: SectionHeader(
                  title: 'Recently Listed',
                  subtitle: 'Fresh drops from your campus',
                  actionLabel: 'View All',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.smartSearch),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _HorizontalProducts(
                products: recent.take(8).toList(),
                wishlist: wishlist,
                onWishlistToggle: (id) =>
                    ref.read(wishlistProvider.notifier).toggle(id),
              ),
            ),

            // Trending on Campus
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 10),
                child: SectionHeader(
                  title: 'Trending on Campus',
                  subtitle: 'Most viewed this week',
                  actionLabel: 'Explore',
                  onAction: () =>
                      ref.read(bottomNavIndexProvider.notifier).setIndex(1),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _HorizontalProducts(
                products: trending,
                wishlist: wishlist,
                onWishlistToggle: (id) =>
                    ref.read(wishlistProvider.notifier).toggle(id),
              ),
            ),

            // Budget-Friendly Finds
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 10),
                child: SectionHeader(
                  title: 'Budget-Friendly Finds',
                  subtitle: 'Awesome picks under ₹500',
                  actionLabel: 'Deals',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.campusDeals),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _HorizontalProducts(
                products: budgetFinds,
                wishlist: wishlist,
                onWishlistToggle: (id) =>
                    ref.read(wishlistProvider.notifier).toggle(id),
              ),
            ),

            // Recommended for You (2-column grid)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 22, bottom: 10),
                child: SectionHeader(
                  title: 'Recommended for You',
                  subtitle: 'Curated for your semester & interests',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = recommended[index];
                    return ProductCard(
                      product: product,
                      isWishlisted: wishlist.contains(product.id),
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.productDetails,
                        arguments: product.id,
                      ),
                      onWishlistToggle: () => ref
                          .read(wishlistProvider.notifier)
                          .toggle(product.id),
                    );
                  },
                  childCount: recommended.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 266,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampusDealBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _CampusDealBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        constraints: const BoxConstraints(minHeight: 156),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 8, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'CAMPUS DEALS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Up to 70% OFF',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Textbooks, tech & hostel finds',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Shop Now',
                          style: TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppImage(
                    imageUrl:
                        'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=500&q=80',
                    height: 132,
                    borderRadius: BorderRadius.circular(14),
                    fallbackIcon: Icons.local_offer_rounded,
                    fallbackColor: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickModePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickModePill({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textPrimary(context),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HorizontalProducts extends StatelessWidget {
  final List<Product> products;
  final Set<String> wishlist;
  final ValueChanged<String> onWishlistToggle;

  const _HorizontalProducts({
    required this.products,
    required this.wishlist,
    required this.onWishlistToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 252,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            product: product,
            width: 168,
            isWishlisted: wishlist.contains(product.id),
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.productDetails,
              arguments: product.id,
            ),
            onWishlistToggle: () => onWishlistToggle(product.id),
          );
        },
      ),
    );
  }
}
