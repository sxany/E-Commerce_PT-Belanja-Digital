import 'package:flutter/material.dart';
import 'register_page.dart';
import 'ui_constants.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Dekorasi kolom input (warna border & lengkung dari ui_constants.dart)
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
                // ---------- JUDUL ----------
                const Text(
                  'Masuk',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSizes.titleFontSize, // [UKURAN] teks judul
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary, // [WARNA] judul
                  ),
                ),
                const SizedBox(height: AppSizes.spacing * 2),

                // ---------- USERNAME ----------
                SizedBox(
                  height: AppSizes.fieldHeight, // [UKURAN] tinggi kolom
                  child: TextField(
                    controller: _usernameController,
                    decoration: _inputDecoration('Username', Icons.person),
                  ),
                ),
                const SizedBox(height: AppSizes.spacing),

                // ---------- PASSWORD ----------
                SizedBox(
                  height: AppSizes.fieldHeight, // [UKURAN] tinggi kolom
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
                const SizedBox(height: AppSizes.spacing * 1.5),

                // ---------- TOMBOL MASUK ----------
                SizedBox(
                  width: AppSizes.buttonWidth, // [UKURAN] lebar tombol
                  height: AppSizes.buttonHeight, // [UKURAN] tinggi tombol
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary, // [WARNA] tombol
                      foregroundColor: AppColors.buttonText, // [WARNA] teks
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSizes.borderRadius),
                      ),
                    ),
                    onPressed: () {
                      // TODO: nanti sambungkan ke backend (belum ada logika)
                    },
                    child: const Text(
                      'Masuk',
                      style: TextStyle(fontSize: AppSizes.buttonFontSize),
                    ),
                  ),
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
