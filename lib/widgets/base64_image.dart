import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../ui_constants.dart';

/// Menampilkan gambar yang disimpan sebagai teks base64.
/// Hasil decode disimpan agar tidak di-decode ulang setiap rebuild.
class Base64Image extends StatefulWidget {
  const Base64Image({
    super.key,
    required this.data,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String data;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  State<Base64Image> createState() => _Base64ImageState();
}

class _Base64ImageState extends State<Base64Image> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant Base64Image oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _decode();
  }

  void _decode() {
    try {
      _bytes = widget.data.isEmpty ? null : base64Decode(widget.data);
    } catch (_) {
      _bytes = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bytes == null) {
      return Container(
        width: widget.width,
        height: widget.height,
        color: AppColors.surface, // [WARNA] latar saat foto kosong
        child: const Icon(Icons.image_not_supported_outlined,
            color: AppColors.textSecondary),
      );
    }
    return Image.memory(
      _bytes!,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      gaplessPlayback: true,
    );
  }
}
