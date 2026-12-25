import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/badges.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/exchange_item.dart';
import '../../data/state/app_providers.dart';

/// Screen 17: Exchange & Barter Dashboard.
class ExchangeDashboardScreen extends ConsumerWidget {
  const ExchangeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(exchangesProvider);
    final recommended = items.where((e) => e.isRecommended).toList();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exchange & Barter'),
        actions: [
          IconButton(
            tooltip: 'Create Exchange Listing',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.createExchange),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          // Exchange promotional banner
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF3925A8), AppColors.primaryLight],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.swap_horizontal_circle_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Swap Instead of Spend',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Trade textbooks, gadgets, or hostel gear directly with verified students — zero cash required.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Create Exchange Listing',
                  icon: Icons.add_rounded,
                  backgroundColor: Colors.white,
                  expanded: false,
                  height: 40,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.createExchange),
                ),
              ],
            ),
          ),

          const SectionHeader(
            title: 'Recommended Exchanges',
            subtitle: 'Popular swaps near your hostel',
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 222,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: recommended.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final item = recommended[i];
                return InkWell(
                  onTap: () => Navigator.of(context).pushNamed(
                    AppRoutes.exchangeRequest,
                    arguments: item.id,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 220,
                    decoration: BoxDecoration(
                      color: AppColors.surface(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppImage(
                            imageUrl: item.imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(15),
                            ),
                            fallbackIcon: Icons.swap_horiz_rounded,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 14,
                                    color: AppColors.accent(context),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      item.wantedInExchange,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.accent(context),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              _ExchangeStatusPill(status: item.status),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 22),
          const SectionHeader(
            title: 'Recently Listed for Exchange',
            subtitle: 'Tap any listing to view or respond',
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: InkWell(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.exchangeRequest,
                  arguments: item.id,
                ),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Row(
                    children: [
                      AppImage(
                        imageUrl: item.imageUrl,
                        width: 82,
                        height: 82,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall,
                                  ),
                                ),
                                _ExchangeStatusPill(status: item.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Wants: ${item.wantedInExchange}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.accent(context),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                ConditionBadge(
                                  condition: item.condition,
                                  compact: true,
                                ),
                                const Spacer(),
                                Text(
                                  '${item.ownerName} · ${Formatters.timeAgo(item.postedAt)}',
                                  style: textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _ExchangeStatusPill extends StatelessWidget {
  final ExchangeStatus status;
  const _ExchangeStatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (status) {
      ExchangeStatus.open => (AppColors.accentSoft(context), AppColors.accent(context)),
      ExchangeStatus.pending => (AppColors.warningBg(context), AppColors.warning),
      ExchangeStatus.accepted => (AppColors.successBg(context), AppColors.success),
      ExchangeStatus.rejected => (AppColors.errorBg(context), AppColors.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }
}
