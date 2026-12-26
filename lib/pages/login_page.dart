import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../ui_constants.dart';
import '../widgets/common.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      showSnack(context, 'Username dan password wajib diisi', error: true);
      return;
    }

    setState(() => _loading = true);
    try {
      // Berhasil -> AuthGate otomatis pindah ke Home
      await AuthService.login(username, password);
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSizes.pagePadding), // [UKURAN]
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ---------- LOGO & JUDUL ----------
                const Icon(
                  Icons.shopping_bag_rounded,
                  size: 72, // [UKURAN] ukuran logo
                  color: AppColors.primary, // [WARNA] logo
                ),
                const SizedBox(height: AppSizes.spacing / 2),
                const Text(
                  'Belanja Digital',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSizes.titleFontSize, // [UKURAN] teks judul
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary, // [WARNA] judul
                  ),
                ),
                const SizedBox(height: AppSizes.spacing / 2),
                const Text(
                  'Masuk untuk mulai belanja',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSizes.spacing * 2),

                // ---------- USERNAME ----------
                SizedBox(
                  height: AppSizes.fieldHeight, // [UKURAN] tinggi kolom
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
                const SizedBox(height: AppSizes.spacing * 1.5),

                // ---------- TOMBOL MASUK ----------
                PrimaryButton(
                  label: 'Masuk',
                  loading: _loading,
                  onPressed: _login,
                ),
                const SizedBox(height: AppSizes.spacing),

                // ---------- BELUM PUNYA AKUN? DAFTAR ----------
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Belum punya akun? ',
                      style: TextStyle(color: AppColors.textPrimary), // [WARNA]
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const RegisterPage()),
                        );
                      },
                      child: const Text(
                        'Daftar',
                        style: TextStyle(
                          color: AppColors.link, // [WARNA] link Daftar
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
      ),
    );
  }
}
