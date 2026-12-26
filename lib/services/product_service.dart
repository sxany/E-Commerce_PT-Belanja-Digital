import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

/// CRUD barang di koleksi Firestore "products".
class ProductService {
  static final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('products');

  // ---------- READ ----------

  /// Semua barang (untuk halaman Home), terbaru di atas.
  static Stream<List<Product>> watchAll() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Product.fromDoc).toList());

  /// Barang milik satu penjual. Diurutkan di aplikasi supaya tidak perlu
  /// membuat index di Firestore.
  static Stream<List<Product>> watchMine(String sellerId) => _col
      .where('sellerId', isEqualTo: sellerId)
      .snapshots()
      .map((s) {
        final list = s.docs.map(Product.fromDoc).toList();
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return list;
      });

  /// Satu barang (untuk halaman detail). null = sudah dihapus.
  static Stream<Product?> watchOne(String id) => _col
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? Product.fromDoc(d) : null);

  // ---------- CREATE ----------

  static Future<void> create({
    required String sellerId,
    required String sellerName,
    required String title,
    required String description,
    required int price,
    required String imageBase64,
  }) {
    return _col.add({
      'sellerId': sellerId,
      'sellerName': sellerName,
      'title': title,
      'description': description,
      'price': price,
      'imageBase64': imageBase64,
      'createdAt': Timestamp.now(),
    });
  }

  // ---------- UPDATE ----------

  static Future<void> update(
    String id, {
    required String title,
    required String description,
    required int price,
    required String imageBase64,
  }) {
    return _col.doc(id).update({
      'title': title,
      'description': description,
      'price': price,
      'imageBase64': imageBase64,
      'updatedAt': Timestamp.now(),
    });
  }

  // ---------- DELETE ----------

  static Future<void> delete(String id) => _col.doc(id).delete();
}
