import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 15: Chat List screen displaying conversations with product thumbnails.
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: conversations.isEmpty
          ? EmptyState.chats()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: conversations.length,
              separatorBuilder: (_, _) =>
                  Divider(indent: 80, color: AppColors.border(context)),
              itemBuilder: (context, index) {
                final c = conversations[index];
                final last = c.lastMessage;
                return InkWell(
                  onTap: () {
                    ref.read(conversationsProvider.notifier).markRead(c.id);
                    Navigator.of(context).pushNamed(
                      AppRoutes.chatDetail,
                      arguments: c.id,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        UserAvatar(
                          name: c.participantName,
                          radius: 26,
                          isOnline: c.isOnline,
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
                                      c.participantName,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: c.unreadCount > 0
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (last != null)
                                    Text(
                                      Formatters.chatTime(last.timestamp),
                                      style: textTheme.labelSmall?.copyWith(
                                        color: c.unreadCount > 0
                                            ? AppColors.accent(context)
                                            : AppColors.textSecondary(context),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      last?.text ?? c.productName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: c.unreadCount > 0
                                            ? AppColors.textPrimary(context)
                                            : AppColors.textSecondary(context),
                                        fontWeight: c.unreadCount > 0
                                            ? FontWeight.w500
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  if (c.unreadCount > 0) ...[
                                    const SizedBox(width: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent(context),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${c.unreadCount}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                c.productName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.accent(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        AppImage(
                          imageUrl: c.productImage,
                          width: 48,
                          height: 48,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
