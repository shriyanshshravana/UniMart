import '../models/order_item.dart';
import '../models/review_item.dart';
import 'users_data.dart';

class OrdersReviewsData {
  OrdersReviewsData._();

  static final DateTime _now = DateTime.now();

  static final List<OrderItem> initialOrders = [
    OrderItem(
      id: 'o_01',
      productId: 'p_15',
      productName: 'Clean Code & System Design Book Combo',
      productImage:
          'https://images.unsplash.com/photo-1516979187457-637abb4f9353?w=400&q=80',
      price: 599,
      buyerId: UsersData.currentUserId,
      buyerName: 'Shriyansh',
      sellerId: 'u_rohan',
      sellerName: 'Rohan Mehta',
      requestDate: _now.subtract(const Duration(days: 1)),
      status: OrderStatus.accepted,
      isSale: false,
      note: 'Meet near Central Library at 5 PM.',
    ),
    OrderItem(
      id: 'o_02',
      productId: 'p_12',
      productName: 'Keychron K2 Wireless Mechanical Keyboard',
      productImage:
          'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=400&q=80',
      price: 3999,
      buyerId: 'u_priya',
      buyerName: 'Priya Iyer',
      sellerId: UsersData.currentUserId,
      sellerName: 'Shriyansh',
      requestDate: _now.subtract(const Duration(hours: 2)),
      status: OrderStatus.requested,
      isSale: true,
      note: 'Can pick up from Garnet Hostel lobby today.',
    ),
    OrderItem(
      id: 'o_03',
      productId: 'p_07',
      productName: 'Sony WH-CH720N Wireless Headphones',
      productImage:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&q=80',
      price: 1299,
      buyerId: UsersData.currentUserId,
      buyerName: 'Shriyansh',
      sellerId: 'u_rohan',
      sellerName: 'Rohan Mehta',
      requestDate: _now.subtract(const Duration(hours: 7)),
      status: OrderStatus.requested,
      isSale: false,
      note: 'Would like to test ANC before finalizing.',
    ),
    OrderItem(
      id: 'o_04',
      productId: 'p_26',
      productName: 'Python Crash Course (2nd Edition)',
      productImage:
          'https://images.unsplash.com/photo-1515879218367-8466d910aaa4?w=400&q=80',
      price: 349,
      buyerId: 'u_dev',
      buyerName: 'Dev Patel',
      sellerId: UsersData.currentUserId,
      sellerName: 'Shriyansh',
      requestDate: _now.subtract(const Duration(days: 9)),
      status: OrderStatus.completed,
      isSale: true,
      note: 'Handed over near Mega Mess.',
    ),
    OrderItem(
      id: 'o_05',
      productId: 'p_04',
      productName: 'Complete Engineering Physics Notes',
      productImage:
          'https://images.unsplash.com/photo-1456735190827-d1262f71b8a3?w=400&q=80',
      price: 149,
      buyerId: UsersData.currentUserId,
      buyerName: 'Shriyansh',
      sellerId: 'u_ananya',
      sellerName: 'Ananya Verma',
      requestDate: _now.subtract(const Duration(days: 14)),
      status: OrderStatus.completed,
      isSale: false,
      note: 'Super neat notes, thank you!',
    ),
  ];

  static final List<ReviewItem> initialReviews = [
    ReviewItem(
      id: 'rev_01',
      targetUserId: 'u_rohan',
      reviewerName: 'Ananya Verma',
      reviewerDept: 'CSE · 4th Sem',
      reviewerAvatar: UsersData.byId('u_ananya').avatarUrl,
      rating: 5.0,
      comment:
          'Super genuine seller! The gadget was exactly as described with original packaging and bill. Smooth campus handover.',
      createdAt: _now.subtract(const Duration(days: 3)),
    ),
    ReviewItem(
      id: 'rev_02',
      targetUserId: 'u_rohan',
      reviewerName: 'Dev Patel',
      reviewerDept: 'Civil · 3rd Sem',
      reviewerAvatar: UsersData.byId('u_dev').avatarUrl,
      rating: 5.0,
      comment: 'Fast replies and very fair negotiation. Would definitely buy from Rohan again.',
      createdAt: _now.subtract(const Duration(days: 8)),
    ),
    ReviewItem(
      id: 'rev_03',
      targetUserId: UsersData.currentUserId,
      reviewerName: 'Priya Iyer',
      reviewerDept: 'EEE · 5th Sem',
      reviewerAvatar: UsersData.byId('u_priya').avatarUrl,
      rating: 5.0,
      comment: 'Books were spotless and handed over right on time outside Orion.',
      createdAt: _now.subtract(const Duration(days: 5)),
    ),
    ReviewItem(
      id: 'rev_04',
      targetUserId: UsersData.currentUserId,
      reviewerName: 'Karthik Nair',
      reviewerDept: 'Mech · 7th Sem',
      reviewerAvatar: UsersData.byId('u_karthik').avatarUrl,
      rating: 4.5,
      comment: 'Friendly and trustworthy student seller. Fair pricing!',
      createdAt: _now.subtract(const Duration(days: 12)),
    ),
    ReviewItem(
      id: 'rev_05',
      targetUserId: 'u_ananya',
      reviewerName: 'Sneha Kulkarni',
      reviewerDept: 'Chem · 6th Sem',
      reviewerAvatar: UsersData.byId('u_sneha').avatarUrl,
      rating: 5.0,
      comment: 'Her topper notes literally saved my Physics mid-sem. Cleanest handwriting ever!',
      createdAt: _now.subtract(const Duration(days: 6)),
    ),
  ];

  static final List<Map<String, String>> reportedListings = [
    {
      'id': 'rep_01',
      'title': 'Used Gaming Headset (No Mic)',
      'reason': 'Misleading product condition',
      'reporter': 'Dev Patel',
      'status': 'Pending Review',
    },
    {
      'id': 'rep_02',
      'title': 'Semester Exam PDF Pack',
      'reason': 'Copyright / Unauthorized material',
      'reporter': 'Ananya Verma',
      'status': 'Under Investigation',
    },
    {
      'id': 'rep_03',
      'title': 'Electric Room Heater',
      'reason': 'Prohibited hostel appliance',
      'reporter': 'Warden Office Demo',
      'status': 'Action Needed',
    },
  ];

  static final List<Map<String, String>> complaints = [
    {
      'id': 'cmp_01',
      'user': 'Sneha Kulkarni',
      'subject': 'Buyer did not show up at meetup point',
      'date': '2 days ago',
      'status': 'Open',
    },
    {
      'id': 'cmp_02',
      'user': 'Karthik Nair',
      'subject': 'Incorrect category auto-tag on listing',
      'date': '4 days ago',
      'status': 'Resolved',
    },
    {
      'id': 'cmp_03',
      'user': 'Priya Iyer',
      'subject': 'Duplicate listing spam in Calculators',
      'date': '5 days ago',
      'status': 'Open',
    },
  ];
}
