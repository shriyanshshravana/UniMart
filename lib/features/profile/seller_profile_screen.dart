import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 14: Seller Profile screen with listings, reviews & about tabs.
class SellerProfileScreen extends ConsumerWidget {
  final String sellerId;

  const SellerProfileScreen({super.key, required this.sellerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seller = UsersData.byId(sellerId);
    final products = ref
        .watch(productsProvider)
        .where((p) => p.sellerId == seller.id)
        .toList();
    final reviews = ref
        .watch(reviewsProvider)
        .where((r) => r.targetUserId == seller.id)
        .toList();
    final avgRating = reviews.isEmpty
        ? seller.rating
        : reviews.fold<double>(0, (s, r) => s + r.rating) / reviews.length;
    final reviewCount =
        reviews.isEmpty ? seller.reviewCount : reviews.length;
    final followed = ref.watch(followedSellersProvider).contains(seller.id);
    final wishlist = ref.watch(wishlistProvider);
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Seller Profile'),
          actions: [
            IconButton(
              tooltip: 'Write Review',
              icon: const Icon(Icons.rate_review_outlined),
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.writeReview,
                arguments: seller.id,
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: NestedScrollView(
          headerSliverBuilder: (_, _) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  children: [
                    UserAvatar(
                      name: seller.name,
                      radius: 42,
                      isOnline: seller.isOnline,
                      showBorder: true,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(seller.name, style: textTheme.headlineSmall),
                        if (seller.isVerified) ...[
                          const SizedBox(width: 6),
                          const VerifiedBadge(showLabel: true),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${seller.college} · ${seller.department}',
                      style: textTheme.bodySmall,
                    ),
                    Text(
                      '${seller.semester} · Member since ${Formatters.shortDate(seller.memberSince)}',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),

                    // Stats row
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border(context)),
                      ),
                      child: Row(
                        children: [
                          _StatCol(
                            value: avgRating.toStringAsFixed(1),
                            label: '$reviewCount Reviews',
                            icon: Icons.star_rounded,
                            iconColor: AppColors.warning,
                          ),
                          _Divider(),
                          _StatCol(
                            value: '${products.length}',
                            label: 'Listings',
                          ),
                          _Divider(),
                          _StatCol(
                            value: '${seller.completedTransactions}',
                            label: 'Completed',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Chat',
                            icon: Icons.chat_bubble_outline_rounded,
                            height: 44,
                            onPressed: () {
                              if (products.isNotEmpty) {
                                final conv = ref
                                    .read(conversationsProvider.notifier)
                                    .ensureConversation(
                                      participant: seller,
                                      product: products.first,
                                    );
                                Navigator.of(context).pushNamed(
                                  AppRoutes.chatDetail,
                                  arguments: conv.id,
                                );
                              } else {
                                ref
                                    .read(bottomNavIndexProvider.notifier)
                                    .setIndex(3);
                                Navigator.of(context)
                                    .popUntil((r) => r.isFirst);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SecondaryButton(
                            label: followed ? 'Following' : 'Follow',
                            icon: followed
                                ? Icons.check_rounded
                                : Icons.person_add_alt_1_outlined,
                            height: 44,
                            onPressed: () => ref
                                .read(followedSellersProvider.notifier)
                                .toggle(seller.id),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabHeaderDelegate(
                TabBar(
                  tabs: [
                    Tab(text: 'Products (${products.length})'),
                    Tab(text: 'Reviews (${reviews.length})'),
                    const Tab(text: 'About'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              // Listed Products
              products.isEmpty
                  ? EmptyState.listings()
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: products.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        mainAxisExtent: 266,
                      ),
                      itemBuilder: (_, i) {
                        final p = products[i];
                        return ProductCard(
                          product: p,
                          isWishlisted: wishlist.contains(p.id),
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.productDetails,
                            arguments: p.id,
                          ),
                          onWishlistToggle: () => ref
                              .read(wishlistProvider.notifier)
                              .toggle(p.id),
                        );
                      },
                    ),

              // Reviews
              reviews.isEmpty
                  ? const EmptyState(
                      icon: Icons.star_outline_rounded,
                      title: 'No reviews yet',
                      subtitle:
                          'Be the first student to rate this seller after a campus deal.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: reviews.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final r = reviews[i];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface(context),
                            borderRadius: BorderRadius.circular(14),
                            border:
                                Border.all(color: AppColors.border(context)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  UserAvatar(
                                    name: r.reviewerName,
                                    radius: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          r.reviewerName,
                                          style: textTheme.titleSmall,
                                        ),
                                        Text(
                                          '${r.reviewerDept} · ${Formatters.timeAgo(r.createdAt)}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 16,
                                        color: AppColors.warning,
                                      ),
                                      const SizedBox(width: 2),
                                      Text(
                                        r.rating.toStringAsFixed(1),
                                        style: textTheme.labelMedium?.copyWith(
                                          color: AppColors.textPrimary(context),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(r.comment, style: textTheme.bodyMedium),
                            ],
                          ),
                        );
                      },
                    ),

              // About Seller
              ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bio', style: textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text(seller.bio, style: textTheme.bodyMedium),
                        const SizedBox(height: 16),
                        _AboutRow('Campus', seller.college),
                        _AboutRow('Department', seller.department),
                        _AboutRow('Semester', seller.semester),
                        _AboutRow(
                          'Verification',
                          seller.isVerified
                              ? 'Verified Student'
                              : 'Pending Verification',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? iconColor;

  const _StatCol({
    required this.value,
    required this.label,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: iconColor),
                const SizedBox(width: 3),
              ],
              Text(value, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: AppColors.border(context));
  }
}

class _AboutRow extends StatelessWidget {
  final String label;
  final String value;
  const _AboutRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(value, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabHeaderDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: AppColors.background(context),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabHeaderDelegate oldDelegate) => false;
}
