import 'dart:convert';
import 'package:image_picker/image_picker.dart';

/// Mengambil foto (kamera/galeri), mengecilkannya, lalu mengubahnya jadi
/// teks base64 supaya bisa disimpan langsung di dokumen Firestore (gratis,
/// tanpa Firebase Storage). Batas satu dokumen Firestore = 1 MB.
class ImageUtils {
  static final ImagePicker _picker = ImagePicker();

  // [UKURAN] Batas panjang teks base64 (~700 KB) agar aman di bawah 1 MB
  static const int maxBase64Length = 700 * 1024;

  // [UKURAN] Foto dikecilkan maksimal segini piksel (lebar/tinggi)
  static const double maxDimension = 800;

  // [UKURAN] Kualitas JPEG 0-100 (makin kecil = file makin kecil)
  static const int quality = 60;

  /// Mengembalikan base64 foto, atau null jika pengguna membatalkan.
  /// Melempar [FormatException] jika foto masih terlalu besar.
  static Future<String?> pick(ImageSource source, {bool front = false}) async {
    final XFile? file = await _picker.pickImage(
      source: source,
      maxWidth: maxDimension,
      maxHeight: maxDimension,
      imageQuality: quality,
      preferredCameraDevice: front ? CameraDevice.front : CameraDevice.rear,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    final b64 = base64Encode(bytes);
    if (b64.length > maxBase64Length) {
      throw const FormatException(
          'Ukuran foto terlalu besar, coba foto lain atau turunkan kualitas.');
    }
    return b64;
  }
}
