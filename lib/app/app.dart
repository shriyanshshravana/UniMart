import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../data/dummy_data/categories_data.dart';
import '../data/dummy_data/users_data.dart';
import '../data/models/category_item.dart';
import '../data/models/filter_criteria.dart';
import '../data/models/product.dart';
import '../data/state/app_providers.dart';
import '../features/auth/demo_account_selection_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/admin/admin_dashboard_screen.dart';
import '../features/ai_features/ai_features_screen.dart';
import '../features/categories/categories_screen.dart';
import '../features/categories/category_products_screen.dart';
import '../features/chat/individual_chat_screen.dart';
import '../features/dashboard/my_dashboard_screen.dart';
import '../features/exchange/create_exchange_screen.dart';
import '../features/exchange/exchange_dashboard_screen.dart';
import '../features/exchange/exchange_request_screen.dart';
import '../features/home/campus_deals_screen.dart';
import '../features/home/splash_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/orders/my_orders_screen.dart';
import '../features/orders/order_details_screen.dart';
import '../features/orders/payment_demo_screen.dart';
import '../features/orders/purchase_confirmation_screen.dart';
import '../features/products/my_listings_screen.dart';
import '../features/products/product_details_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/seller_profile_screen.dart';
import '../features/rentals/rent_dashboard_screen.dart';
import '../features/rentals/rental_booking_screen.dart';
import '../features/rentals/rental_details_screen.dart';
import '../features/reviews/reviews_screen.dart';
import '../features/reviews/write_review_screen.dart';
import '../features/search/advanced_filters_screen.dart';
import '../features/search/smart_search_screen.dart';
import '../features/sell/edit_product_screen.dart';
import '../features/sell/sell_product_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/verification/student_verification_screen.dart';
import '../features/wishlist/wishlist_screen.dart';
import '../shared/navigation/main_shell.dart';
import 'routes.dart';
import 'theme/app_theme.dart';

class UniMartApp extends ConsumerWidget {
  const UniMartApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    final isDark = themeMode == ThemeMode.dark;
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: _onGenerateRoute,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.register => const RegisterScreen(),
      AppRoutes.forgotPassword => const ForgotPasswordScreen(),
      AppRoutes.demoAccounts => const DemoAccountSelectionScreen(),
      AppRoutes.mainShell => const MainShell(),
      AppRoutes.categories => const CategoriesScreen(),
      AppRoutes.categoryProducts => CategoryProductsScreen(
          category: args is CategoryItem ? args : CategoriesData.all.first,
        ),
      AppRoutes.productDetails => ProductDetailsScreen(
          productId: args is String ? args : 'p_01',
        ),
      AppRoutes.sellProduct => const SellProductScreen(showBackButton: true),
      AppRoutes.editProduct => EditProductScreen(
          product: args as Product,
        ),
      AppRoutes.myListings => const MyListingsScreen(),
      AppRoutes.smartSearch => SmartSearchScreen(
          initialFilter: args is FilterCriteria ? args : null,
        ),
      AppRoutes.advancedFilters => AdvancedFiltersScreen(
          initial: args is FilterCriteria ? args : null,
        ),
      AppRoutes.wishlist => const WishlistScreen(),
      AppRoutes.campusDeals => const CampusDealsScreen(),
      AppRoutes.sellerProfile => SellerProfileScreen(
          sellerId: args is String ? args : 'u_rohan',
        ),
      AppRoutes.chatDetail => IndividualChatScreen(
          conversationId: args is String ? args : 'c_01',
        ),
      AppRoutes.exchangeDashboard => const ExchangeDashboardScreen(),
      AppRoutes.createExchange => const CreateExchangeScreen(),
      AppRoutes.exchangeRequest => ExchangeRequestScreen(
          exchangeId: args is String ? args : 'ex_01',
        ),
      AppRoutes.rentDashboard => const RentDashboardScreen(),
      AppRoutes.rentalDetails => RentalDetailsScreen(
          rentalId: args is String ? args : 'r_01',
        ),
      AppRoutes.rentalBooking => RentalBookingScreen(
          rentalId: args is String ? args : 'r_01',
        ),
      AppRoutes.myOrders => const MyOrdersScreen(),
      AppRoutes.orderDetails => OrderDetailsScreen(
          orderId: args is String ? args : 'o_01',
        ),
      AppRoutes.purchaseConfirmation => PurchaseConfirmationScreen(
          product: args as Product,
        ),
      AppRoutes.paymentDemo => PaymentDemoScreen(
          orderId: args is String ? args : 'o_01',
        ),
      AppRoutes.reviews => ReviewsScreen(
          targetUserId: args is String ? args : UsersData.currentUserId,
        ),
      AppRoutes.writeReview => WriteReviewScreen(
          targetUserId: args is String ? args : 'u_rohan',
        ),
      AppRoutes.notifications => const NotificationsScreen(),
      AppRoutes.myDashboard => const MyDashboardScreen(),
      AppRoutes.editProfile => const EditProfileScreen(),
      AppRoutes.studentVerification => const StudentVerificationScreen(),
      AppRoutes.adminDashboard => const AdminDashboardScreen(),
      AppRoutes.aiFeatures => const AiFeaturesScreen(),
      AppRoutes.settings => const SettingsScreen(),
      _ => const MainShell(),
    };

    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
