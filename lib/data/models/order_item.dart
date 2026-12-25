enum OrderStatus {
  requested('Requested'),
  accepted('Accepted'),
  completed('Completed'),
  cancelled('Cancelled');

  final String label;
  const OrderStatus(this.label);
}

class OrderItem {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final String buyerId;
  final String buyerName;
  final String sellerId;
  final String sellerName;
  final DateTime requestDate;
  final OrderStatus status;
  final bool isSale;
  final String? note;

  const OrderItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.buyerId,
    required this.buyerName,
    required this.sellerId,
    required this.sellerName,
    required this.requestDate,
    required this.status,
    required this.isSale,
    this.note,
  });

  OrderItem copyWith({
    OrderStatus? status,
    String? note,
  }) {
    return OrderItem(
      id: id,
      productId: productId,
      productName: productName,
      productImage: productImage,
      price: price,
      buyerId: buyerId,
      buyerName: buyerName,
      sellerId: sellerId,
      sellerName: sellerName,
      requestDate: requestDate,
      status: status ?? this.status,
      isSale: isSale,
      note: note ?? this.note,
    );
  }
}
