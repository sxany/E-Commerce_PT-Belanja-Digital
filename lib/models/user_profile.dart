import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String username;
  final bool verified;
  final double? latitude;
  final double? longitude;
  final String? photoBase64;

  const UserProfile({
    required this.username,
    required this.verified,
    this.latitude,
    this.longitude,
    this.photoBase64,
  });

  bool get hasLocation => latitude != null && longitude != null;
  bool get hasPhoto => photoBase64 != null && photoBase64!.isNotEmpty;

  factory UserProfile.fromMap(Map<String, dynamic>? d) {
    if (d == null) {
      return const UserProfile(username: '', verified: false);
    }
    final geo = d['location'] as GeoPoint?;
    return UserProfile(
      username: d['username'] ?? '',
      verified: d['verified'] == true,
      latitude: geo?.latitude,
      longitude: geo?.longitude,
      photoBase64: d['verificationPhoto'] as String?,
    );
  }
}
