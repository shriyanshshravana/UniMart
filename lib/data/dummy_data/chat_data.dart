import '../models/conversation.dart';
import '../models/notification_item.dart';
import 'users_data.dart';

class ChatData {
  ChatData._();

  static final DateTime _now = DateTime.now();

  static final List<Conversation> initialConversations = [
    Conversation(
      id: 'c_01',
      participantId: 'u_rohan',
      participantName: 'Rohan Mehta',
      participantAvatar: UsersData.byId('u_rohan').avatarUrl,
      isOnline: true,
      productId: 'p_01',
      productName: 'Apple MacBook Air M1',
      productImage:
          'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&q=80',
      productPrice: 54999,
      unreadCount: 2,
      messages: [
        ChatMessage(
          id: 'm1',
          senderId: UsersData.currentUserId,
          text: 'Hi Rohan! Is the MacBook Air M1 still available?',
          timestamp: _now.subtract(const Duration(hours: 2, minutes: 10)),
        ),
        ChatMessage(
          id: 'm2',
          senderId: 'u_rohan',
          text: 'Hey Shriyansh! Yes, it is still available. Box and charger both intact.',
          timestamp: _now.subtract(const Duration(hours: 2, minutes: 5)),
        ),
        ChatMessage(
          id: 'm3',
          senderId: UsersData.currentUserId,
          text: 'Would you consider ₹51,500? I can check it near LHC today.',
          timestamp: _now.subtract(const Duration(minutes: 45)),
          isOffer: true,
          offerAmount: 51500,
        ),
        ChatMessage(
          id: 'm4',
          senderId: 'u_rohan',
          text: 'Lowest I can go is ₹53,000 since battery health is 93% with zero dents.',
          timestamp: _now.subtract(const Duration(minutes: 22)),
          isOffer: true,
          offerAmount: 53000,
        ),
        ChatMessage(
          id: 'm5',
          senderId: 'u_rohan',
          text: 'Free around 5 PM outside Central Library if you want to inspect it!',
          timestamp: _now.subtract(const Duration(minutes: 18)),
        ),
      ],
    ),
    Conversation(
      id: 'c_02',
      participantId: 'u_ananya',
      participantName: 'Ananya Verma',
      participantAvatar: UsersData.byId('u_ananya').avatarUrl,
      isOnline: true,
      productId: 'p_03',
      productName: 'Higher Engineering Mathematics',
      productImage:
          'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=400&q=80',
      productPrice: 249,
      unreadCount: 1,
      messages: [
        ChatMessage(
          id: 'm21',
          senderId: UsersData.currentUserId,
          text: 'Hey Ananya, is B.S. Grewal available with the Physics notes combo?',
          timestamp: _now.subtract(const Duration(hours: 5)),
        ),
        ChatMessage(
          id: 'm22',
          senderId: 'u_ananya',
          text: 'Yes! I can give both together for ₹350 flat.',
          timestamp: _now.subtract(const Duration(hours: 4, minutes: 35)),
        ),
      ],
    ),
    Conversation(
      id: 'c_03',
      participantId: 'u_karthik',
      participantName: 'Karthik Nair',
      participantAvatar: UsersData.byId('u_karthik').avatarUrl,
      isOnline: false,
      productId: 'p_11',
      productName: 'Hero Sprint Hybrid Bicycle',
      productImage:
          'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=400&q=80',
      productPrice: 5499,
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'm31',
          senderId: UsersData.currentUserId,
          text: 'Hi Karthik, do gears shift smoothly on the Hero Sprint?',
          timestamp: _now.subtract(const Duration(days: 1, hours: 3)),
        ),
        ChatMessage(
          id: 'm32',
          senderId: 'u_karthik',
          text: 'Yep! Serviced it last month at the campus cycle shop. You can take a test ride near Amber Hostel.',
          timestamp: _now.subtract(const Duration(days: 1, hours: 2)),
        ),
      ],
    ),
    Conversation(
      id: 'c_04',
      participantId: 'u_priya',
      participantName: 'Priya Iyer',
      participantAvatar: UsersData.byId('u_priya').avatarUrl,
      isOnline: true,
      productId: 'p_06',
      productName: 'Casio fx-991EX ClassWiz',
      productImage:
          'https://images.unsplash.com/photo-1611125832047-1d7ad1e8e48f?w=400&q=80',
      productPrice: 799,
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'm41',
          senderId: 'u_priya',
          text: 'Hey! I saw your offer on the Keychron keyboard. Is it still up for grabs?',
          timestamp: _now.subtract(const Duration(days: 2, hours: 4)),
        ),
        ChatMessage(
          id: 'm42',
          senderId: UsersData.currentUserId,
          text: 'Yes it is! Feel free to send a purchase request whenever you are ready.',
          timestamp: _now.subtract(const Duration(days: 2, hours: 3)),
        ),
      ],
    ),
    Conversation(
      id: 'c_05',
      participantId: 'u_sneha',
      participantName: 'Sneha Kulkarni',
      participantAvatar: UsersData.byId('u_sneha').avatarUrl,
      isOnline: false,
      productId: 'p_14',
      productName: 'LED Hostel Study Table Lamp',
      productImage:
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=400&q=80',
      productPrice: 349,
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'm51',
          senderId: 'u_sneha',
          text: 'Thanks for reserving the boAt earbuds! Can we meet tomorrow after 4?',
          timestamp: _now.subtract(const Duration(days: 3)),
        ),
      ],
    ),
  ];

  static final List<NotificationItem> initialNotifications = [
    NotificationItem(
      id: 'n_01',
      title: 'New message from Rohan Mehta',
      body: 'Lowest I can go is ₹53,000 since battery health is 93%.',
      type: NotificationType.message,
      createdAt: _now.subtract(const Duration(minutes: 18)),
      isRead: false,
      relatedId: 'c_01',
    ),
    NotificationItem(
      id: 'n_02',
      title: 'Purchase request received',
      body: 'Priya Iyer requested to buy your Keychron K2 Keyboard.',
      type: NotificationType.purchaseRequest,
      createdAt: _now.subtract(const Duration(hours: 2)),
      isRead: false,
      relatedId: 'o_02',
    ),
    NotificationItem(
      id: 'n_03',
      title: 'Price drop on your wishlist',
      body: 'Sony WH-CH720N Headphones dropped from ₹1,699 to ₹1,299!',
      type: NotificationType.priceDrop,
      createdAt: _now.subtract(const Duration(hours: 4)),
      isRead: false,
      relatedId: 'p_07',
    ),
    NotificationItem(
      id: 'n_04',
      title: 'New exchange proposal',
      body: 'Dev Patel offered Nike Running Shoes for your Bluetooth Speaker.',
      type: NotificationType.exchangeRequest,
      createdAt: _now.subtract(const Duration(hours: 6)),
      isRead: false,
      relatedId: 'ex_01',
    ),
    NotificationItem(
      id: 'n_05',
      title: 'Purchase request accepted',
      body: 'Rohan Mehta accepted your request for Clean Code Combo.',
      type: NotificationType.requestAccepted,
      createdAt: _now.subtract(const Duration(days: 1)),
      isRead: true,
      relatedId: 'o_01',
    ),
    NotificationItem(
      id: 'n_06',
      title: 'Rental request received',
      body: 'Ananya Verma wants to rent your Casio fx-991EX for 5 days.',
      type: NotificationType.rentalRequest,
      createdAt: _now.subtract(const Duration(days: 1, hours: 5)),
      isRead: true,
      relatedId: 'r_01',
    ),
    NotificationItem(
      id: 'n_07',
      title: 'New listing in Laptops',
      body: 'HP Pavilion 15 (i5 12th Gen) just listed at ₹38,500.',
      type: NotificationType.newListing,
      createdAt: _now.subtract(const Duration(days: 2)),
      isRead: true,
      relatedId: 'p_02',
    ),
    NotificationItem(
      id: 'n_08',
      title: 'Request declined',
      body: 'Karthik Nair declined the ₹4,000 offer on Hero Sprint Bicycle.',
      type: NotificationType.requestRejected,
      createdAt: _now.subtract(const Duration(days: 2, hours: 9)),
      isRead: true,
    ),
    NotificationItem(
      id: 'n_09',
      title: 'New message from Ananya Verma',
      body: 'Yes! I can give both together for ₹350 flat.',
      type: NotificationType.message,
      createdAt: _now.subtract(const Duration(days: 3)),
      isRead: true,
      relatedId: 'c_02',
    ),
    NotificationItem(
      id: 'n_10',
      title: 'New listing in Hostel Essentials',
      body: 'LED Rechargeable Table Lamp listed near Opal Hostel at ₹349.',
      type: NotificationType.newListing,
      createdAt: _now.subtract(const Duration(days: 4)),
      isRead: true,
      relatedId: 'p_14',
    ),
  ];
}
