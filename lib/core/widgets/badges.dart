import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import '../../data/models/order_item.dart';
import '../../data/models/product.dart';
import '../utils/formatters.dart';

class DiscountBadge extends StatelessWidget {
  final int percent;
  final bool compact;

  const DiscountBadge({
    super.key,
    required this.percent,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (percent <= 0) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.success,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '-$percent%',
        style: TextStyle(
          color: Colors.white,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
    );
  }
}

class ConditionBadge extends StatelessWidget {
  final ProductCondition condition;
  final bool compact;

  const ConditionBadge({
    super.key,
    required this.condition,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (condition) {
      ProductCondition.brandNew => (
          AppColors.successBg(context),
          AppColors.success,
        ),
      ProductCondition.likeNew => (
          AppColors.accentSoft(context),
          AppColors.accent(context),
        ),
      ProductCondition.used => (
          AppColors.warningBg(context),
          AppColors.warning,
        ),
      ProductCondition.heavilyUsed => (
          AppColors.errorBg(context),
          AppColors.error,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 2.5 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        condition.label,
        style: TextStyle(
          color: fg,
          fontSize: compact ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class AvailabilityBadge extends StatelessWidget {
  final ProductAvailability availability;

  const AvailabilityBadge({super.key, required this.availability});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (availability) {
      ProductAvailability.available => (
          AppColors.successBg(context),
          AppColors.success,
        ),
      ProductAvailability.reserved => (
          AppColors.warningBg(context),
          AppColors.warning,
        ),
      ProductAvailability.sold => (
          AppColors.errorBg(context),
          AppColors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        availability.label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      OrderStatus.requested => (
          AppColors.warningBg(context),
          AppColors.warning,
        ),
      OrderStatus.accepted => (
          AppColors.infoBg(context),
          AppColors.info,
        ),
      OrderStatus.completed => (
          AppColors.successBg(context),
          AppColors.success,
        ),
      OrderStatus.cancelled => (
          AppColors.errorBg(context),
          AppColors.error,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  final bool showLabel;
  final double size;

  const VerifiedBadge({
    super.key,
    this.showLabel = false,
    this.size = 16,
  });

  @override
  Widget build(BuildContext context) {
    if (!showLabel) {
      return Icon(Icons.verified_rounded, size: size, color: AppColors.success);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.successBg(context),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_rounded, size: 13, color: AppColors.success),
          const SizedBox(width: 4),
          const Text(
            'Verified',
            style: TextStyle(
              color: AppColors.success,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PriceDisplay extends StatelessWidget {
  final double price;
  final double originalPrice;
  final double fontSize;
  final bool showDiscountText;

  const PriceDisplay({
    super.key,
    required this.price,
    this.originalPrice = 0,
    this.fontSize = 15,
    this.showDiscountText = false,
  });

  @override
  Widget build(BuildContext context) {
    final discount = Formatters.discountPercent(originalPrice, price);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(
          Formatters.price(price),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary(context),
            letterSpacing: -0.2,
          ),
        ),
        if (originalPrice > price)
          Text(
            Formatters.price(originalPrice),
            style: TextStyle(
              fontSize: fontSize - 3,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary(context),
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColors.textSecondary(context),
            ),
          ),
        if (showDiscountText && discount > 0)
          Text(
            '$discount% off',
            style: TextStyle(
              fontSize: fontSize - 3,
              fontWeight: FontWeight.w700,
              color: AppColors.success,
            ),
          ),
      ],
    );
  }
}
