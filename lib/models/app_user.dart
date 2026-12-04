import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// A signed-in user's profile, combining Firebase Auth with their
/// `users/{uid}` Firestore document.
class AppUser {
  final String uid;
  final String email;
  final String role; // 'admin' | 'employee' | 'customer'
  final String? displayName;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
    this.createdAt,
  });

  factory AppUser.fromFirestore(
    User authUser,
    Map<String, dynamic> data,
  ) {
    return AppUser(
      uid: authUser.uid,
      email: authUser.email ?? data['email'] ?? '',
      role: data['role'] ?? 'customer',
      displayName: data['displayName'] ?? authUser.displayName,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
