import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/exchange_item.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/seller_info_card.dart';
import '../../app/routes.dart';

/// Screen 19: Exchange Request details with Accept / Reject / Send Message actions.
class ExchangeRequestScreen extends ConsumerWidget {
  final String exchangeId;

  const ExchangeRequestScreen({super.key, required this.exchangeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(exchangesProvider);
    final item = list.firstWhere(
      (e) => e.id == exchangeId,
      orElse: () => list.first,
    );
    final owner = UsersData.byId(item.ownerId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Exchange Details')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Side-by-side swap visual
          Row(
            children: [
              Expanded(
                child: _SwapCard(
                  label: 'Listed Item',
                  title: item.name,
                  imageUrl: item.imageUrl,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.accentSoft(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    color: AppColors.accent(context),
                  ),
                ),
              ),
              Expanded(
                child: _SwapCard(
                  label: item.offeredProductName != null
                      ? 'Offered Item'
                      : 'Looking For',
                  title: item.offeredProductName ?? item.wantedInExchange,
                  imageUrl: item.offeredProductImage ?? '',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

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
                Row(
                  children: [
                    ConditionBadge(condition: item.condition),
                    const Spacer(),
                    Text(
                      'Status: ${item.status.label}',
                      style: textTheme.labelMedium?.copyWith(
                        color: switch (item.status) {
                          ExchangeStatus.accepted => AppColors.success,
                          ExchangeStatus.rejected => AppColors.error,
                          ExchangeStatus.pending => AppColors.warning,
                          ExchangeStatus.open => AppColors.accent(context),
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(item.name, style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(item.description, style: textTheme.bodyMedium),
                if (item.notes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Note: ${item.notes}',
                    style: textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Posted ${Formatters.timeAgo(item.postedAt)}',
                  style: textTheme.labelSmall,
                ),
              ],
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
          const SizedBox(height: 22),

          if (item.status == ExchangeStatus.pending ||
              item.status == ExchangeStatus.open) ...[
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Reject',
                    icon: Icons.close_rounded,
                    foregroundColor: AppColors.error,
                    onPressed: () {
                      ref
                          .read(exchangesProvider.notifier)
                          .updateStatus(item.id, ExchangeStatus.rejected);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Exchange request rejected')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: 'Accept Request',
                    icon: Icons.check_rounded,
                    backgroundColor: AppColors.success,
                    onPressed: () {
                      ref
                          .read(exchangesProvider.notifier)
                          .updateStatus(item.id, ExchangeStatus.accepted);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Exchange request accepted!')),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SecondaryButton(
            label: 'Send Message',
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () {
              final allProducts = ref.read(productsProvider);
              final conv = ref
                  .read(conversationsProvider.notifier)
                  .ensureConversation(
                    participant: owner,
                    product: allProducts.first,
                  );
              Navigator.of(context).pushNamed(
                AppRoutes.chatDetail,
                arguments: conv.id,
              );
            },
          ),
        ],
        ),
      ),
    );
  }
}

class _SwapCard extends StatelessWidget {
  final String label;
  final String title;
  final String imageUrl;

  const _SwapCard({
    required this.label,
    required this.title,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        children: [
          AppImage(
            imageUrl: imageUrl,
            height: 92,
            width: double.infinity,
            borderRadius: BorderRadius.circular(10),
            fallbackIcon: Icons.swap_horiz_rounded,
          ),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            title,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
