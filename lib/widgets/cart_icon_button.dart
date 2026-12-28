import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../pages/cart_page.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';

/// Ikon keranjang di AppBar dengan badge jumlah barang.
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = AuthService.currentUser?.uid ?? '';
    return StreamBuilder<List<CartItem>>(
      stream: CartService.watchCart(uid),
      builder: (context, snapshot) {
        final totalQty = (snapshot.data ?? const <CartItem>[])
            .fold<int>(0, (sum, item) => sum + item.quantity);

        return IconButton(
          tooltip: 'Keranjang',
          icon: Badge.count(
            count: totalQty,
            isLabelVisible: totalQty > 0,
            child: const Icon(Icons.shopping_cart),
          ),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CartPage()),
          ),
        );
      },
    );
  }
}
