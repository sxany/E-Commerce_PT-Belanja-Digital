import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../ui_constants.dart';
import '../utils/image_utils.dart';
import '../widgets/base64_image.dart';
import '../widgets/common.dart';

/// Form tambah barang (Create) dan ubah barang (Update).
/// Jika [product] diisi -> mode edit.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});
  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _descC = TextEditingController();
  final _priceC = TextEditingController();
  String? _image;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    if (p != null) {
      _titleC.text = p.title;
      _descC.text = p.description;
      _priceC.text = p.price.toString();
      _image = p.imageBase64;
    }
  }

  @override
  void dispose() {
    _titleC.dispose();
    _descC.dispose();
    _priceC.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Ambil dari kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final b64 = await ImageUtils.pick(source);
      if (b64 != null && mounted) setState(() => _image = b64);
    } catch (e) {
      if (mounted) {
        showSnack(
          context,
          e is FormatException ? e.message : 'Gagal memuat foto',
          error: true,
        );
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_image == null) {
      showSnack(context, 'Foto barang wajib diisi', error: true);
      return;
    }

    setState(() => _saving = true);
    try {
      final title = _titleC.text.trim();
      final desc = _descC.text.trim();
      final price = int.parse(_priceC.text.trim());

      if (_isEdit) {
        await ProductService.update(
          widget.product!.id,
          title: title,
          description: desc,
          price: price,
          imageBase64: _image!,
        );
      } else {
        final user = AuthService.currentUser!;
        await ProductService.create(
          sellerId: user.uid,
          sellerName: AuthService.currentUsername,
          title: title,
          description: desc,
          price: price,
          imageBase64: _image!,
        );
      }

      if (!mounted) return;
      showSnack(context, _isEdit ? 'Barang diperbarui' : 'Barang ditambahkan');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menyimpan: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(_isEdit ? 'Edit Barang' : 'Jual Barang')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ---------- FOTO BARANG ----------
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: AppSizes.formImageHeight, // [UKURAN] kotak foto
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadius),
                      border: Border.all(color: AppColors.fieldBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _image == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo,
                                  size: 48, color: AppColors.primary),
                              SizedBox(height: 8),
                              Text('Tambah foto barang'),
                            ],
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              Base64Image(data: _image!),
                              const Positioned(
                                right: 8,
                                bottom: 8,
                                child: CircleAvatar(
                                  radius: 18,
                                  backgroundColor: AppColors.primary,
                                  child: Icon(Icons.edit,
                                      size: 18, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: AppSizes.spacing),

                // ---------- JUDUL ----------
                TextFormField(
                  controller: _titleC,
                  textInputAction: TextInputAction.next,
                  maxLength: 80,
                  decoration: appInputDecoration('Judul barang', Icons.title),
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Judul minimal 3 karakter'
                      : null,
                ),
                const SizedBox(height: AppSizes.spacing / 2),

                // ---------- DESKRIPSI ----------
                TextFormField(
                  controller: _descC,
                  minLines: 4,
                  maxLines: 8,
                  maxLength: 1000,
                  decoration:
                      appInputDecoration('Deskripsi barang', Icons.description),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Deskripsi wajib diisi'
                      : null,
                ),
                const SizedBox(height: AppSizes.spacing / 2),

                // ---------- HARGA ----------
                TextFormField(
                  controller: _priceC,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  maxLength: 12,
                  decoration: appInputDecoration('Harga (Rp)', Icons.payments),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    if (n == null || n <= 0) return 'Harga harus lebih dari 0';
                    return null;
                  },
                ),
                const SizedBox(height: AppSizes.spacing),

                // ---------- SIMPAN ----------
                PrimaryButton(
                  label: _isEdit ? 'Simpan Perubahan' : 'Jual Sekarang',
                  icon: Icons.cloud_upload,
                  loading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
