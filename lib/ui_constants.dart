import 'package:flutter/material.dart';

// ============================================================
// FILE PUSAT UNTUK WARNA & UKURAN
// Ubah nilai di sini, maka semua halaman ikut berubah.
// ============================================================

class AppColors {
  // [WARNA] Warna utama: tombol Masuk/Daftar, judul, ikon
  static const Color primary = Color(0xFF2196F3); // biru

  // [WARNA] Latar belakang halaman
  static const Color background = Colors.white;

  // [WARNA] Teks biasa (judul, label)
  static const Color textPrimary = Color(0xFF212121);

  // [WARNA] Teks di dalam tombol
  static const Color buttonText = Colors.white;

  // [WARNA] Garis tepi kolom input
  static const Color fieldBorder = Color(0xFF9E9E9E);

  // [WARNA] Teks link "Daftar" / "Masuk"
  static const Color link = Color(0xFF1565C0);

  // [WARNA] Tombol Akses Lokasi
  static const Color locationButton = Color(0xFF4CAF50); // hijau

  // [WARNA] Tombol Akses Kamera
  static const Color cameraButton = Color(0xFFFF9800); // oranye
}

class AppSizes {
  // [UKURAN] Jarak tepi kiri-kanan halaman
  static const double pagePadding = 24;

  // [UKURAN] Tinggi semua kolom input (username, password, dll)
  static const double fieldHeight = 56;

  // [UKURAN] Tinggi tombol utama (Masuk / Daftar)
  static const double buttonHeight = 52;

  // [UKURAN] Lebar tombol utama (double.infinity = selebar layar)
  static const double buttonWidth = double.infinity;

  // [UKURAN] Tinggi tombol Lokasi & Kamera
  static const double permissionButtonHeight = 48;

  // [UKURAN] Lengkung sudut tombol & kolom input
  static const double borderRadius = 12;

  // [UKURAN] Jarak vertikal antar elemen
  static const double spacing = 16;

  // [UKURAN] Ukuran teks judul halaman
  static const double titleFontSize = 28;

  // [UKURAN] Ukuran teks tombol
  static const double buttonFontSize = 16;
}
