import 'package:flutter/material.dart';
import '../ui_constants.dart';

/// Tampilan kolom input (warna border & lengkung dari ui_constants.dart)
InputDecoration appInputDecoration(String label, IconData icon,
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

/// Pesan singkat di bawah layar
void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? AppColors.danger : null, // [WARNA] pesan error
    ));
}

/// Tombol lebar penuh yang dipakai di semua halaman.
/// Warna & ukuran diatur dari parameter / ui_constants.dart.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.color = AppColors.primary, // [WARNA] default tombol
    this.icon,
    this.height = AppSizes.buttonHeight, // [UKURAN] default tinggi tombol
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.buttonWidth, // [UKURAN] lebar tombol
      height: height,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.buttonText, // [WARNA] teks tombol
          disabledBackgroundColor: color.withValues(alpha: 0.4),
          disabledForegroundColor: Colors.white70,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadius),
          ),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
                  Text(
                    label,
                    style: const TextStyle(fontSize: AppSizes.buttonFontSize),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Kolom password dengan tombol mata (tampil/sembunyi)
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.icon = Icons.lock,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.fieldHeight, // [UKURAN] tinggi kolom
      child: TextField(
        controller: widget.controller,
        obscureText: _hide,
        decoration: appInputDecoration(
          widget.label,
          widget.icon,
          suffix: IconButton(
            icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
            onPressed: () => setState(() => _hide = !_hide),
          ),
        ),
      ),
    );
  }
}
