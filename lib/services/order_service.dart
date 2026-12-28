import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';

/// Transaksi pembelian di koleksi Firestore "orders".
class OrderService {
  static final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('orders');

  /// Daftar pesanan milik pembeli, terbaru di atas.
  static Stream<List<OrderModel>> watchMine(String buyerId) {
    if (buyerId.isEmpty) return Stream.value(const []);
    return _col.where('buyerId', isEqualTo: buyerId).snapshots().map((s) {
      final list = s.docs.map(OrderModel.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  /// Membuat pesanan baru dan (opsional) menghapus item terkait dari keranjang.
  static Future<void> createOrder({
    required String buyerId,
    required String buyerName,
    required List<CartItem> items,
    required String shippingAddress,
    required String paymentMethod,
    String note = '',
    bool clearFromCart = false,
  }) async {
    final db = FirebaseFirestore.instance;
    final batch = db.batch();

    final totalPrice = items.fold<int>(0, (sum, item) => sum + item.subtotal);
    final orderRef = _col.doc();

    batch.set(orderRef, {
      'buyerId': buyerId,
      'buyerName': buyerName,
      'items': items.map((e) => e.toOrderItemMap()).toList(),
      'totalPrice': totalPrice,
      'shippingAddress': shippingAddress.trim(),
      'paymentMethod': paymentMethod,
      'note': note.trim(),
      'status': 'Diproses',
      'createdAt': Timestamp.now(),
    });

    if (clearFromCart) {
      final cartCol = db.collection('users').doc(buyerId).collection('cart');
      for (final item in items) {
        batch.delete(cartCol.doc(item.productId));
      }
    }

    await batch.commit();
  }
}
