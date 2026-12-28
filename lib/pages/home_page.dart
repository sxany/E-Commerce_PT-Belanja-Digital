import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../ui_constants.dart';
import '../utils/format.dart';
import '../widgets/base64_image.dart';
import '../widgets/cart_icon_button.dart';
import 'product_detail_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Stream<List<Product>> _stream = ProductService.watchAll();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface, // [WARNA] latar daftar barang
      appBar: AppBar(
        // Kolom pencarian di dalam AppBar, seperti e-commerce pada umumnya
        title: SizedBox(
          height: 40,
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Cari barang...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              isDense: true,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        actions: [
          const CartIconButton(),
          // Ikon profil / informasi user
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.account_circle, size: 30),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilePage()),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: _stream,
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

          final items = snapshot.data!
              .where((p) => p.title.toLowerCase().contains(_query))
              .toList();

          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storefront,
                      size: 72, color: AppColors.textSecondary),
                  const SizedBox(height: AppSizes.spacing),
                  Text(
                    _query.isEmpty
                        ? 'Belum ada barang dijual'
                        : 'Barang tidak ditemukan',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(AppSizes.gridSpacing),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: AppSizes.gridColumns, // [UKURAN]
              childAspectRatio: AppSizes.gridChildAspectRatio, // [UKURAN]
              crossAxisSpacing: AppSizes.gridSpacing,
              mainAxisSpacing: AppSizes.gridSpacing,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _ProductCard(product: items[i]),
          );
        },
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      color: Colors.white, // [WARNA] latar kartu barang
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius), // [UKURAN]
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailPage(productId: product.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Base64Image(data: product.imageBase64),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(product.price),
                      style: const TextStyle(
                        fontSize: AppSizes.priceFontSize, // [UKURAN]
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark, // [WARNA] harga
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(Icons.storefront,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            product.sellerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
