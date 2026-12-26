import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../ui_constants.dart';
import '../widgets/common.dart';

/// Dialog konfirmasi lalu hapus barang. Mengembalikan true jika terhapus.
Future<bool> confirmAndDelete(BuildContext context, Product p) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus barang?'),
      content: Text('"${p.title}" akan dihapus permanen.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text(
            'Hapus',
            style: TextStyle(color: AppColors.danger), // [WARNA] tombol hapus
          ),
        ),
      ],
    ),
  );
  if (ok != true) return false;

  try {
    await ProductService.delete(p.id);
    if (context.mounted) showSnack(context, 'Barang dihapus');
    return true;
  } catch (e) {
    if (context.mounted) {
      showSnack(context, 'Gagal menghapus: $e', error: true);
    }
    return false;
  }
}
