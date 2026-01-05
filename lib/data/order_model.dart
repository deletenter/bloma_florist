enum OrderStatus { pending, preparing, delivered, cancelled }

class OrderModel {
  final String orderId;
  final String customerName;
  final List<String> items; // Names of bouquets
  final double totalAmount;
  OrderStatus status; // This is what the merchant will update

  OrderModel({
    required this.orderId,
    required this.customerName,
    required this.items,
    required this.totalAmount,
    this.status = OrderStatus.pending,
  });
}