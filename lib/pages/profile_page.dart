import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../ui_constants.dart';
import '../widgets/common.dart';
import 'cart_page.dart';
import 'my_products_page.dart';
import 'orders_page.dart';
import 'product_form_page.dart';
import 'verification_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context) async {
    // Tutup semua halaman dulu, lalu keluar; AuthGate menampilkan Login
    Navigator.of(context).popUntil((r) => r.isFirst);
    await AuthService.logout();
  }

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.currentUser?.uid ?? '';
    final fallbackName = AuthService.currentUsername;

    return Scaffold(
      backgroundColor: AppColors.surface, // [WARNA] latar profil
      appBar: AppBar(title: const Text('Profil Saya')),
      body: StreamBuilder<UserProfile>(
        stream: UserService.watch(uid),
        builder: (context, snapshot) {
          final profile = snapshot.data ??
              const UserProfile(username: '', verified: false);
          final name =
              profile.username.isNotEmpty ? profile.username : fallbackName;

          return ListView(
            children: [
              // ---------- HEADER USER ----------
              Container(
                color: AppColors.primary, // [WARNA] header profil
                padding: const EdgeInsets.symmetric(
                  vertical: AppSizes.pagePadding,
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: AppSizes.avatarRadius, // [UKURAN] avatar
                      backgroundColor: Colors.white,
                      child: Text(
                        name.isEmpty ? '?' : name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            profile.verified
                                ? Icons.verified
                                : Icons.info_outline,
                            size: 16,
                            color: profile.verified
                                ? AppColors.success // [WARNA] terverifikasi
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            profile.verified
                                ? 'Penjual terverifikasi'
                                : 'Belum terverifikasi',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ---------- SYARAT MENJUAL ----------
              Card(
                margin: const EdgeInsets.all(AppSizes.spacing),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.spacing),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Syarat Menjual Barang',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      _RequirementRow(
                        done: profile.hasLocation,
                        title: 'Lokasi aktif',
                        subtitle: profile.hasLocation
                            ? '${profile.latitude!.toStringAsFixed(5)}, '
                                '${profile.longitude!.toStringAsFixed(5)}'
                            : 'Belum diverifikasi',
                      ),
                      _RequirementRow(
                        done: profile.hasPhoto,
                        title: 'Foto kamera',
                        subtitle: profile.hasPhoto
                            ? 'Sudah diverifikasi'
                            : 'Belum diverifikasi',
                      ),
                      const SizedBox(height: 8),
                      PrimaryButton(
                        label: profile.verified
                            ? 'Perbarui Verifikasi'
                            : 'Verifikasi Sekarang',
                        icon: Icons.verified_user,
                        height: AppSizes.permissionButtonHeight,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const VerificationPage()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---------- MENU ----------
              Card(
                margin: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spacing),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        profile.verified ? Icons.add_business : Icons.lock,
                        color: AppColors.primary,
                      ),
                      title: const Text('Jual Barang'),
                      subtitle: profile.verified
                          ? null
                          : const Text('Selesaikan verifikasi dulu'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        if (!profile.verified) {
                          showSnack(
                            context,
                            'Aktifkan lokasi dan kamera dulu untuk menjual barang',
                            error: true,
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ProductFormPage()),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.inventory_2,
                          color: AppColors.primary),
                      title: const Text('Barang Saya'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MyProductsPage()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.shopping_cart,
                          color: AppColors.primary),
                      title: const Text('Keranjang Saya'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const CartPage()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.receipt_long,
                          color: AppColors.primary),
                      title: const Text('Pesanan Saya'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersPage()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading:
                          const Icon(Icons.logout, color: AppColors.danger),
                      title: const Text(
                        'Keluar',
                        style: TextStyle(color: AppColors.danger),
                      ),
                      onTap: () => _logout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.pagePadding),
            ],
          );
        },
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({
    required this.done,
    required this.title,
    required this.subtitle,
  });

  final bool done;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        done ? Icons.check_circle : Icons.cancel,
        color: done ? AppColors.success : AppColors.textSecondary, // [WARNA]
      ),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
