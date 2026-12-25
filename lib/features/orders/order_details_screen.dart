import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/confirmation_dialog.dart';
import '../../data/models/order_item.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 24: Order Details with status timeline and role-aware simulated actions.
class OrderDetailsScreen extends ConsumerWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.id == orderId,
      orElse: () => orders.first,
    );
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Product summary card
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
                  imageUrl: order.productImage,
                  width: 78,
                  height: 78,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.productName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Formatters.price(order.price),
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      OrderStatusBadge(status: order.status),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Parties & Transaction info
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
                Text('Transaction Info', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                _DetailLine('Order ID', order.id.toUpperCase()),
                _PersonDetailLine('Buyer', order.buyerName),
                _PersonDetailLine('Seller', order.sellerName),
                _DetailLine('Request Date', Formatters.shortDate(order.requestDate)),
                _DetailLine('Amount', Formatters.price(order.price)),
                if (order.note != null && order.note!.isNotEmpty)
                  _DetailLine('Note', order.note!),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Status timeline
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
                Text('Order Timeline', style: textTheme.titleMedium),
                const SizedBox(height: 14),
                _TimelineStep(
                  title: 'Request Sent',
                  subtitle: 'Waiting for seller response',
                  isDone: true,
                ),
                _TimelineStep(
                  title: order.status == OrderStatus.cancelled
                      ? 'Cancelled / Rejected'
                      : 'Accepted',
                  subtitle: order.status == OrderStatus.cancelled
                      ? 'This request was closed'
                      : 'Meet on campus to inspect & collect',
                  isDone: order.status == OrderStatus.accepted ||
                      order.status == OrderStatus.completed ||
                      order.status == OrderStatus.cancelled,
                  isError: order.status == OrderStatus.cancelled,
                ),
                _TimelineStep(
                  title: 'Completed',
                  subtitle: 'Handover confirmed by both students',
                  isDone: order.status == OrderStatus.completed,
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Status-driven simulated actions
          if (order.isSale && order.status == OrderStatus.requested) ...[
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Reject',
                    foregroundColor: AppColors.error,
                    onPressed: () {
                      ref
                          .read(ordersProvider.notifier)
                          .updateStatus(order.id, OrderStatus.cancelled);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PrimaryButton(
                    label: 'Accept Request',
                    backgroundColor: AppColors.success,
                    onPressed: () {
                      ref
                          .read(ordersProvider.notifier)
                          .updateStatus(order.id, OrderStatus.accepted);
                    },
                  ),
                ),
              ],
            ),
          ] else if (!order.isSale && order.status == OrderStatus.requested) ...[
            PrimaryButton(
              label: 'Proceed to Payment Demo',
              icon: Icons.lock_outline_rounded,
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.paymentDemo,
                arguments: order.id,
              ),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Cancel Request',
              foregroundColor: AppColors.error,
              icon: Icons.cancel_outlined,
              onPressed: () async {
                final ok = await ConfirmationDialog.show(
                  context,
                  title: 'Cancel Request?',
                  message: 'Are you sure you want to cancel this purchase request?',
                  confirmLabel: 'Cancel Request',
                  isDestructive: true,
                );
                if (ok) {
                  ref
                      .read(ordersProvider.notifier)
                      .updateStatus(order.id, OrderStatus.cancelled);
                }
              },
            ),
          ] else if (order.status == OrderStatus.accepted) ...[
            PrimaryButton(
              label: 'Mark as Completed',
              icon: Icons.check_circle_outline_rounded,
              backgroundColor: AppColors.success,
              onPressed: () {
                ref
                    .read(ordersProvider.notifier)
                    .updateStatus(order.id, OrderStatus.completed);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Transaction marked completed!')),
                );
              },
            ),
          ] else if (order.status == OrderStatus.completed) ...[
            PrimaryButton(
              label: 'Write a Review',
              icon: Icons.star_outline_rounded,
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.writeReview,
                arguments: order.isSale ? order.buyerId : order.sellerId,
              ),
            ),
          ],
        ],
        ),
      ),
    );
  }
}

class _PersonDetailLine extends StatelessWidget {
  final String label;
  final String name;
  const _PersonDetailLine(this.label, this.name);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 105,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                UserAvatar(name: name, radius: 12),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleSmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  final String label;
  final String value;
  const _DetailLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleSmall,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isError;
  final bool isLast;

  const _TimelineStep({
    required this.title,
    required this.subtitle,
    this.isDone = false,
    this.isError = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isError
        ? AppColors.error
        : isDone
            ? AppColors.success
            : AppColors.border(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isDone || isError ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 2),
              ),
              child: isDone || isError
                  ? Icon(
                      isError ? Icons.close_rounded : Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    )
                  : null,
            ),
            if (!isLast)
              Container(width: 2, height: 34, color: color),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
