import 'package:material_ui/material_ui.dart';

/// Shared spacing, radius, and key constants used across UniMart.
class AppConstants {
  AppConstants._();

  static const String appName = 'UniMart';
  static const String appTagline = 'Your Campus Marketplace';
  static const String defaultCampus = 'AKGEC Campus';
  static const String demoEmail = 'shriyansh@unimart.demo';
  static const String demoPassword = 'demo123';

  // Radii (12–18px per design system)
  static const double radiusSm = 10;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 18;
  static const double radiusPill = 999;

  // Spacing
  static const double padXs = 6;
  static const double padSm = 10;
  static const double padMd = 16;
  static const double padLg = 20;
  static const double padXl = 24;

  // SharedPreferences keys
  static const String prefDarkMode = 'unimart_dark_mode';
  static const String prefWishlist = 'unimart_wishlist_ids';
  static const String prefRecentSearches = 'unimart_recent_searches';
  static const String prefFollowedSellers = 'unimart_followed_sellers';
  static const String prefUserName = 'unimart_user_name';
  static const String prefUserEmail = 'unimart_user_email';
  static const String prefIsLoggedIn = 'unimart_is_logged_in';
  static const String prefUserCollege = 'unimart_user_college';
  static const String prefUserDept = 'unimart_user_dept';
  static const String prefUserSemester = 'unimart_user_semester';
  static const String prefUserPhone = 'unimart_user_phone';
  static const String prefUserBio = 'unimart_user_bio';
  static const String prefVerified = 'unimart_user_verified';
  static const String prefLanguage = 'unimart_language';
  static const String prefNotifPush = 'unimart_notif_push';
  static const String prefNotifDeals = 'unimart_notif_deals';
  static const String prefNotifChat = 'unimart_notif_chat';

  // Subtle shadow preset
  static List<BoxShadow> subtleShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) return const [];
    return [
      BoxShadow(
        color: const Color(0xFF202033).withValues(alpha: 0.045),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ];
  }

  // Fallback sample image URLs for new user listings when picker is cancelled
  static const List<String> sampleUploadImages = [
    'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800&q=80',
    'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=800&q=80',
    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80',
    'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=800&q=80',
    'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=800&q=80',
  ];
}
