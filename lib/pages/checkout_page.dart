import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../services/auth_service.dart';
import '../services/order_service.dart';
import '../ui_constants.dart';
import '../utils/format.dart';
import '../widgets/base64_image.dart';
import '../widgets/common.dart';
import 'orders_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.items,
    this.fromCart = false,
  });

  final List<CartItem> items;
  final bool fromCart;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const List<String> _paymentMethods = [
    'COD (Bayar di Tempat)',
    'Transfer Bank',
    'E-Wallet',
  ];

  final _addressCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _selectedPayment = _paymentMethods.first;
  bool _submitting = false;

  int get _totalPrice =>
      widget.items.fold<int>(0, (sum, item) => sum + item.subtotal);

  int get _totalQty =>
      widget.items.fold<int>(0, (sum, item) => sum + item.quantity);

  @override
  void dispose() {
    _addressCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    final address = _addressCtrl.text.trim();
    if (address.isEmpty) {
      showSnack(context, 'Masukkan alamat pengiriman terlebih dahulu',
          error: true);
      return;
    }

    final user = AuthService.currentUser;
    if (user == null) {
      showSnack(context, 'Sesi login berakhir, silakan masuk kembali',
          error: true);
      return;
    }

    setState(() => _submitting = true);
    try {
      await OrderService.createOrder(
        buyerId: user.uid,
        buyerName: AuthService.currentUsername,
        items: widget.items,
        shippingAddress: address,
        paymentMethod: _selectedPayment,
        note: _noteCtrl.text.trim(),
        clearFromCart: widget.fromCart,
      );
      if (!mounted) return;
      showSnack(context, 'Pesanan berhasil dibuat!');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const OrdersPage()),
      );
    } catch (e) {
      if (!mounted) return;
      showSnack(context, 'Gagal membuat pesanan: $e', error: true);
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.spacing),
        children: [
          // ---------- DAFTAR BARANG ----------
          Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Barang Dibeli',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...widget.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(
                              width: 56,
                              height: 56,
                              child: Base64Image(data: item.imageBase64),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${item.quantity} x ${formatRupiah(item.price)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacing),

          // ---------- ALAMAT & CATATAN ----------
          Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pengiriman',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _addressCtrl,
                    maxLines: 3,
                    decoration: appInputDecoration(
                      'Alamat lengkap pengiriman',
                      Icons.location_on,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _noteCtrl,
                    decoration: appInputDecoration(
                      'Catatan untuk penjual (opsional)',
                      Icons.note_alt_outlined,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacing),

          // ---------- METODE PEMBAYARAN ----------
          Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Metode Pembayaran',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  RadioGroup<String>(
                    groupValue: _selectedPayment,
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedPayment = val);
                    },
                    child: Column(
                      children: _paymentMethods
                          .map(
                            (method) => RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: Text(method),
                              value: method,
                              activeColor: AppColors.primary,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spacing),

          // ---------- RINGKASAN ----------
          Card(
            margin: EdgeInsets.zero,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.cardRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.spacing),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Barang ($_totalQty item)'),
                      Text(formatRupiah(_totalPrice)),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Pembayaran',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        formatRupiah(_totalPrice),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryDark,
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
      bottomNavigationBar: Container(
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          top: false,
          child: PrimaryButton(
            label: 'Buat Pesanan',
            icon: Icons.check_circle_outline,
            loading: _submitting,
            onPressed: _submitOrder,
          ),
        ),
      ),
    );
  }
}
