import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Login memakai USERNAME + password.
/// Firebase Auth hanya mengenal email, jadi username diubah diam-diam menjadi
/// email palsu: "budi" -> "budi@belanjadigital.app". Akun disimpan di
/// Firebase Authentication; jika tidak terdaftar di sana, login ditolak.
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _domain = '@belanjadigital.app';

  static String _toEmail(String username) =>
      '${username.trim().toLowerCase()}$_domain';

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authChanges => _auth.authStateChanges();

  static String get currentUsername {
    final u = _auth.currentUser;
    if (u == null) return '';
    final name = u.displayName;
    if (name != null && name.isNotEmpty) return name;
    return (u.email ?? '').split('@').first;
  }

  static Future<void> register(String username, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: _toEmail(username),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(username.trim());
    await _db.collection('users').doc(user.uid).set({
      'username': username.trim(),
      'verified': false,
      'createdAt': Timestamp.now(),
    });
  }

  static Future<void> login(String username, String password) async {
    await _auth.signInWithEmailAndPassword(
      email: _toEmail(username),
      password: password,
    );
  }

  static Future<void> logout() => _auth.signOut();

  static String errorMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-email':
          return 'Username atau password salah, atau akun belum terdaftar';
        case 'email-already-in-use':
          return 'Username sudah dipakai, pilih yang lain';
        case 'weak-password':
          return 'Password terlalu lemah (minimal 6 karakter)';
        case 'network-request-failed':
          return 'Tidak ada koneksi internet';
        case 'too-many-requests':
          return 'Terlalu banyak percobaan, coba lagi nanti';
        case 'operation-not-allowed':
          return 'Login Email/Password belum diaktifkan di Firebase Console';
        default:
          return 'Terjadi kesalahan (${e.code})';
      }
    }
    return 'Terjadi kesalahan: $e';
  }
}
