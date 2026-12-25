import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';

/// Reusable circular initial-letter avatar.
/// Never renders profile photographs or network images.
class UserAvatar extends StatelessWidget {
  final String? name;
  final double radius;
  final bool isOnline;
  final bool showBorder;

  const UserAvatar({
    super.key,
    required this.name,
    this.radius = 22,
    this.isOnline = false,
    this.showBorder = false,
  });

  static const List<Color> _palette = [
    AppColors.primary,
    AppColors.primaryDark,
    AppColors.primaryLight,
    Color(0xFF4F46E5),
    Color(0xFF24A46B),
    Color(0xFF0EA5E9),
    Color(0xFF0D9488),
    Color(0xFFD97706),
  ];

  static String extractInitial(String? rawName) {
    final trimmed = rawName?.trim() ?? '';
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  Color _pickColor(String? rawName) {
    final trimmed = rawName?.trim() ?? '';
    if (trimmed.isEmpty) return AppColors.lightTextSecondary;
    int hash = 0;
    for (final code in trimmed.toLowerCase().codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    return _palette[hash % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final diameter = radius * 2;
    final initial = extractInitial(name);
    final bgColor = _pickColor(name);

    return SizedBox(
      width: diameter,
      height: diameter,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: diameter,
            height: diameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor,
              border: showBorder
                  ? Border.all(color: AppColors.accent(context), width: 2)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: radius * 0.78,
                height: 1.0,
              ),
            ),
          ),
          if (isOnline)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: (diameter * 0.28).clamp(9, 14),
                height: (diameter * 0.28).clamp(9, 14),
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.surface(context),
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Compatibility wrapper delegating to [UserAvatar] (ignores any imageUrl).
class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final bool isOnline;
  final bool showBorder;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 44,
    this.isOnline = false,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return UserAvatar(
      name: name,
      radius: size / 2,
      isOnline: isOnline,
      showBorder: showBorder,
    );
  }
}
