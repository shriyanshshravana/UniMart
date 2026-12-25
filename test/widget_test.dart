import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unimart/app/app.dart';
import 'package:unimart/app/theme/app_theme.dart';
import 'package:unimart/data/dummy_data/products_data.dart';
import 'package:unimart/data/dummy_data/users_data.dart';
import 'package:unimart/data/models/filter_criteria.dart';
import 'package:unimart/data/models/order_item.dart';
import 'package:unimart/data/models/product.dart';
import 'package:unimart/data/state/app_providers.dart';
import 'package:unimart/features/sell/sell_product_screen.dart';
import 'package:unimart/features/wishlist/wishlist_screen.dart';
import 'package:unimart/shared/navigation/main_shell.dart';
import 'package:unimart/shared/widgets/profile_avatar.dart';

void main() {
  testWidgets('TEST 1 & 2: Login -> Home shows Shriyansh (no Jaiswal) & AKGEC',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: UniMartApp()));

    expect(find.text('UniMart'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back!'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Shriyansh!'), findsOneWidget);
    expect(find.text('AKGEC Campus'), findsOneWidget);
    expect(find.textContaining('Jaiswal'), findsNothing);
    expect(find.textContaining('Avinash'), findsNothing);
  });

  testWidgets('TEST 3 & 12: Home, Explore & Wishlist overflow-free on 360px phone',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(authProvider.notifier).loginAsDemo('shriyansh@unimart.demo');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const MainShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Popular Categories'), findsOneWidget);

    await tester.tap(find.text('Sell'));
    await tester.pumpAndSettle();
    expect(find.text('Sell an Item'), findsOneWidget);

    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.text('Messages'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Shriyansh'), findsOneWidget);
    expect(find.textContaining('Jaiswal'), findsNothing);
  });

  testWidgets('TEST 4 & 5: Wishlist renders on 320px & removes immediately',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const WishlistScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final initialCount = container.read(wishlistProvider).length;
    expect(find.text('Wishlist ($initialCount)'), findsOneWidget);

    // Tap first heart icon to remove
    await tester.tap(find.byIcon(Icons.favorite_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Wishlist (${initialCount - 1})'), findsOneWidget);
  });

  test('TEST 6 & 9: UserAvatar extracts initials cleanly & no photo URLs exist',
      () {
    expect(UserAvatar.extractInitial('Shriyansh'), 'S');
    expect(UserAvatar.extractInitial('Riya Sharma'), 'R');
    expect(UserAvatar.extractInitial('  aman kumar'), 'A');
    expect(UserAvatar.extractInitial(''), '?');
    expect(UserAvatar.extractInitial('   '), '?');
    expect(UserAvatar.extractInitial(null), '?');

    for (final u in UsersData.sellers) {
      expect(u.avatarUrl, isEmpty);
    }
    expect(UsersData.currentUser.name, 'Shriyansh');
    expect(UsersData.currentUser.college, 'AKGEC');
  });

  testWidgets(
      'TEST 7 & 8: Chat sends exact auto-reply once per message, ignores empty',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final convNotifier = container.read(conversationsProvider.notifier);
    final initialCount = container
        .read(conversationsProvider)
        .firstWhere((c) => c.id == 'c_01')
        .messages
        .length;

    // Empty message must be ignored
    convNotifier.sendMessage('c_01', '   ');
    expect(
      container
          .read(conversationsProvider)
          .firstWhere((c) => c.id == 'c_01')
          .messages
          .length,
      initialCount,
    );

    // Two consecutive messages
    convNotifier.sendMessage('c_01', 'Is this product available?');
    convNotifier.sendMessage('c_01', 'Can you reduce the price?');

    // Immediately after sending, 2 outgoing messages added (no reply yet)
    expect(
      container
          .read(conversationsProvider)
          .firstWhere((c) => c.id == 'c_01')
          .messages
          .length,
      initialCount + 2,
    );

    // After 1.1 seconds, exactly 2 auto replies appear with exact text
    await tester.pump(const Duration(milliseconds: 1150));
    final msgs = container
        .read(conversationsProvider)
        .firstWhere((c) => c.id == 'c_01')
        .messages;
    expect(msgs.length, initialCount + 4);

    final autoReplies = msgs
        .where((m) => m.text == 'Thanks for purchasing this product')
        .toList();
    expect(autoReplies.length, 2);
    for (final r in autoReplies) {
      expect(r.senderId, 'u_rohan'); // incoming seller message (left side)
    }
  });

  test('Product CRUD, filter math, orders & dark mode work cleanly', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Product CRUD
    final p = Product(
      id: 'p_t1',
      name: 'Mini Drafter',
      description: 'Precision drafter for EG lab.',
      price: 399,
      originalPrice: 900,
      categoryId: 'stationery',
      categoryName: 'Stationery',
      condition: ProductCondition.likeNew,
      availability: ProductAvailability.available,
      imageUrls: const [],
      sellerId: UsersData.currentUserId,
      sellerName: 'Shriyansh',
      college: 'AKGEC',
      postedAt: DateTime.now(),
    );
    container.read(productsProvider.notifier).addProduct(p);
    container
        .read(productsProvider.notifier)
        .updateAvailability('p_t1', ProductAvailability.sold);
    expect(
      container
          .read(productsProvider)
          .firstWhere((x) => x.id == 'p_t1')
          .availability,
      ProductAvailability.sold,
    );
    container.read(productsProvider.notifier).deleteProduct('p_t1');

    // Filter sorting
    final sorted = const FilterCriteria(sortBy: SortOption.priceLowHigh)
        .apply(ProductsData.initialProducts);
    expect(sorted.first.price <= sorted.last.price, true);

    // Order state transition
    container.read(ordersProvider.notifier).addOrder(
          OrderItem(
            id: 'o_t1',
            productId: 'p_03',
            productName: 'Engineering Maths',
            productImage: '',
            price: 249,
            buyerId: UsersData.currentUserId,
            buyerName: 'Shriyansh',
            sellerId: 'u_ananya',
            sellerName: 'Ananya Verma',
            requestDate: DateTime.now(),
            status: OrderStatus.requested,
            isSale: false,
          ),
        );
    container
        .read(ordersProvider.notifier)
        .updateStatus('o_t1', OrderStatus.completed);
    expect(
      container
          .read(ordersProvider)
          .firstWhere((o) => o.id == 'o_t1')
          .status,
      OrderStatus.completed,
    );

    // Dark mode toggle & Auth logout
    container.read(themeModeProvider.notifier).setDark(true);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    container.read(authProvider.notifier).loginAsDemo('shriyansh@unimart.demo');
    expect(container.read(authProvider).isLoggedIn, true);
    container.read(authProvider.notifier).logout();
    expect(container.read(authProvider).isLoggedIn, false);
  });

  testWidgets('SAFEAREA: 3-button nav bar, notch & open keyboard cause 0 overflow',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Simulate phone with 44dp notch top + 48dp 3-button nav bottom
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 740),
              padding: EdgeInsets.only(top: 44, bottom: 48),
              viewPadding: EdgeInsets.only(top: 44, bottom: 48),
            ),
            child: MainShell(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hello, Shriyansh!'), findsOneWidget);

    // Simulate Sell Product form with 280dp soft keyboard open
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 740),
              padding: EdgeInsets.only(top: 44),
              viewPadding: EdgeInsets.only(top: 44, bottom: 48),
              viewInsets: EdgeInsets.only(bottom: 280),
            ),
            child: SellProductScreen(showBackButton: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sell an Item'), findsOneWidget);
  });
}
