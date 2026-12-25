class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isOffer;
  final double? offerAmount;
  final String? attachmentLabel;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isOffer = false,
    this.offerAmount,
    this.attachmentLabel,
  });
}

class Conversation {
  final String id;
  final String participantId;
  final String participantName;
  final String participantAvatar;
  final bool isOnline;
  final String productId;
  final String productName;
  final String productImage;
  final double productPrice;
  final int unreadCount;
  final List<ChatMessage> messages;

  const Conversation({
    required this.id,
    required this.participantId,
    required this.participantName,
    required this.participantAvatar,
    required this.isOnline,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.productPrice,
    this.unreadCount = 0,
    required this.messages,
  });

  ChatMessage? get lastMessage =>
      messages.isNotEmpty ? messages.last : null;

  Conversation copyWith({
    int? unreadCount,
    List<ChatMessage>? messages,
  }) {
    return Conversation(
      id: id,
      participantId: participantId,
      participantName: participantName,
      participantAvatar: participantAvatar,
      isOnline: isOnline,
      productId: productId,
      productName: productName,
      productImage: productImage,
      productPrice: productPrice,
      unreadCount: unreadCount ?? this.unreadCount,
      messages: messages ?? this.messages,
    );
  }
}
