import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 25: Reviews & Ratings screen with rating distribution bars.
class ReviewsScreen extends ConsumerWidget {
  final String targetUserId;

  const ReviewsScreen({super.key, required this.targetUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref
        .watch(reviewsProvider)
        .where((r) => r.targetUserId == targetUserId)
        .toList();
    final avg = reviews.isEmpty
        ? 0.0
        : reviews.fold<double>(0, (s, r) => s + r.rating) / reviews.length;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reviews & Ratings'),
        actions: [
          IconButton(
            tooltip: 'Write Review',
            icon: const Icon(Icons.rate_review_outlined),
            onPressed: () => Navigator.of(context).pushNamed(
              AppRoutes.writeReview,
              arguments: targetUserId,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: reviews.isEmpty
          ? EmptyState(
              icon: Icons.star_outline_rounded,
              title: 'No reviews yet',
              subtitle: 'Campus reviews will show up once deals are completed.',
              actionLabel: 'Write a Review',
              onAction: () => Navigator.of(context).pushNamed(
                AppRoutes.writeReview,
                arguments: targetUserId,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Rating summary
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border(context)),
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Text(
                            avg.toStringAsFixed(1),
                            style: textTheme.displaySmall,
                          ),
                          Row(
                            children: List.generate(
                              5,
                              (i) => Icon(
                                i < avg.round()
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 16,
                                color: AppColors.warning,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${reviews.length} review${reviews.length == 1 ? '' : 's'}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        child: Column(
                          children: List.generate(5, (idx) {
                            final star = 5 - idx;
                            final count = reviews
                                .where((r) => r.rating.round() == star)
                                .length;
                            final ratio =
                                reviews.isEmpty ? 0.0 : count / reviews.length;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                children: [
                                  Text('$star', style: textTheme.labelSmall),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 12,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 6,
                                        backgroundColor:
                                            AppColors.surfaceVariant(context),
                                        color: AppColors.warning,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 16,
                                    child: Text(
                                      '$count',
                                      style: textTheme.labelSmall,
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ...reviews.map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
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
                          children: [
                            UserAvatar(
                              name: r.reviewerName,
                              radius: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.reviewerName,
                                    style: textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${r.reviewerDept} · ${Formatters.timeAgo(r.createdAt)}',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.warningBg(context),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    r.rating.toStringAsFixed(1),
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.warning,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(r.comment, style: textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      ),
    );
  }
}
