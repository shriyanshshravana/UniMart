import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/conversation.dart';
import '../models/exchange_item.dart';
import '../models/notification_item.dart';
import '../models/order_item.dart';
import '../models/product.dart';
import '../models/rental_item.dart';
import '../models/review_item.dart';
import '../models/user_profile.dart';
import 'market_notifiers.dart';

export 'market_notifiers.dart' show sharedPrefsProvider, SettingsState, AuthState;

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

final bottomNavIndexProvider =
    NotifierProvider<BottomNavNotifier, int>(BottomNavNotifier.new);

final productsProvider =
    NotifierProvider<ProductsNotifier, List<Product>>(ProductsNotifier.new);

final wishlistProvider =
    NotifierProvider<WishlistNotifier, Set<String>>(WishlistNotifier.new);

final recentSearchesProvider =
    NotifierProvider<RecentSearchesNotifier, List<String>>(
        RecentSearchesNotifier.new);

final followedSellersProvider =
    NotifierProvider<FollowedSellersNotifier, Set<String>>(
        FollowedSellersNotifier.new);

final currentUserProvider =
    NotifierProvider<CurrentUserNotifier, UserProfile>(CurrentUserNotifier.new);

final conversationsProvider =
    NotifierProvider<ConversationsNotifier, List<Conversation>>(
        ConversationsNotifier.new);

final exchangesProvider =
    NotifierProvider<ExchangesNotifier, List<ExchangeItem>>(
        ExchangesNotifier.new);

final rentalsProvider =
    NotifierProvider<RentalsNotifier, List<RentalItem>>(RentalsNotifier.new);

final rentalBookingsProvider =
    NotifierProvider<RentalBookingsNotifier, List<RentalBooking>>(
        RentalBookingsNotifier.new);

final ordersProvider =
    NotifierProvider<OrdersNotifier, List<OrderItem>>(OrdersNotifier.new);

final reviewsProvider =
    NotifierProvider<ReviewsNotifier, List<ReviewItem>>(ReviewsNotifier.new);

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<NotificationItem>>(
        NotificationsNotifier.new);

final settingsProvider =
    NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

final adminUsersProvider =
    NotifierProvider<AdminUsersNotifier, List<UserProfile>>(
        AdminUsersNotifier.new);

// Computed helper providers
final unreadNotificationsCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.isRead).length;
});

final unreadChatsCountProvider = Provider<int>((ref) {
  return ref
      .watch(conversationsProvider)
      .fold<int>(0, (sum, c) => sum + c.unreadCount);
});
