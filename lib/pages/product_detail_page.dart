import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../ui_constants.dart';
import '../utils/format.dart';
import '../utils/product_actions.dart';
import '../widgets/base64_image.dart';
import '../widgets/common.dart';
import 'product_form_page.dart';

class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Product?>(
      stream: ProductService.watchOne(productId),
      builder: (context, snapshot) {
        final product = snapshot.data;

        if (snapshot.connectionState == ConnectionState.waiting &&
            product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: const Center(child: Text('Barang tidak ditemukan')),
          );
        }

        final isOwner = AuthService.currentUser?.uid == product.sellerId;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('Detail Barang')),
          body: ListView(
            children: [
              SizedBox(
                height: AppSizes.detailImageHeight, // [UKURAN] tinggi foto
                width: double.infinity,
                child: Base64Image(data: product.imageBase64),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        fontSize: AppSizes.detailPriceFontSize, // [UKURAN]
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark, // [WARNA] harga
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing),
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.primary, // [WARNA]
                          child: Icon(Icons.storefront,
                              size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          product.sellerName,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const Divider(height: AppSizes.spacing * 2),
                    const Text(
                      'Deskripsi',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description,
                      style: const TextStyle(
                        height: 1.5,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tombol Edit & Hapus hanya untuk pemilik barang
          bottomNavigationBar: isOwner
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Edit',
                            icon: Icons.edit,
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductFormPage(product: product),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Hapus',
                            icon: Icons.delete,
                            color: AppColors.danger, // [WARNA] tombol hapus
                            onPressed: () async {
                              final deleted =
                                  await confirmAndDelete(context, product);
                              if (deleted && context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}
