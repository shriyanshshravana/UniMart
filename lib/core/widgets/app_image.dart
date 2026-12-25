import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';

/// Displays network or local picked images with clean loading & error fallbacks.
class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final Color? fallbackColor;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.inventory_2_outlined,
    this.fallbackColor,
  });

  bool get _isNetwork =>
      imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (imageUrl.isEmpty) {
      child = _buildFallback(context);
    } else if (_isNetwork) {
      child = Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, img, progress) {
          if (progress == null) return img;
          return Container(
            width: width,
            height: height,
            color: AppColors.surfaceVariant(context),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.accent(context).withValues(alpha: 0.45),
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stack) => _buildFallback(context),
      );
    } else if (!kIsWeb && File(imageUrl).existsSync()) {
      child = Image.file(
        File(imageUrl),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stack) => _buildFallback(context),
      );
    } else {
      child = _buildFallback(context);
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildFallback(BuildContext context) {
    final bg = fallbackColor ?? AppColors.accentSoft(context);
    final fg = AppColors.accent(context);
    return Container(
      width: width,
      height: height,
      color: bg,
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        size: (height != null && height! < 70) ? 22 : 34,
        color: fg.withValues(alpha: 0.72),
      ),
    );
  }
}
