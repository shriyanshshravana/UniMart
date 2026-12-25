import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';

/// Animated shimmer-style skeleton box & domain skeleton presets (Screen 37).
class SkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 10,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.isDark(context)
        ? const Color(0xFF242438)
        : const Color(0xFFE8E7F2);
    final highlight = AppColors.isDark(context)
        ? const Color(0xFF31314A)
        : const Color(0xFFF3F2FA);

    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          color: Color.lerp(base, highlight, _controller.value),
        ),
      ),
    );
  }
}

class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
      ),
      padding: const EdgeInsets.all(10),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: double.infinity, height: 120, radius: 12),
          SizedBox(height: 10),
          SkeletonBox(width: 110, height: 13),
          SizedBox(height: 6),
          SkeletonBox(width: 75, height: 16),
          SizedBox(height: 8),
          SkeletonBox(width: 90, height: 11),
        ],
      ),
    );
  }
}

class ProductDetailsSkeleton extends StatelessWidget {
  const ProductDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(width: double.infinity, height: 280, radius: 18),
          SizedBox(height: 16),
          SkeletonBox(width: 240, height: 22),
          SizedBox(height: 10),
          SkeletonBox(width: 130, height: 26),
          SizedBox(height: 18),
          SkeletonBox(width: double.infinity, height: 72, radius: 16),
          SizedBox(height: 16),
          SkeletonBox(width: double.infinity, height: 14),
          SizedBox(height: 8),
          SkeletonBox(width: 220, height: 14),
        ],
      ),
    );
  }
}

class SellerProfileSkeleton extends StatelessWidget {
  const SellerProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          SkeletonBox(width: 84, height: 84, radius: 42),
          SizedBox(height: 12),
          SkeletonBox(width: 160, height: 20),
          SizedBox(height: 8),
          SkeletonBox(width: 210, height: 14),
          SizedBox(height: 18),
          SkeletonBox(width: double.infinity, height: 72, radius: 16),
        ],
      ),
    );
  }
}

class ChatListSkeleton extends StatelessWidget {
  const ChatListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, _) => const Row(
        children: [
          SkeletonBox(width: 52, height: 52, radius: 26),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 140, height: 15),
                SizedBox(height: 8),
                SkeletonBox(width: 200, height: 12),
              ],
            ),
          ),
          SizedBox(width: 10),
          SkeletonBox(width: 44, height: 44, radius: 10),
        ],
      ),
    );
  }
}
