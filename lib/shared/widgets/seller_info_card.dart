import 'package:material_ui/material_ui.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/badges.dart';
import '../../data/models/user_profile.dart';
import 'profile_avatar.dart';

class SellerInfoCard extends StatelessWidget {
  final UserProfile seller;
  final VoidCallback? onViewProfile;
  final String actionLabel;

  const SellerInfoCard({
    super.key,
    required this.seller,
    this.onViewProfile,
    this.actionLabel = 'View Profile',
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: AppConstants.subtleShadow(context),
      ),
      child: Row(
        children: [
          UserAvatar(
            name: seller.name,
            radius: 25,
            isOnline: seller.isOnline,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        seller.name,
                        style: textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (seller.isVerified) ...[
                      const SizedBox(width: 5),
                      const VerifiedBadge(size: 16),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${seller.college} · ${seller.department}',
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 14,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      seller.rating.toStringAsFixed(1),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      ' (${seller.reviewCount}) · ${seller.semester}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onViewProfile != null)
            TextButton(
              onPressed: onViewProfile,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.accentSoft(context),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                actionLabel,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.accent(context),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
