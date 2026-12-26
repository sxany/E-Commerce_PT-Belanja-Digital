import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../ui_constants.dart';
import '../utils/image_utils.dart';
import '../widgets/base64_image.dart';
import '../widgets/common.dart';

/// Fitur 1 (GPS/Lokasi) dan fitur 2 (Kamera).
/// Data lokasi + foto disimpan ke Firestore: users/{uid}.
class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  double? _lat;
  double? _lng;
  String? _photo;
  bool _loadingLocation = false;
  bool _saving = false;

  // ------------------------------------------------------------
  // LOKASI: cek GPS aktif -> minta izin -> ambil koordinat
  // ------------------------------------------------------------
  Future<void> _getLocation() async {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) {
      if (mounted) {
        showSnack(context, 'GPS mati. Nyalakan lokasi lalu coba lagi.',
            error: true);
      }
      await Geolocator.openLocationSettings();
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission(); // dialog izin sistem
    }
    if (permission == LocationPermission.denied) {
      if (mounted) showSnack(context, 'Izin lokasi ditolak', error: true);
      return;
    }
    if (permission == LocationPermission.deniedForever) {
      if (mounted) {
        showSnack(context, 'Izin lokasi ditolak permanen. Buka pengaturan.',
            error: true);
      }
      await Geolocator.openAppSettings();
      return;
    }

    setState(() => _loadingLocation = true);
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    } catch (e) {
      if (mounted) {
        showSnack(context, 'Gagal mendapatkan lokasi, coba lagi', error: true);
      }
    } finally {
      if (mounted) setState(() => _loadingLocation = false);
    }
  }

  // ------------------------------------------------------------
  // KAMERA: minta izin -> buka kamera depan -> ambil foto
  // ------------------------------------------------------------
  Future<void> _takePhoto() async {
    final status = await Permission.camera.request(); // dialog izin sistem
    if (status.isPermanentlyDenied) {
      if (mounted) {
        showSnack(context, 'Izin kamera ditolak permanen. Buka pengaturan.',
            error: true);
      }
      await openAppSettings();
      return;
    }
    if (!status.isGranted) {
      if (mounted) showSnack(context, 'Izin kamera ditolak', error: true);
      return;
    }

    try {
      final b64 = await ImageUtils.pick(ImageSource.camera, front: true);
      if (b64 != null && mounted) setState(() => _photo = b64);
    } catch (e) {
      if (mounted) {
        showSnack(
          context,
          e is FormatException ? e.message : 'Gagal mengambil foto',
          error: true,
        );
      }
    }
  }

  // ------------------------------------------------------------
  // SIMPAN ke cloud (Firestore)
  // ------------------------------------------------------------
  Future<void> _save() async {
    final uid = AuthService.currentUser?.uid;
    if (uid == null || _lat == null || _lng == null || _photo == null) return;

    setState(() => _saving = true);
    try {
      await UserService.saveVerification(
        uid: uid,
        latitude: _lat!,
        longitude: _lng!,
        photoBase64: _photo!,
      );
      if (!mounted) return;
      showSnack(context, 'Verifikasi berhasil, kamu bisa mulai menjual!');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showSnack(context, 'Gagal menyimpan: $e', error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ready = _lat != null && _photo != null;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Verifikasi Penjual')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          children: [
            const Text(
              'Untuk menjual barang, aktifkan lokasi dan ambil foto '
              'dengan kamera. Datanya disimpan di akunmu.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSizes.spacing),

            // ---------- LANGKAH 1: LOKASI ----------
            _StepCard(
              title: '1. Lokasi',
              status: _lat == null
                  ? 'Belum diambil'
                  : '${_lat!.toStringAsFixed(5)}, ${_lng!.toStringAsFixed(5)}',
              done: _lat != null,
              child: PrimaryButton(
                label: _lat == null ? 'Akses Lokasi' : 'Ambil Ulang Lokasi',
                icon: Icons.location_on,
                color: AppColors.locationButton, // [WARNA] tombol lokasi
                height: AppSizes.permissionButtonHeight, // [UKURAN]
                loading: _loadingLocation,
                onPressed: _getLocation,
              ),
            ),
            const SizedBox(height: AppSizes.spacing),

            // ---------- LANGKAH 2: KAMERA ----------
            _StepCard(
              title: '2. Foto Kamera',
              status: _photo == null ? 'Belum diambil' : 'Foto siap',
              done: _photo != null,
              child: Column(
                children: [
                  if (_photo != null) ...[
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadius),
                      child: SizedBox(
                        height: 180,
                        width: double.infinity,
                        child: Base64Image(data: _photo!),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spacing),
                  ],
                  PrimaryButton(
                    label: _photo == null ? 'Akses Kamera' : 'Ambil Ulang Foto',
                    icon: Icons.camera_alt,
                    color: AppColors.cameraButton, // [WARNA] tombol kamera
                    height: AppSizes.permissionButtonHeight, // [UKURAN]
                    onPressed: _takePhoto,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spacing * 1.5),

            // ---------- SIMPAN ----------
            PrimaryButton(
              label: 'Simpan Verifikasi',
              icon: Icons.cloud_upload,
              loading: _saving,
              onPressed: ready ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.title,
    required this.status,
    required this.done,
    required this.child,
  });

  final String title;
  final String status;
  final bool done;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? AppColors.success : AppColors.textSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(status, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: AppSizes.spacing),
            child,
          ],
        ),
      ),
    );
  }
}
