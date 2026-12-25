import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/rental_item.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/seller_info_card.dart';

/// Screen 21: Rental Product Details screen.
class RentalDetailsScreen extends ConsumerWidget {
  final String rentalId;

  const RentalDetailsScreen({super.key, required this.rentalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rentals = ref.watch(rentalsProvider);
    final item = rentals.firstWhere(
      (r) => r.id == rentalId,
      orElse: () => rentals.first,
    );
    final owner = UsersData.byId(item.ownerId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(item.type.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          AppImage(
            imageUrl: item.imageUrl,
            height: 240,
            width: double.infinity,
            borderRadius: BorderRadius.circular(18),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ConditionBadge(condition: item.condition),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: item.type == RentalType.borrow
                      ? AppColors.successBg(context)
                      : AppColors.accentSoft(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.type == RentalType.borrow
                      ? 'Free Borrow'
                      : 'Campus Rental',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: item.type == RentalType.borrow
                        ? AppColors.success
                        : AppColors.accent(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(item.name, style: textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            item.pricePerDay == 0
                ? 'Free (Refundable Deposit: ${Formatters.price(item.securityDeposit)})'
                : '${Formatters.price(item.pricePerDay)} / day · Deposit ${Formatters.price(item.securityDeposit)}',
            style: textTheme.titleLarge?.copyWith(
              color: item.pricePerDay == 0
                  ? AppColors.success
                  : AppColors.accent(context),
            ),
          ),
          const SizedBox(height: 16),
          SellerInfoCard(
            seller: owner,
            onViewProfile: () => Navigator.of(context).pushNamed(
              AppRoutes.sellerProfile,
              arguments: owner.id,
            ),
          ),
          const SizedBox(height: 18),
          Text('About this item', style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(item.description, style: textTheme.bodyLarge),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: AppColors.accent(context),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Available Duration: ${item.availableDuration}',
                      style: textTheme.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Rental Terms', style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(item.terms, style: textTheme.bodySmall),
              ],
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
                  onPressed: () {
                    final products = ref.read(productsProvider);
                    final conv = ref
                        .read(conversationsProvider.notifier)
                        .ensureConversation(
                          participant: owner,
                          product: products.first,
                        );
                    Navigator.of(context).pushNamed(
                      AppRoutes.chatDetail,
                      arguments: conv.id,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: PrimaryButton(
                  label: 'Request Rental',
                  icon: Icons.event_available_rounded,
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.rentalBooking,
                    arguments: item.id,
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
