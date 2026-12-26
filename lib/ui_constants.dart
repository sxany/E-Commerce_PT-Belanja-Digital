import 'package:flutter/material.dart';

// ============================================================
// FILE PUSAT UNTUK WARNA & UKURAN
// Ubah nilai di sini, maka semua halaman ikut berubah.
// Cari penanda [WARNA] untuk warna dan [UKURAN] untuk ukuran.
// ============================================================

class AppColors {
  // [WARNA] Warna utama aplikasi (biru, sama dengan halaman login):
  //         AppBar, tombol utama, ikon, judul
  static const Color primary = Color(0xFF2196F3);

  // [WARNA] Biru lebih gelap: harga barang & link
  static const Color primaryDark = Color(0xFF1565C0);

  // [WARNA] Latar belakang halaman
  static const Color background = Colors.white;

  // [WARNA] Latar abu muda: daftar barang & halaman profil
  static const Color surface = Color(0xFFF2F5F9);

  // [WARNA] Teks biasa (judul, label)
  static const Color textPrimary = Color(0xFF212121);

  // [WARNA] Teks pendukung (nama penjual, keterangan)
  static const Color textSecondary = Color(0xFF757575);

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

  // [WARNA] Tombol & teks Hapus / pesan error
  static const Color danger = Color(0xFFE53935);

  // [WARNA] Tanda berhasil / terverifikasi
  static const Color success = Color(0xFF4CAF50);
}

class AppSizes {
  // [UKURAN] Jarak tepi kiri-kanan halaman
  static const double pagePadding = 24;

  // [UKURAN] Tinggi semua kolom input (username, password, dll)
  static const double fieldHeight = 56;

  // [UKURAN] Tinggi tombol utama (Masuk / Daftar / Simpan)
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

  // ---------- Halaman daftar barang (Home) ----------

  // [UKURAN] Jumlah kolom kartu barang
  static const int gridColumns = 2;

  // [UKURAN] Rasio lebar:tinggi kartu barang (makin kecil = kartu makin tinggi)
  static const double gridChildAspectRatio = 0.58;

  // [UKURAN] Jarak antar kartu barang
  static const double gridSpacing = 10;

  // [UKURAN] Lengkung sudut kartu barang
  static const double cardRadius = 12;

  // [UKURAN] Ukuran teks harga di kartu
  static const double priceFontSize = 16;

  // ---------- Halaman detail / form / profil ----------

  // [UKURAN] Tinggi foto di halaman detail barang
  static const double detailImageHeight = 320;

  // [UKURAN] Ukuran teks harga di halaman detail
  static const double detailPriceFontSize = 24;

  // [UKURAN] Tinggi kotak foto di form jual barang
  static const double formImageHeight = 200;

  // [UKURAN] Ukuran foto kecil di daftar "Barang Saya"
  static const double thumbSize = 72;

  // [UKURAN] Jari-jari lingkaran avatar di profil
  static const double avatarRadius = 36;
}
