import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../data/models/order_item.dart';
import '../../data/state/app_providers.dart';

enum _PayOutcome { success, failed, cancelled }
enum _PayStage { checkout, processing, result }

/// Payment Gateway DEMONSTRATION UI (no real gateway, no real money).
class PaymentDemoScreen extends ConsumerStatefulWidget {
  final String orderId;

  const PaymentDemoScreen({super.key, required this.orderId});

  @override
  ConsumerState<PaymentDemoScreen> createState() => _PaymentDemoScreenState();
}

class _PaymentDemoScreenState extends ConsumerState<PaymentDemoScreen> {
  static const List<(String, IconData, String)> _methods = [
    ('UPI', Icons.qr_code_2_rounded, 'GPay, PhonePe, BHIM (Demo)'),
    ('Credit Card', Icons.credit_card_rounded, 'Visa / Mastercard (Demo)'),
    ('Debit Card', Icons.payment_rounded, 'RuPay / Debit Card (Demo)'),
    ('Net Banking', Icons.account_balance_rounded, 'All major banks (Demo)'),
    ('Wallet', Icons.account_balance_wallet_outlined, 'Campus Wallet (Demo)'),
  ];

  String _selectedMethod = 'UPI';
  _PayOutcome _demoOutcome = _PayOutcome.success;
  _PayStage _stage = _PayStage.checkout;
  final _couponCtrl = TextEditingController();
  double _discount = 0;
  String? _couponMsg;
  String? _txId;

  @override
  void dispose() {
    _couponCtrl.dispose();
    super.dispose();
  }

  void _applyCoupon(double price) {
    final code = _couponCtrl.text.trim().toUpperCase();
    if (code == 'CAMPUS10' || code == 'UNIMART10') {
      setState(() {
        _discount = (price * 0.10).clamp(0, 500).roundToDouble();
        _couponMsg = 'Coupon applied! You saved ${Formatters.price(_discount)}.';
      });
    } else if (code == 'STUDENT50') {
      setState(() {
        _discount = price > 100 ? 50 : 0;
        _couponMsg = 'STUDENT50 applied! ₹50 off.';
      });
    } else {
      setState(() {
        _discount = 0;
        _couponMsg = 'Try code CAMPUS10 or STUDENT50.';
      });
    }
  }

  Future<void> _payNow(OrderItem order) async {
    setState(() => _stage = _PayStage.processing);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    final tx = 'UNI${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(99)}';
    if (_demoOutcome == _PayOutcome.success) {
      ref.read(ordersProvider.notifier).updateStatus(
            order.id,
            OrderStatus.accepted,
          );
    } else if (_demoOutcome == _PayOutcome.cancelled) {
      ref.read(ordersProvider.notifier).updateStatus(
            order.id,
            OrderStatus.cancelled,
          );
    }

    setState(() {
      _txId = tx;
      _stage = _PayStage.result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.id == widget.orderId,
      orElse: () => orders.first,
    );
    final double platformFee = order.price >= 1000 ? 19 : 9;
    final double total = (order.price + platformFee - _discount).clamp(1, 999999);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Demo'),
      ),
      body: SafeArea(
        top: false,
        child: switch (_stage) {
        _PayStage.checkout => _buildCheckout(context, order, platformFee, total),
        _PayStage.processing => _buildProcessing(context),
        _PayStage.result => _buildResult(context, order, total),
      },
      ),
    );
  }

  Widget _buildCheckout(
    BuildContext context,
    OrderItem order,
    double platformFee,
    double total,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        // Demo warning pill
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.warningBg(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.science_outlined, size: 18, color: AppColors.warning),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Demo Payment Gateway — no real credentials or money processed.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Product summary
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border(context)),
          ),
          child: Row(
            children: [
              AppImage(
                imageUrl: order.productImage,
                width: 66,
                height: 66,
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
                    const SizedBox(height: 3),
                    Text('Seller: ${order.sellerName}', style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Coupon Code
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _couponCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Coupon Code',
                  hintText: 'CAMPUS10 / STUDENT50',
                  prefixIcon: Icon(Icons.local_offer_outlined),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: () => _applyCoupon(order.price),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
        if (_couponMsg != null) ...[
          const SizedBox(height: 6),
          Text(
            _couponMsg!,
            style: textTheme.labelSmall?.copyWith(
              color: _discount > 0 ? AppColors.success : AppColors.textSecondary(context),
            ),
          ),
        ],
        const SizedBox(height: 20),

        // Payment Methods
        Text('Select Payment Method', style: textTheme.titleMedium),
        const SizedBox(height: 10),
        Material(
          color: AppColors.surface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.border(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: _methods.asMap().entries.map((entry) {
              final (name, icon, sub) = entry.value;
              final isSelected = _selectedMethod == name;
              final isLast = entry.key == _methods.length - 1;
              return Column(
                children: [
                  ListTile(
                    leading: Icon(
                      icon,
                      color: isSelected
                          ? AppColors.accent(context)
                          : AppColors.textSecondary(context),
                    ),
                    title: Text(name, style: textTheme.titleSmall),
                    subtitle: Text(sub, style: textTheme.bodySmall),
                    trailing: Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppColors.accent(context)
                          : AppColors.textSecondary(context),
                    ),
                    onTap: () => setState(() => _selectedMethod = name),
                  ),
                  if (!isLast) const Divider(indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 18),

        // Demo Outcome Selector
        Text('Demo Simulation Result', style: textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Success'),
              selected: _demoOutcome == _PayOutcome.success,
              onSelected: (_) => setState(() => _demoOutcome = _PayOutcome.success),
            ),
            ChoiceChip(
              label: const Text('Fail'),
              selected: _demoOutcome == _PayOutcome.failed,
              onSelected: (_) => setState(() => _demoOutcome = _PayOutcome.failed),
            ),
            ChoiceChip(
              label: const Text('Cancel'),
              selected: _demoOutcome == _PayOutcome.cancelled,
              onSelected: (_) => setState(() => _demoOutcome = _PayOutcome.cancelled),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Price Breakdown
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border(context)),
          ),
          child: Column(
            children: [
              _Line('Product Price', Formatters.price(order.price)),
              const SizedBox(height: 6),
              _Line('Platform Fee', Formatters.price(platformFee)),
              if (_discount > 0) ...[
                const SizedBox(height: 6),
                _Line(
                  'Coupon Discount',
                  '- ${Formatters.price(_discount)}',
                  valueColor: AppColors.success,
                ),
              ],
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total Amount', style: textTheme.titleMedium),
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
        const SizedBox(height: 22),

        PrimaryButton(
          label: 'Pay Now · ${Formatters.price(total)}',
          icon: Icons.lock_rounded,
          onPressed: () => _payNow(order),
        ),
      ],
    );
  }

  Widget _buildProcessing(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: CircularProgressIndicator(
                strokeWidth: 4,
                color: AppColors.accent(context),
              ),
            ),
            const SizedBox(height: 22),
            Text('Processing Payment...', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Simulating $_selectedMethod checkout locally',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, OrderItem order, double total) {
    final textTheme = Theme.of(context).textTheme;
    final (IconData icon, Color color, Color bg, String title, String subtitle) =
        switch (_demoOutcome) {
      _PayOutcome.success => (
          Icons.check_circle_rounded,
          AppColors.success,
          AppColors.successBg(context),
          'Payment Successful!',
          'Your simulated payment succeeded and order status is now Accepted.',
        ),
      _PayOutcome.failed => (
          Icons.error_rounded,
          AppColors.error,
          AppColors.errorBg(context),
          'Payment Failed',
          'Simulated payment declined. No money was deducted. Try again anytime.',
        ),
      _PayOutcome.cancelled => (
          Icons.cancel_rounded,
          AppColors.warning,
          AppColors.warningBg(context),
          'Payment Cancelled',
          'You cancelled the simulated checkout. Your demo order was marked cancelled.',
        ),
    };

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 46, color: color),
            ),
            const SizedBox(height: 18),
            Text(title, style: textTheme.headlineMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // Receipt Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border(context)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Transaction Receipt (Demo)', style: textTheme.titleSmall),
                  const Divider(height: 20),
                  _Line('Transaction ID', _txId ?? 'N/A'),
                  const SizedBox(height: 6),
                  _Line('Item', order.productName),
                  const SizedBox(height: 6),
                  _Line('Seller', order.sellerName),
                  const SizedBox(height: 6),
                  _Line('Method', _selectedMethod),
                  const SizedBox(height: 6),
                  _Line('Amount', Formatters.price(total)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (_demoOutcome == _PayOutcome.failed) ...[
              PrimaryButton(
                label: 'Retry Payment',
                onPressed: () => setState(() => _stage = _PayStage.checkout),
              ),
              const SizedBox(height: 10),
            ],
            PrimaryButton(
              label: 'View My Orders',
              backgroundColor: _demoOutcome == _PayOutcome.failed
                  ? AppColors.primaryDark
                  : AppColors.accent(context),
              onPressed: () => Navigator.of(context)
                  .pushReplacementNamed(AppRoutes.myOrders),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              label: 'Back to Home',
              onPressed: () {
                ref.read(bottomNavIndexProvider.notifier).setIndex(0);
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.mainShell,
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  const _Line(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: valueColor,
                ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
