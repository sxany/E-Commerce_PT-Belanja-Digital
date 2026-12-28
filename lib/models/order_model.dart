import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String productId;
  final String sellerId;
  final String sellerName;
  final String title;
  final int price;
  final String imageBase64;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.sellerId,
    required this.sellerName,
    required this.title,
    required this.price,
    required this.imageBase64,
    required this.quantity,
  });

  int get subtotal => price * quantity;

  factory OrderItem.fromMap(Map<String, dynamic> d) {
    return OrderItem(
      productId: d['productId'] ?? '',
      sellerId: d['sellerId'] ?? '',
      sellerName: d['sellerName'] ?? '',
      title: d['title'] ?? '',
      price: (d['price'] as num?)?.toInt() ?? 0,
      imageBase64: d['imageBase64'] ?? '',
      quantity: (d['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}

class OrderModel {
  final String id;
  final String buyerId;
  final String buyerName;
  final List<OrderItem> items;
  final int totalPrice;
  final String shippingAddress;
  final String paymentMethod;
  final String note;
  final String status;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.items,
    required this.totalPrice,
    required this.shippingAddress,
    required this.paymentMethod,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final rawItems = (d['items'] as List<dynamic>? ?? []);
    return OrderModel(
      id: doc.id,
      buyerId: d['buyerId'] ?? '',
      buyerName: d['buyerName'] ?? '',
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(OrderItem.fromMap)
          .toList(),
      totalPrice: (d['totalPrice'] as num?)?.toInt() ?? 0,
      shippingAddress: d['shippingAddress'] ?? '',
      paymentMethod: d['paymentMethod'] ?? '',
      note: d['note'] ?? '',
      status: d['status'] ?? 'Diproses',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
