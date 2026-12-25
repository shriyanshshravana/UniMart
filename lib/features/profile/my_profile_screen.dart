import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/badges.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 29: My Profile screen with complete menu navigation.
class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('About UniMart'),
        content: const Text(
          'UniMart – Your Campus Marketplace\nVersion 1.0.0\n\n'
          'A frontend demonstration marketplace built exclusively for college students to buy, sell, exchange, rent, and borrow within their campus community using local sample data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showHelpSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Help & Support', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.location_on_outlined),
                title: Text('Safe Campus Meetups'),
                subtitle: Text('Meet in daylight near Central Library, LHC, or Mega Mess.'),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.verified_user_outlined),
                title: Text('Student Verification'),
                subtitle: Text('Verified badges indicate college ID demo verification.'),
              ),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.email_outlined),
                title: Text('Contact Demo Team'),
                subtitle: Text('support@unimart-campus.edu (Demo Only)'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);
    final wishlistCount = ref.watch(wishlistProvider).length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          // Profile Header Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Row(
              children: [
                UserAvatar(
                  name: user.name,
                  radius: 34,
                  showBorder: true,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name,
                              style: textTheme.titleLarge,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (user.isVerified) ...[
                            const SizedBox(width: 5),
                            const VerifiedBadge(size: 17),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${user.college} · ${user.semester}',
                        style: textTheme.bodySmall,
                      ),
                      Text(
                        user.department,
                        style: textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.accent(context),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit Profile',
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.editProfile),
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.accent(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Menu Group 1: Marketplace Activity
          _MenuCard(
            items: [
              _MenuEntry(
                icon: Icons.dashboard_outlined,
                title: 'My Dashboard',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.myDashboard),
              ),
              _MenuEntry(
                icon: Icons.inventory_2_outlined,
                title: 'My Listings',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.myListings),
              ),
              _MenuEntry(
                icon: Icons.receipt_long_outlined,
                title: 'My Orders',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.myOrders),
              ),
              _MenuEntry(
                icon: Icons.favorite_outline_rounded,
                title: 'Wishlist',
                badge: wishlistCount > 0 ? '$wishlistCount' : null,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.wishlist),
              ),
              _MenuEntry(
                icon: Icons.star_outline_rounded,
                title: 'My Reviews',
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.reviews,
                  arguments: user.id,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Menu Group 2: Campus Features
          _MenuCard(
            items: [
              _MenuEntry(
                icon: Icons.swap_horiz_rounded,
                title: 'Exchange & Barter',
                onTap: () => Navigator.of(context)
                    .pushNamed(AppRoutes.exchangeDashboard),
              ),
              _MenuEntry(
                icon: Icons.schedule_rounded,
                title: 'Rent & Borrow',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.rentDashboard),
              ),
              _MenuEntry(
                icon: Icons.auto_awesome_outlined,
                title: 'AI Tools (Demo)',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.aiFeatures),
              ),
              _MenuEntry(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Admin Dashboard (Demo)',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.adminDashboard),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Menu Group 3: Account & Settings
          _MenuCard(
            items: [
              _MenuEntry(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                badge: unreadNotifs > 0 ? '$unreadNotifs' : null,
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.notifications),
              ),
              _MenuEntry(
                icon: Icons.verified_user_outlined,
                title: 'Student Verification',
                trailingText: user.isVerified ? 'Verified' : 'Verify',
                onTap: () => Navigator.of(context)
                    .pushNamed(AppRoutes.studentVerification),
              ),
              _MenuEntry(
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.settings),
              ),
              _MenuEntry(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                onTap: () => _showHelpSheet(context),
              ),
              _MenuEntry(
                icon: Icons.info_outline_rounded,
                title: 'About UniMart',
                onTap: () => _showAboutDialog(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuEntry {
  final IconData icon;
  final String title;
  final String? badge;
  final String? trailingText;
  final VoidCallback onTap;

  const _MenuEntry({
    required this.icon,
    required this.title,
    this.badge,
    this.trailingText,
    required this.onTap,
  });
}

class _MenuCard extends StatelessWidget {
  final List<_MenuEntry> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final item = entry.value;
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant(context),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    size: 19,
                    color: AppColors.textPrimary(context),
                  ),
                ),
                title: Text(
                  item.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (item.badge != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    if (item.trailingText != null)
                      Text(
                        item.trailingText!,
                        style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textSecondary(context),
                    ),
                  ],
                ),
                onTap: item.onTap,
              ),
              if (!isLast)
                Divider(indent: 62, color: AppColors.border(context)),
            ],
          );
        }).toList(),
      ),
    );
  }
}
