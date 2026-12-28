import 'package:cloud_firestore/cloud_firestore.dart';
import 'product.dart';

class CartItem {
  final String productId;
  final String sellerId;
  final String sellerName;
  final String title;
  final int price;
  final String imageBase64;
  final int quantity;
  final DateTime addedAt;

  const CartItem({
    required this.productId,
    required this.sellerId,
    required this.sellerName,
    required this.title,
    required this.price,
    required this.imageBase64,
    required this.quantity,
    required this.addedAt,
  });

  int get subtotal => price * quantity;

  factory CartItem.fromProduct(Product product, {int quantity = 1}) {
    return CartItem(
      productId: product.id,
      sellerId: product.sellerId,
      sellerName: product.sellerName,
      title: product.title,
      price: product.price,
      imageBase64: product.imageBase64,
      quantity: quantity,
      addedAt: DateTime.now(),
    );
  }

  factory CartItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return CartItem(
      productId: doc.id,
      sellerId: d['sellerId'] ?? '',
      sellerName: d['sellerName'] ?? '',
      title: d['title'] ?? '',
      price: (d['price'] as num?)?.toInt() ?? 0,
      imageBase64: d['imageBase64'] ?? '',
      quantity: (d['quantity'] as num?)?.toInt() ?? 1,
      addedAt: (d['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toOrderItemMap() => {
        'productId': productId,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'title': title,
        'price': price,
        'imageBase64': imageBase64,
        'quantity': quantity,
      };
}
