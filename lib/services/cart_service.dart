import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// CRUD keranjang belanja di subkoleksi Firestore "users/{uid}/cart".
class CartService {
  static CollectionReference<Map<String, dynamic>> _col(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid).collection('cart');

  /// Semua item di keranjang user, terbaru di atas.
  static Stream<List<CartItem>> watchCart(String uid) {
    if (uid.isEmpty) return Stream.value(const []);
    return _col(uid).snapshots().map((s) {
      final list = s.docs.map(CartItem.fromDoc).toList();
      list.sort((a, b) => b.addedAt.compareTo(a.addedAt));
      return list;
    });
  }

  /// Menambahkan produk ke keranjang (atau menambah jumlah jika sudah ada).
  static Future<void> addItem(
    String uid,
    Product product, {
    int quantity = 1,
  }) async {
    final ref = _col(uid).doc(product.id);
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (snap.exists) {
        final currentQty = (snap.data()?['quantity'] as num?)?.toInt() ?? 1;
        tx.update(ref, {
          'quantity': currentQty + quantity,
          'title': product.title,
          'price': product.price,
          'imageBase64': product.imageBase64,
          'sellerName': product.sellerName,
        });
      } else {
        tx.set(ref, {
          'sellerId': product.sellerId,
          'sellerName': product.sellerName,
          'title': product.title,
          'price': product.price,
          'imageBase64': product.imageBase64,
          'quantity': quantity,
          'addedAt': Timestamp.now(),
        });
      }
    });
  }

  /// Mengubah jumlah item di keranjang. Jika <= 0, item dihapus.
  static Future<void> updateQuantity(
    String uid,
    String productId,
    int quantity,
  ) {
    final ref = _col(uid).doc(productId);
    if (quantity <= 0) return ref.delete();
    return ref.update({'quantity': quantity});
  }

  /// Menghapus satu item dari keranjang.
  static Future<void> removeItem(String uid, String productId) {
    return _col(uid).doc(productId).delete();
  }
}
