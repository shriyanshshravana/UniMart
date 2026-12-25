import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/badges.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/user_profile.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Demo Account Selection Screen for one-tap persona switching.
class DemoAccountSelectionScreen extends ConsumerWidget {
  const DemoAccountSelectionScreen({super.key});

  void _select(BuildContext context, WidgetRef ref, UserProfile user) {
    ref.read(currentUserProvider.notifier).updateProfile(
          name: user.name,
          email: user.email,
          college: user.college,
          department: user.department,
          semester: user.semester,
          phone: user.phone,
          bio: user.bio,
          avatarUrl: user.avatarUrl,
        );
    ref.read(currentUserProvider.notifier).setVerified(user.isVerified);
    ref.read(authProvider.notifier).loginAsDemo(user.email);
    ref.read(bottomNavIndexProvider.notifier).setIndex(0);
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.mainShell,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final accounts = UsersData.sellers.take(4).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Select Demo Account')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Tap any student account below to explore UniMart instantly.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary(context),
            ),
          ),
          const SizedBox(height: 16),
          ...accounts.asMap().entries.map((entry) {
            final u = entry.value;
            final isPrimary = entry.key == 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: AppColors.surface(context),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: isPrimary
                        ? AppColors.accent(context)
                        : AppColors.border(context),
                    width: isPrimary ? 1.5 : 1,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _select(context, ref, u),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        UserAvatar(
                          name: u.name,
                          radius: 26,
                          isOnline: u.isOnline,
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
                                      u.name,
                                      style: textTheme.titleMedium,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (u.isVerified) ...[
                                    const SizedBox(width: 5),
                                    const VerifiedBadge(size: 15),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${u.department} · ${u.semester}',
                                style: textTheme.bodySmall,
                              ),
                              Text(
                                u.email,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.accent(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isPrimary)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft(context),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Primary',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent(context),
                              ),
                            ),
                          )
                        else
                          const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
        ),
      ),
    );
  }
}
