import 'product.dart';

enum RentalType {
  rent('Rent'),
  borrow('Borrow');

  final String label;
  const RentalType(this.label);
}

class RentalItem {
  final String id;
  final String name;
  final String description;
  final String categoryName;
  final RentalType type;
  final double pricePerDay;
  final double securityDeposit;
  final String availableDuration;
  final String terms;
  final ProductCondition condition;
  final String imageUrl;
  final String ownerId;
  final String ownerName;
  final String ownerAvatar;
  final String college;
  final double rating;
  final bool isRecommended;

  const RentalItem({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryName,
    required this.type,
    required this.pricePerDay,
    required this.securityDeposit,
    required this.availableDuration,
    required this.terms,
    required this.condition,
    required this.imageUrl,
    required this.ownerId,
    required this.ownerName,
    required this.ownerAvatar,
    required this.college,
    this.rating = 4.8,
    this.isRecommended = false,
  });
}

class RentalBooking {
  final String id;
  final RentalItem item;
  final DateTime startDate;
  final DateTime endDate;
  final int days;
  final double totalAmount;
  final String status;

  const RentalBooking({
    required this.id,
    required this.item,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.totalAmount,
    this.status = 'Requested',
  });

  RentalBooking copyWith({String? status}) {
    return RentalBooking(
      id: id,
      item: item,
      startDate: startDate,
      endDate: endDate,
      days: days,
      totalAmount: totalAmount,
      status: status ?? this.status,
    );
  }
}
