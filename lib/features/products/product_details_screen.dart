import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/section_header.dart';
import '../../data/dummy_data/categories_data.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/seller_info_card.dart';

/// Screen 8: Product Details screen with carousel, specs, seller card, actions & related items.
class ProductDetailsScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _openChat(Product product) {
    final seller = UsersData.byId(product.sellerId);
    final conv = ref.read(conversationsProvider.notifier).ensureConversation(
          participant: seller,
          product: product,
        );
    Navigator.of(context).pushNamed(AppRoutes.chatDetail, arguments: conv.id);
  }

  void _requestPurchase(Product product) {
    Navigator.of(context).pushNamed(
      AppRoutes.purchaseConfirmation,
      arguments: product,
    );
  }

  Future<void> _showOfferDialog(Product product) async {
    final offerCtrl = TextEditingController(
      text: (product.price * 0.9).round().toString(),
    );
    final confirmed = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Make an Offer'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Listed price: ${Formatters.price(product.price)}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: offerCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Your Offer (₹)',
                prefixText: '₹ ',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(offerCtrl.text.trim());
              if (val != null && val > 0) Navigator.pop(ctx, val);
            },
            child: const Text('Send Offer'),
          ),
        ],
      ),
    );
    offerCtrl.dispose();
    if (confirmed != null && mounted) {
      final seller = UsersData.byId(product.sellerId);
      final conv = ref.read(conversationsProvider.notifier).ensureConversation(
            participant: seller,
            product: product,
          );
      ref.read(conversationsProvider.notifier).sendMessage(
            conv.id,
            'Hi! I would like to offer ${Formatters.price(confirmed)} for this item.',
            isOffer: true,
            offerAmount: confirmed,
          );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Offer of ${Formatters.price(confirmed)} sent!'),
        ),
      );
      Navigator.of(context).pushNamed(AppRoutes.chatDetail, arguments: conv.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final product = products.firstWhere(
      (p) => p.id == widget.productId,
      orElse: () => products.first,
    );
    final wishlist = ref.watch(wishlistProvider);
    final isWishlisted = wishlist.contains(product.id);
    final seller = UsersData.byId(product.sellerId);
    final category = CategoriesData.byId(product.categoryId);
    final textTheme = Theme.of(context).textTheme;

    final similar = products
        .where((p) => p.categoryId == product.categoryId && p.id != product.id)
        .take(6)
        .toList();
    final moreFromSeller = products
        .where((p) => p.sellerId == product.sellerId && p.id != product.id)
        .take(6)
        .toList();

    final images = product.imageUrls.isNotEmpty
        ? product.imageUrls
        : [''];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 310,
            pinned: true,
            backgroundColor: AppColors.surface(context),
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor:
                    AppColors.surface(context).withValues(alpha: 0.9),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor:
                      AppColors.surface(context).withValues(alpha: 0.9),
                  child: IconButton(
                    icon: Icon(
                      isWishlisted
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 20,
                      color: isWishlisted
                          ? AppColors.error
                          : AppColors.textPrimary(context),
                    ),
                    onPressed: () => ref
                        .read(wishlistProvider.notifier)
                        .toggle(product.id),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    controller: _pageCtrl,
                    itemCount: images.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (_, index) => AppImage(
                      imageUrl: images[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      fallbackIcon: category.icon,
                    ),
                  ),
                  if (images.length > 1)
                    Positioned(
                      bottom: 14,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          images.length,
                          (i) => AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: _currentPage == i ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: _currentPage == i
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges row
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ConditionBadge(condition: product.condition),
                      AvailabilityBadge(availability: product.availability),
                      if (product.discountPercent > 0)
                        DiscountBadge(percent: product.discountPercent),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(product.name, style: textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  PriceDisplay(
                    price: product.price,
                    originalPrice: product.originalPrice,
                    fontSize: 22,
                    showDiscountText: true,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: AppColors.textSecondary(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Posted ${Formatters.timeAgo(product.postedAt)}',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(width: 14),
                      Icon(
                        Icons.visibility_outlined,
                        size: 14,
                        color: AppColors.textSecondary(context),
                      ),
                      const SizedBox(width: 4),
                      Text('${product.views} views', style: textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Action buttons (Offer + Wishlist)
                  Row(
                    children: [
                      Expanded(
                        child: SecondaryButton(
                          label: 'Make an Offer',
                          icon: Icons.local_offer_outlined,
                          onPressed: () => _showOfferDialog(product),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SecondaryButton(
                          label: isWishlisted ? 'Saved' : 'Wishlist',
                          icon: isWishlisted
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          foregroundColor:
                              isWishlisted ? AppColors.error : null,
                          onPressed: () => ref
                              .read(wishlistProvider.notifier)
                              .toggle(product.id),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Seller Info Card
                  SellerInfoCard(
                    seller: seller,
                    onViewProfile: () => Navigator.of(context).pushNamed(
                      AppRoutes.sellerProfile,
                      arguments: seller.id,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  Text('Description', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Specifications
                  if (product.specs.isNotEmpty) ...[
                    Text('Specifications', style: textTheme.titleLarge),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border(context)),
                      ),
                      child: Column(
                        children: product.specs.entries
                            .toList()
                            .asMap()
                            .entries
                            .map((entry) {
                          final isLast =
                              entry.key == product.specs.length - 1;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              border: isLast
                                  ? null
                                  : Border(
                                      bottom: BorderSide(
                                        color: AppColors.border(context),
                                      ),
                                    ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: Text(
                                    entry.value.key,
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                                Expanded(
                                  flex: 6,
                                  child: Text(
                                    entry.value.value,
                                    style: textTheme.titleSmall,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Similar Products
                  if (similar.isNotEmpty) ...[
                    const SectionHeader(
                      title: 'Similar Products',
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 252,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: similar.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final item = similar[i];
                          return ProductCard(
                            product: item,
                            width: 164,
                            isWishlisted: wishlist.contains(item.id),
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.productDetails,
                              arguments: item.id,
                            ),
                            onWishlistToggle: () => ref
                                .read(wishlistProvider.notifier)
                                .toggle(item.id),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],

                  // More from this seller
                  if (moreFromSeller.isNotEmpty) ...[
                    SectionHeader(
                      title: 'More from ${seller.name.split(' ').first}',
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 252,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: moreFromSeller.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final item = moreFromSeller[i];
                          return ProductCard(
                            product: item,
                            width: 164,
                            isWishlisted: wishlist.contains(item.id),
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.productDetails,
                              arguments: item.id,
                            ),
                            onWishlistToggle: () => ref
                                .read(wishlistProvider.notifier)
                                .toggle(item.id),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          border: Border(top: BorderSide(color: AppColors.border(context))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: SecondaryButton(
                  label: 'Chat',
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () => _openChat(product),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: PrimaryButton(
                  label: product.availability == ProductAvailability.sold
                      ? 'Sold Out'
                      : 'Buy / Request',
                  icon: Icons.shopping_bag_outlined,
                  onPressed: product.availability == ProductAvailability.sold
                      ? null
                      : () => _requestPurchase(product),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
