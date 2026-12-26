import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../ui_constants.dart';
import '../widgets/common.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(username)) {
      showSnack(
        context,
        'Username 3-20 karakter: huruf, angka, atau garis bawah (_)',
        error: true,
      );
      return;
    }
    if (password.length < 6) {
      showSnack(context, 'Password minimal 6 karakter', error: true);
      return;
    }
    if (password != _confirmController.text) {
      showSnack(context, 'Konfirmasi password tidak sama', error: true);
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService.register(username, password);
      if (!mounted) return;
      showSnack(context, 'Pendaftaran berhasil, selamat datang!');
      // Kembali ke halaman paling awal (AuthGate akan menampilkan Home)
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) showSnack(context, AuthService.errorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background, // [WARNA] latar halaman
      appBar: AppBar(title: const Text('Daftar')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.pagePadding), // [UKURAN]
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Buat akun baru',
                style: TextStyle(
                  fontSize: AppSizes.titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary, // [WARNA] judul
                ),
              ),
              const SizedBox(height: AppSizes.spacing / 2),
              const Text(
                'Cukup username dan password. Verifikasi lokasi & kamera '
                'hanya diperlukan nanti jika kamu ingin menjual barang.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSizes.spacing * 1.5),

              // ---------- USERNAME ----------
              SizedBox(
                height: AppSizes.fieldHeight,
                child: TextField(
                  controller: _usernameController,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: appInputDecoration('Username', Icons.person),
                ),
              ),
              const SizedBox(height: AppSizes.spacing),

              // ---------- PASSWORD ----------
              PasswordField(
                controller: _passwordController,
                label: 'Password',
              ),
              const SizedBox(height: AppSizes.spacing),

              // ---------- KONFIRMASI PASSWORD ----------
              PasswordField(
                controller: _confirmController,
                label: 'Konfirmasi Password',
                icon: Icons.lock_outline,
              ),
              const SizedBox(height: AppSizes.spacing * 1.5),

              // ---------- TOMBOL DAFTAR ----------
              PrimaryButton(
                label: 'Daftar',
                loading: _loading,
                onPressed: _register,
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
