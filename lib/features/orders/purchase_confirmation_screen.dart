import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/order_item.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/seller_info_card.dart';

/// Purchase Confirmation Screen shown before creating an order or proceeding to Payment Demo.
class PurchaseConfirmationScreen extends ConsumerStatefulWidget {
  final Product product;

  const PurchaseConfirmationScreen({super.key, required this.product});

  @override
  ConsumerState<PurchaseConfirmationScreen> createState() =>
      _PurchaseConfirmationScreenState();
}

class _PurchaseConfirmationScreenState
    extends ConsumerState<PurchaseConfirmationScreen> {
  final _noteCtrl = TextEditingController(
    text: 'Can meet near Central Library after 4 PM.',
  );

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  OrderItem _createOrder(OrderStatus status) {
    final user = ref.read(currentUserProvider);
    final order = OrderItem(
      id: 'o_${DateTime.now().millisecondsSinceEpoch}',
      productId: widget.product.id,
      productName: widget.product.name,
      productImage: widget.product.primaryImage,
      price: widget.product.price,
      buyerId: user.id,
      buyerName: user.name,
      sellerId: widget.product.sellerId,
      sellerName: widget.product.sellerName,
      requestDate: DateTime.now(),
      status: status,
      isSale: false,
      note: _noteCtrl.text.trim(),
    );
    ref.read(ordersProvider.notifier).addOrder(order);
    return order;
  }

  void _sendRequestOnly() {
    _createOrder(OrderStatus.requested);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Purchase request sent for "${widget.product.name}"'),
      ),
    );
    Navigator.of(context).pushReplacementNamed(AppRoutes.myOrders);
  }

  void _proceedToPaymentDemo() {
    final order = _createOrder(OrderStatus.requested);
    Navigator.of(context).pushReplacementNamed(
      AppRoutes.paymentDemo,
      arguments: order.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final seller = UsersData.byId(p.sellerId);
    final textTheme = Theme.of(context).textTheme;
    final double platformFee = p.price >= 1000 ? 19 : 9;
    final double total = p.price + platformFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Purchase')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Row(
              children: [
                AppImage(
                  imageUrl: p.primaryImage,
                  width: 82,
                  height: 82,
                  borderRadius: BorderRadius.circular(12),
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
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      ConditionBadge(condition: p.condition, compact: true),
                      const SizedBox(height: 6),
                      PriceDisplay(
                        price: p.price,
                        originalPrice: p.originalPrice,
                        fontSize: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          SellerInfoCard(
            seller: seller,
            onViewProfile: () => Navigator.of(context).pushNamed(
              AppRoutes.sellerProfile,
              arguments: seller.id,
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Note for Seller (Meetup Point / Time)',
              alignLabelWithHint: true,
            ),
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
                Text('Summary', style: textTheme.titleMedium),
                const SizedBox(height: 10),
                _SummaryRow('Product Price', Formatters.price(p.price)),
                const SizedBox(height: 6),
                _SummaryRow('Campus Platform Fee', Formatters.price(platformFee)),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Divider(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Payable (Demo)', style: textTheme.titleMedium),
                    Text(
                      Formatters.price(total),
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.accent(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Proceed to Payment Demo',
            icon: Icons.lock_outline_rounded,
            onPressed: _proceedToPaymentDemo,
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Send Request Only (Pay at Meetup)',
            icon: Icons.handshake_outlined,
            onPressed: _sendRequestOnly,
          ),
        ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(value, style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
