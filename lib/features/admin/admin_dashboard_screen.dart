import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../data/dummy_data/orders_reviews_data.dart';
import '../../data/models/product.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 32: Admin Dashboard UI demonstration.
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  final Set<String> _resolvedReports = {};

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(adminUsersProvider);
    final products = ref.watch(productsProvider);
    final activeCount = products
        .where((p) => p.availability == ProductAvailability.available)
        .length;
    final reports = OrdersReviewsData.reportedListings;
    final complaints = OrdersReviewsData.complaints;
    final suspicious = users.where((u) => !u.isVerified || u.isSuspended).toList();
    final textTheme = Theme.of(context).textTheme;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Users'),
              Tab(text: 'Products'),
              Tab(text: 'Reports'),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
          children: [
            // Overview
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 112,
                  ),
                  children: [
                    _AdminStat('Total Users', '${users.length}', AppColors.primary),
                    _AdminStat('Total Listings', '${products.length}', AppColors.info),
                    _AdminStat('Active Listings', '$activeCount', AppColors.success),
                    _AdminStat('Reported Items', '${reports.length}', AppColors.error),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Complaints (${complaints.length})', style: textTheme.titleLarge),
                const SizedBox(height: 10),
                ...complaints.map(
                  (c) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(c['user']!, style: textTheme.titleSmall),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: c['status'] == 'Resolved'
                                    ? AppColors.successBg(context)
                                    : AppColors.warningBg(context),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                c['status']!,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: c['status'] == 'Resolved'
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(c['subject']!, style: textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(c['date']!, style: textTheme.labelSmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Suspicious Accounts (${suspicious.length})',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                ...suspicious.map(
                  (u) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: UserAvatar(
                      name: u.name,
                      radius: 20,
                    ),
                    title: Text(u.name, style: textTheme.titleSmall),
                    subtitle: Text(
                      u.isSuspended ? 'Suspended (Demo)' : 'Unverified Student',
                      style: textTheme.bodySmall,
                    ),
                    trailing: TextButton(
                      onPressed: () =>
                          ref.read(adminUsersProvider.notifier).toggleSuspend(u.id),
                      child: Text(u.isSuspended ? 'Restore' : 'Review'),
                    ),
                  ),
                ),
              ],
            ),

            // Manage Users
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: users.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final u = users[i];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Row(
                    children: [
                      UserAvatar(
                        name: u.name,
                        radius: 22,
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
                                    style: textTheme.titleSmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (u.isVerified) ...[
                                  const SizedBox(width: 4),
                                  const VerifiedBadge(size: 14),
                                ],
                              ],
                            ),
                            Text(
                              '${u.department} · ${u.semester}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (!u.isVerified)
                        IconButton(
                          tooltip: 'Approve Verification',
                          icon: const Icon(
                            Icons.verified_user_outlined,
                            color: AppColors.success,
                            size: 20,
                          ),
                          onPressed: () => ref
                              .read(adminUsersProvider.notifier)
                              .toggleVerify(u.id),
                        ),
                      TextButton(
                        onPressed: () => ref
                            .read(adminUsersProvider.notifier)
                            .toggleSuspend(u.id),
                        child: Text(
                          u.isSuspended ? 'Restore' : 'Suspend',
                          style: TextStyle(
                            color: u.isSuspended
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Manage Products
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = products[i];
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Row(
                    children: [
                      AppImage(
                        imageUrl: p.primaryImage,
                        width: 54,
                        height: 54,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleSmall,
                            ),
                            Text(
                              '${Formatters.price(p.price)} · ${p.sellerName}',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove Listing',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                        ),
                        onPressed: () {
                          ref.read(productsProvider.notifier).deleteProduct(p.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Listing removed (Admin Demo)'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),

            // Reported Products
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: reports.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final r = reports[i];
                final isResolved = _resolvedReports.contains(r['id']);
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r['title']!, style: textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(
                        'Reason: ${r['reason']}',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      Text(
                        'Reported by ${r['reporter']}',
                        style: textTheme.labelSmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (isResolved)
                            const Text(
                              'Resolved',
                              style: TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          else
                            ElevatedButton(
                              onPressed: () => setState(
                                () => _resolvedReports.add(r['id']!),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Mark Resolved'),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
          ),
        ),
      ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _AdminStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
