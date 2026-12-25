import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../dummy_data/chat_data.dart';
import '../dummy_data/exchange_rental_data.dart';
import '../dummy_data/orders_reviews_data.dart';
import '../dummy_data/products_data.dart';
import '../dummy_data/users_data.dart';
import '../models/conversation.dart';
import '../models/exchange_item.dart';
import '../models/notification_item.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import '../models/rental_item.dart';
import '../models/review_item.dart';
import '../models/user_profile.dart';

final sharedPrefsProvider = Provider<SharedPreferences?>((ref) => null);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final isDark = prefs?.getBool(AppConstants.prefDarkMode) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    ref
        .read(sharedPrefsProvider)
        ?.setBool(AppConstants.prefDarkMode, state == ThemeMode.dark);
  }

  void setDark(bool isDark) {
    state = isDark ? ThemeMode.dark : ThemeMode.light;
    ref.read(sharedPrefsProvider)?.setBool(AppConstants.prefDarkMode, isDark);
  }
}

class BottomNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

class AuthState {
  final bool isLoggedIn;
  final String email;

  const AuthState({this.isLoggedIn = false, this.email = ''});
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final loggedIn = prefs?.getBool(AppConstants.prefIsLoggedIn) ?? false;
    final email = prefs?.getString(AppConstants.prefUserEmail) ?? '';
    return AuthState(isLoggedIn: loggedIn, email: email);
  }

  bool login(String email, String password) {
    final cleanEmail = email.trim().toLowerCase();
    final cleanPass = password.trim();
    if (cleanEmail == AppConstants.demoEmail &&
        cleanPass == AppConstants.demoPassword) {
      state = AuthState(isLoggedIn: true, email: cleanEmail);
      final prefs = ref.read(sharedPrefsProvider);
      prefs?.setBool(AppConstants.prefIsLoggedIn, true);
      prefs?.setString(AppConstants.prefUserEmail, cleanEmail);
      return true;
    }
    return false;
  }

  void loginAsDemo(String email) {
    state = AuthState(isLoggedIn: true, email: email.trim());
    final prefs = ref.read(sharedPrefsProvider);
    prefs?.setBool(AppConstants.prefIsLoggedIn, true);
    prefs?.setString(AppConstants.prefUserEmail, email.trim());
  }

  void logout() {
    state = const AuthState(isLoggedIn: false, email: '');
    final prefs = ref.read(sharedPrefsProvider);
    prefs?.setBool(AppConstants.prefIsLoggedIn, false);
  }
}

class ProductsNotifier extends Notifier<List<Product>> {
  @override
  List<Product> build() => List<Product>.from(ProductsData.initialProducts);

  void addProduct(Product product) {
    state = [product, ...state];
  }

  void updateProduct(Product updated) {
    state = [
      for (final p in state)
        if (p.id == updated.id) updated else p,
    ];
  }

  void deleteProduct(String id) {
    state = state.where((p) => p.id != id).toList();
  }

  void updateAvailability(String id, ProductAvailability availability) {
    state = [
      for (final p in state)
        if (p.id == id) p.copyWith(availability: availability) else p,
    ];
  }
}

class WishlistNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final saved = prefs?.getStringList(AppConstants.prefWishlist);
    if (saved != null) return saved.toSet();
    return {'p_01', 'p_06', 'p_07'};
  }

  void toggle(String productId) {
    final next = Set<String>.from(state);
    if (!next.add(productId)) next.remove(productId);
    state = next;
    ref
        .read(sharedPrefsProvider)
        ?.setStringList(AppConstants.prefWishlist, next.toList());
  }

  void remove(String productId) {
    final next = Set<String>.from(state)..remove(productId);
    state = next;
    ref
        .read(sharedPrefsProvider)
        ?.setStringList(AppConstants.prefWishlist, next.toList());
  }
}

class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final saved = prefs?.getStringList(AppConstants.prefRecentSearches);
    if (saved != null) return saved;
    return [
      'MacBook Air',
      'Casio fx-991EX',
      'Engineering Maths',
      'Headphones',
      'Cycle',
    ];
  }

  void add(String query) {
    final clean = query.trim();
    if (clean.isEmpty) return;
    final next = [
      clean,
      ...state.where((e) => e.toLowerCase() != clean.toLowerCase()),
    ].take(8).toList();
    state = next;
    ref
        .read(sharedPrefsProvider)
        ?.setStringList(AppConstants.prefRecentSearches, next);
  }

  void remove(String query) {
    final next = state.where((e) => e != query).toList();
    state = next;
    ref
        .read(sharedPrefsProvider)
        ?.setStringList(AppConstants.prefRecentSearches, next);
  }

  void clear() {
    state = [];
    ref.read(sharedPrefsProvider)?.setStringList(AppConstants.prefRecentSearches, []);
  }
}

class FollowedSellersNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final saved = prefs?.getStringList(AppConstants.prefFollowedSellers);
    return saved?.toSet() ?? {'u_rohan', 'u_ananya'};
  }

  void toggle(String sellerId) {
    final next = Set<String>.from(state);
    if (!next.add(sellerId)) next.remove(sellerId);
    state = next;
    ref
        .read(sharedPrefsProvider)
        ?.setStringList(AppConstants.prefFollowedSellers, next.toList());
  }
}

class CurrentUserNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final base = UsersData.currentUser;
    if (prefs == null) return base;
    var savedName = prefs.getString(AppConstants.prefUserName) ?? base.name;
    if (savedName.toLowerCase().contains('avinash') ||
        savedName.toLowerCase().contains('jaiswal')) {
      savedName = base.name;
      prefs.setString(AppConstants.prefUserName, savedName);
    }
    var savedCollege =
        prefs.getString(AppConstants.prefUserCollege) ?? base.college;
    if (savedCollege == 'NIT Trichy') {
      savedCollege = base.college;
      prefs.setString(AppConstants.prefUserCollege, savedCollege);
    }
    return base.copyWith(
      name: savedName,
      email: prefs.getString(AppConstants.prefUserEmail) ?? base.email,
      college: savedCollege,
      department: prefs.getString(AppConstants.prefUserDept) ?? base.department,
      semester: prefs.getString(AppConstants.prefUserSemester) ?? base.semester,
      phone: prefs.getString(AppConstants.prefUserPhone) ?? base.phone,
      bio: prefs.getString(AppConstants.prefUserBio) ?? base.bio,
      isVerified: prefs.getBool(AppConstants.prefVerified) ?? base.isVerified,
    );
  }

  void updateProfile({
    String? name,
    String? email,
    String? college,
    String? department,
    String? semester,
    String? phone,
    String? bio,
    String? avatarUrl,
  }) {
    state = state.copyWith(
      name: name,
      email: email,
      college: college,
      department: department,
      semester: semester,
      phone: phone,
      bio: bio,
      avatarUrl: avatarUrl,
    );
    final prefs = ref.read(sharedPrefsProvider);
    if (prefs != null) {
      prefs.setString(AppConstants.prefUserName, state.name);
      prefs.setString(AppConstants.prefUserEmail, state.email);
      prefs.setString(AppConstants.prefUserCollege, state.college);
      prefs.setString(AppConstants.prefUserDept, state.department);
      prefs.setString(AppConstants.prefUserSemester, state.semester);
      prefs.setString(AppConstants.prefUserPhone, state.phone);
      prefs.setString(AppConstants.prefUserBio, state.bio);
    }
  }

  void setVerified(bool verified) {
    state = state.copyWith(isVerified: verified);
    ref.read(sharedPrefsProvider)?.setBool(AppConstants.prefVerified, verified);
  }
}

class ConversationsNotifier extends Notifier<List<Conversation>> {
  static const String autoReplyText = 'Thanks for purchasing this product';
  final Set<Timer> _replyTimers = {};
  int _msgSeq = 0;

  @override
  List<Conversation> build() {
    ref.onDispose(() {
      for (final t in _replyTimers) {
        t.cancel();
      }
      _replyTimers.clear();
    });
    return List<Conversation>.from(ChatData.initialConversations);
  }

  Conversation ensureConversation({
    required UserProfile participant,
    required Product product,
  }) {
    final existing = state.where(
      (c) =>
          c.participantId == participant.id && c.productId == product.id,
    );
    if (existing.isNotEmpty) return existing.first;

    final created = Conversation(
      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
      participantId: participant.id,
      participantName: participant.name,
      participantAvatar: participant.avatarUrl,
      isOnline: participant.isOnline,
      productId: product.id,
      productName: product.name,
      productImage: product.primaryImage,
      productPrice: product.price,
      unreadCount: 0,
      messages: [
        ChatMessage(
          id: 'm_init_${DateTime.now().millisecondsSinceEpoch}',
          senderId: UsersData.currentUserId,
          text: 'Hi ${participant.name.split(' ').first}, is "${product.name}" still available?',
          timestamp: DateTime.now(),
        ),
      ],
    );
    state = [created, ...state];
    return created;
  }

  void sendMessage(
    String conversationId,
    String text, {
    bool isOffer = false,
    double? offerAmount,
    String? attachmentLabel,
    bool scheduleAutoReply = true,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty && attachmentLabel == null) return;

    final targetIndex = state.indexWhere((c) => c.id == conversationId);
    if (targetIndex == -1) return;
    final participantId = state[targetIndex].participantId;

    final msgId = 'm_${DateTime.now().microsecondsSinceEpoch}_${++_msgSeq}';
    final msg = ChatMessage(
      id: msgId,
      senderId: UsersData.currentUserId,
      text: trimmed,
      timestamp: DateTime.now(),
      isOffer: isOffer,
      offerAmount: offerAmount,
      attachmentLabel: attachmentLabel,
    );
    state = [
      for (final c in state)
        if (c.id == conversationId)
          c.copyWith(messages: [...c.messages, msg])
        else
          c,
    ];

    if (scheduleAutoReply) {
      late final Timer timer;
      timer = Timer(const Duration(seconds: 1), () {
        _replyTimers.remove(timer);
        if (!ref.mounted) return;
        final exists = state.any((c) => c.id == conversationId);
        if (!exists) return;
        final reply = ChatMessage(
          id: 'r_${msgId}_auto',
          senderId: participantId,
          text: autoReplyText,
          timestamp: DateTime.now(),
        );
        state = [
          for (final c in state)
            if (c.id == conversationId)
              c.copyWith(messages: [...c.messages, reply])
            else
              c,
        ];
      });
      _replyTimers.add(timer);
    }
  }

  void markRead(String conversationId) {
    state = [
      for (final c in state)
        if (c.id == conversationId && c.unreadCount > 0)
          c.copyWith(unreadCount: 0)
        else
          c,
    ];
  }
}

class ExchangesNotifier extends Notifier<List<ExchangeItem>> {
  @override
  List<ExchangeItem> build() =>
      List<ExchangeItem>.from(ExchangeRentalData.initialExchanges);

  void addExchange(ExchangeItem item) {
    state = [item, ...state];
  }

  void updateStatus(String id, ExchangeStatus status) {
    state = [
      for (final e in state)
        if (e.id == id) e.copyWith(status: status) else e,
    ];
  }
}

class RentalsNotifier extends Notifier<List<RentalItem>> {
  @override
  List<RentalItem> build() =>
      List<RentalItem>.from(ExchangeRentalData.initialRentals);
}

class RentalBookingsNotifier extends Notifier<List<RentalBooking>> {
  @override
  List<RentalBooking> build() => [];

  void addBooking(RentalBooking booking) {
    state = [booking, ...state];
  }

  void updateStatus(String id, String status) {
    state = [
      for (final b in state)
        if (b.id == id) b.copyWith(status: status) else b,
    ];
  }
}

class OrdersNotifier extends Notifier<List<OrderItem>> {
  @override
  List<OrderItem> build() =>
      List<OrderItem>.from(OrdersReviewsData.initialOrders);

  void addOrder(OrderItem order) {
    state = [order, ...state];
  }

  void updateStatus(String id, OrderStatus status) {
    state = [
      for (final o in state)
        if (o.id == id) o.copyWith(status: status) else o,
    ];
  }
}

class ReviewsNotifier extends Notifier<List<ReviewItem>> {
  @override
  List<ReviewItem> build() =>
      List<ReviewItem>.from(OrdersReviewsData.initialReviews);

  void addReview(ReviewItem review) {
    state = [review, ...state];
  }
}

class NotificationsNotifier extends Notifier<List<NotificationItem>> {
  @override
  List<NotificationItem> build() =>
      List<NotificationItem>.from(ChatData.initialNotifications);

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

class SettingsState {
  final bool pushEnabled;
  final bool dealsEnabled;
  final bool chatEnabled;
  final bool showPhone;
  final bool showOnline;
  final String language;

  const SettingsState({
    this.pushEnabled = true,
    this.dealsEnabled = true,
    this.chatEnabled = true,
    this.showPhone = false,
    this.showOnline = true,
    this.language = 'English',
  });

  SettingsState copyWith({
    bool? pushEnabled,
    bool? dealsEnabled,
    bool? chatEnabled,
    bool? showPhone,
    bool? showOnline,
    String? language,
  }) {
    return SettingsState(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      dealsEnabled: dealsEnabled ?? this.dealsEnabled,
      chatEnabled: chatEnabled ?? this.chatEnabled,
      showPhone: showPhone ?? this.showPhone,
      showOnline: showOnline ?? this.showOnline,
      language: language ?? this.language,
    );
  }
}

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    final prefs = ref.watch(sharedPrefsProvider);
    return SettingsState(
      pushEnabled: prefs?.getBool(AppConstants.prefNotifPush) ?? true,
      dealsEnabled: prefs?.getBool(AppConstants.prefNotifDeals) ?? true,
      chatEnabled: prefs?.getBool(AppConstants.prefNotifChat) ?? true,
      language: prefs?.getString(AppConstants.prefLanguage) ?? 'English',
    );
  }

  void togglePush(bool v) {
    state = state.copyWith(pushEnabled: v);
    ref.read(sharedPrefsProvider)?.setBool(AppConstants.prefNotifPush, v);
  }

  void toggleDeals(bool v) {
    state = state.copyWith(dealsEnabled: v);
    ref.read(sharedPrefsProvider)?.setBool(AppConstants.prefNotifDeals, v);
  }

  void toggleChat(bool v) {
    state = state.copyWith(chatEnabled: v);
    ref.read(sharedPrefsProvider)?.setBool(AppConstants.prefNotifChat, v);
  }

  void toggleShowPhone(bool v) => state = state.copyWith(showPhone: v);
  void toggleShowOnline(bool v) => state = state.copyWith(showOnline: v);

  void setLanguage(String lang) {
    state = state.copyWith(language: lang);
    ref.read(sharedPrefsProvider)?.setString(AppConstants.prefLanguage, lang);
  }
}

class AdminUsersNotifier extends Notifier<List<UserProfile>> {
  @override
  List<UserProfile> build() => List<UserProfile>.from(UsersData.sellers);

  void toggleSuspend(String userId) {
    state = [
      for (final u in state)
        if (u.id == userId) u.copyWith(isSuspended: !u.isSuspended) else u,
    ];
  }

  void toggleVerify(String userId) {
    state = [
      for (final u in state)
        if (u.id == userId) u.copyWith(isVerified: !u.isVerified) else u,
    ];
  }
}
