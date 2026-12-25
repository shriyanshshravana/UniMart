import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_image.dart';
import '../../data/dummy_data/users_data.dart';
import '../../data/models/conversation.dart';
import '../../data/state/app_providers.dart';
import '../../shared/widgets/profile_avatar.dart';

/// Screen 16: Individual Chat screen with simulated local messaging & offer bubbles.
class IndividualChatScreen extends ConsumerStatefulWidget {
  final String conversationId;

  const IndividualChatScreen({super.key, required this.conversationId});

  @override
  ConsumerState<IndividualChatScreen> createState() =>
      _IndividualChatScreenState();
}

class _IndividualChatScreenState extends ConsumerState<IndividualChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  int _lastMsgCount = 0;

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    ref
        .read(conversationsProvider.notifier)
        .sendMessage(widget.conversationId, text);
    _msgCtrl.clear();
    _scrollToBottom();
  }

  void _attachDemo() {
    ref.read(conversationsProvider.notifier).sendMessage(
          widget.conversationId,
          'Shared campus meetup location: Central Library Entrance',
          attachmentLabel: 'Meetup Pin (Demo)',
        );
  }

  @override
  Widget build(BuildContext context) {
    final conversations = ref.watch(conversationsProvider);
    final conv = conversations.firstWhere(
      (c) => c.id == widget.conversationId,
      orElse: () => conversations.first,
    );
    if (conv.messages.length != _lastMsgCount) {
      _lastMsgCount = conv.messages.length;
      _scrollToBottom();
    }
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.sellerProfile,
            arguments: conv.participantId,
          ),
          child: Row(
            children: [
              UserAvatar(
                name: conv.participantName,
                radius: 19,
                isOnline: conv.isOnline,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conv.participantName,
                      style: textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      conv.isOnline ? 'Online now' : 'Offline',
                      style: textTheme.labelSmall?.copyWith(
                        color: conv.isOnline
                            ? AppColors.success
                            : AppColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Related product strip
          InkWell(
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.productDetails,
              arguments: conv.productId,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface(context),
                border: Border(
                  bottom: BorderSide(color: AppColors.border(context)),
                ),
              ),
              child: Row(
                children: [
                  AppImage(
                    imageUrl: conv.productImage,
                    width: 44,
                    height: 44,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          conv.productName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          Formatters.price(conv.productPrice),
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.accent(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              ),
            ),
          ),

          // Message list
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              itemCount: conv.messages.length,
              itemBuilder: (_, index) {
                final msg = conv.messages[index];
                final isMe = msg.senderId == UsersData.currentUserId;
                return _ChatBubble(message: msg, isMe: isMe);
              },
            ),
          ),

          // Composer bar
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              border: Border(
                top: BorderSide(color: AppColors.border(context)),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Row(
                children: [
                  IconButton(
                    tooltip: 'Attach Meetup Pin',
                    icon: Icon(
                      Icons.attach_file_rounded,
                      color: AppColors.textSecondary(context),
                    ),
                    onPressed: _attachDemo,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        fillColor: AppColors.surfaceVariant(context),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide(
                            color: AppColors.accent(context),
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.accent(context),
                    child: IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                      onPressed: _send,
                    ),
                  ),
                ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final bool isMe;

  const _ChatBubble({required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final bubbleColor =
        isMe ? AppColors.accent(context) : AppColors.surface(context);
    final textColor = isMe ? Colors.white : AppColors.textPrimary(context);
    final metaColor = isMe
        ? Colors.white.withValues(alpha: 0.78)
        : AppColors.textSecondary(context);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 8),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 16),
          ),
          border: isMe
              ? null
              : Border.all(color: AppColors.border(context)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.isOffer && message.offerAmount != null) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isMe
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppColors.accentSoft(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Offer: ${Formatters.price(message.offerAmount!)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isMe ? Colors.white : AppColors.accent(context),
                  ),
                ),
              ),
            ],
            if (message.attachmentLabel != null) ...[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_rounded, size: 15, color: textColor),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      message.attachmentLabel!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            Text(
              message.text,
              style: TextStyle(fontSize: 14, color: textColor, height: 1.35),
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.chatTime(message.timestamp),
              style: TextStyle(fontSize: 10, color: metaColor),
            ),
          ],
        ),
      ),
    );
  }
}
