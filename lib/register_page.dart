import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'ui_constants.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _hidePassword = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // Meminta izin (lokasi / kamera) lalu menampilkan hasilnya
  // ------------------------------------------------------------
  Future<void> _requestPermission(Permission permission, String name) async {
    final status = await permission.request(); // memunculkan dialog izin

    if (!mounted) return;

    String message;
    if (status.isGranted) {
      message = 'Izin $name diberikan';
    } else if (status.isPermanentlyDenied) {
      message = 'Izin $name ditolak permanen. Buka pengaturan untuk mengubah.';
      openAppSettings(); // arahkan user ke pengaturan aplikasi
    } else {
      message = 'Izin $name ditolak';
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _inputDecoration(String label, IconData icon,
      {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary), // [WARNA] ikon input
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.borderRadius), // [UKURAN]
        borderSide: const BorderSide(color: AppColors.fieldBorder), // [WARNA]
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }

  // Tombol izin (dipakai untuk Lokasi & Kamera)
  Widget _permissionButton({
    required String label,
    required IconData icon,
    required Color color, // [WARNA] diatur dari parameter
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: AppSizes.buttonWidth, // [UKURAN] lebar
      height: AppSizes.permissionButtonHeight, // [UKURAN] tinggi
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.buttonText, // [WARNA] teks tombol
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadius),
          ),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(
          label,
          style: const TextStyle(fontSize: AppSizes.buttonFontSize),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // [WARNA] latar halaman
      appBar: AppBar(
        backgroundColor: AppColors.primary, // [WARNA] bar atas
        foregroundColor: AppColors.buttonText,
        title: const Text('Daftar'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding), // [UKURAN]
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- USERNAME ----------
              SizedBox(
                height: AppSizes.fieldHeight,
                child: TextField(
                  controller: _usernameController,
                  decoration: _inputDecoration('Username', Icons.person),
                ),
              ),
              const SizedBox(height: AppSizes.spacing),

              // ---------- PASSWORD ----------
              SizedBox(
                height: AppSizes.fieldHeight,
                child: TextField(
                  controller: _passwordController,
                  obscureText: _hidePassword,
                  decoration: _inputDecoration(
                    'Password',
                    Icons.lock,
                    suffix: IconButton(
                      icon: Icon(_hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spacing),

              // ---------- KONFIRMASI PASSWORD ----------
              SizedBox(
                height: AppSizes.fieldHeight,
                child: TextField(
                  controller: _confirmController,
                  obscureText: _hideConfirm,
                  decoration: _inputDecoration(
                    'Konfirmasi Password',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(_hideConfirm
                          ? Icons.visibility_off
                          : Icons.visibility),
                      onPressed: () =>
                          setState(() => _hideConfirm = !_hideConfirm),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spacing * 1.5),

              // ---------- TOMBOL AKSES LOKASI ----------
              _permissionButton(
                label: 'Akses Lokasi',
                icon: Icons.location_on,
                color: AppColors.locationButton, // [WARNA] tombol lokasi
                onPressed: () =>
                    _requestPermission(Permission.location, 'lokasi'),
              ),
              const SizedBox(height: AppSizes.spacing),

              // ---------- TOMBOL AKSES KAMERA ----------
              _permissionButton(
                label: 'Akses Kamera',
                icon: Icons.camera_alt,
                color: AppColors.cameraButton, // [WARNA] tombol kamera
                onPressed: () =>
                    _requestPermission(Permission.camera, 'kamera'),
              ),
              const SizedBox(height: AppSizes.spacing * 1.5),

              // ---------- TOMBOL DAFTAR ----------
              SizedBox(
                width: AppSizes.buttonWidth,
                height: AppSizes.buttonHeight, // [UKURAN] tinggi tombol
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary, // [WARNA] tombol Daftar
                    foregroundColor: AppColors.buttonText,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadius),
                    ),
                  ),
                  onPressed: () {
                    // TODO: nanti sambungkan ke backend (belum ada logika)
                  },
                  child: const Text(
                    'Daftar',
                    style: TextStyle(fontSize: AppSizes.buttonFontSize),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spacing),

              // ---------- SUDAH PUNYA AKUN? MASUK ----------
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun? ',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context), // kembali ke Login
                    child: const Text(
                      'Masuk',
                      style: TextStyle(
                        color: AppColors.link, // [WARNA] link Masuk
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
