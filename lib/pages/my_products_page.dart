import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../ui_constants.dart';
import '../utils/format.dart';
import '../utils/product_actions.dart';
import '../widgets/base64_image.dart';
import 'product_detail_page.dart';
import 'product_form_page.dart';

/// Daftar barang milik user: lihat, edit, hapus, dan tambah.
class MyProductsPage extends StatelessWidget {
  const MyProductsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Barang Saya')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary, // [WARNA] tombol tambah
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Jual Barang'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductFormPage()),
        ),
      ),
      body: StreamBuilder<List<Product>>(
        stream: ProductService.watchMine(uid),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                child: Text(
                  'Gagal memuat barang.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(
              child: Text(
                'Kamu belum menjual barang apa pun',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 88),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final p = items[i];
              return Card(
                margin:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: ListTile(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(productId: p.id),
                    ),
                  ),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: AppSizes.thumbSize, // [UKURAN] foto kecil
                      height: AppSizes.thumbSize,
                      child: Base64Image(data: p.imageBase64),
                    ),
                  ),
                  title: Text(p.title, maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    formatRupiah(p.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark, // [WARNA] harga
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit, color: AppColors.primary),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductFormPage(product: p),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete,
                            color: AppColors.danger), // [WARNA] ikon hapus
                        onPressed: () => confirmAndDelete(context, p),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
