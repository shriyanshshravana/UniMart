import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/review_item.dart';
import '../../data/state/app_providers.dart';

/// Screen 26: Write Review form saving reviews locally.
class WriteReviewScreen extends ConsumerStatefulWidget {
  final String targetUserId;

  const WriteReviewScreen({super.key, required this.targetUserId});

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  final _commentCtrl = TextEditingController();
  double _rating = 5.0;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final comment = _commentCtrl.text.trim();
    if (comment.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a short review comment.')),
      );
      return;
    }
    final user = ref.read(currentUserProvider);
    ref.read(reviewsProvider.notifier).addReview(
          ReviewItem(
            id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
            targetUserId: widget.targetUserId,
            reviewerName: user.name,
            reviewerDept: '${user.department} · ${user.semester}',
            reviewerAvatar: user.avatarUrl,
            rating: _rating,
            comment: comment,
            createdAt: DateTime.now(),
          ),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Review submitted locally. Thank you!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final target = UsersData.byId(widget.targetUserId);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Write a Review')),
      body: SafeArea(
        top: false,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border(context)),
            ),
            child: Column(
              children: [
                Text(
                  'How was your experience with ${target.name}?',
                  style: textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    final starVal = (i + 1).toDouble();
                    final filled = starVal <= _rating;
                    return IconButton(
                      iconSize: 38,
                      onPressed: () => setState(() => _rating = starVal),
                      icon: Icon(
                        filled ? Icons.star_rounded : Icons.star_border_rounded,
                        color: filled
                            ? AppColors.warning
                            : AppColors.textSecondary(context),
                      ),
                    );
                  }),
                ),
                Text(
                  '${_rating.toInt()} out of 5 stars',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.accent(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _commentCtrl,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Your Feedback',
              hintText: 'Share how the product condition, pricing, and meetup went...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Submit Review',
            icon: Icons.send_rounded,
            onPressed: _submit,
          ),
        ],
        ),
      ),
    );
  }
}
