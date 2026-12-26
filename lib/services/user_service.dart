import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';
import 'auth_service.dart';

class UserService {
  static DocumentReference<Map<String, dynamic>> _ref(String uid) =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  static Stream<UserProfile> watch(String uid) =>
      _ref(uid).snapshots().map((s) => UserProfile.fromMap(s.data()));

  /// Menyimpan hasil verifikasi (lokasi + foto kamera) ke cloud.
  static Future<void> saveVerification({
    required String uid,
    required double latitude,
    required double longitude,
    required String photoBase64,
  }) {
    return _ref(uid).set({
      'username': AuthService.currentUsername,
      'verified': true,
      'location': GeoPoint(latitude, longitude),
      'verificationPhoto': photoBase64,
      'verifiedAt': Timestamp.now(),
    }, SetOptions(merge: true));
  }
}
