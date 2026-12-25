import 'product.dart';

enum ExchangeStatus {
  open('Open'),
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected');

  final String label;
  const ExchangeStatus(this.label);
}

class ExchangeItem {
  final String id;
  final String name;
  final String description;
  final String categoryName;
  final ProductCondition condition;
  final String imageUrl;
  final String wantedInExchange;
  final String notes;
  final String ownerId;
  final String ownerName;
  final String ownerAvatar;
  final String college;
  final DateTime postedAt;
  final bool isRecommended;
  final ExchangeStatus status;
  final String? offeredProductName;
  final String? offeredProductImage;
  final String? requesterName;

  const ExchangeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryName,
    required this.condition,
    required this.imageUrl,
    required this.wantedInExchange,
    this.notes = '',
    required this.ownerId,
    required this.ownerName,
    required this.ownerAvatar,
    required this.college,
    required this.postedAt,
    this.isRecommended = false,
    this.status = ExchangeStatus.open,
    this.offeredProductName,
    this.offeredProductImage,
    this.requesterName,
  });

  ExchangeItem copyWith({
    ExchangeStatus? status,
    String? offeredProductName,
    String? offeredProductImage,
    String? requesterName,
  }) {
    return ExchangeItem(
      id: id,
      name: name,
      description: description,
      categoryName: categoryName,
      condition: condition,
      imageUrl: imageUrl,
      wantedInExchange: wantedInExchange,
      notes: notes,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerAvatar: ownerAvatar,
      college: college,
      postedAt: postedAt,
      isRecommended: isRecommended,
      status: status ?? this.status,
      offeredProductName: offeredProductName ?? this.offeredProductName,
      offeredProductImage: offeredProductImage ?? this.offeredProductImage,
      requesterName: requesterName ?? this.requesterName,
    );
  }
}
