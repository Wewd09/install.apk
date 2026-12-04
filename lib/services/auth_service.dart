import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

/// Firebase-backed authentication service.
///
/// Accounts live in Firebase Auth; each user's role ('admin', 'employee',
/// or 'customer') is stored in the `users/{uid}` Firestore document and
/// determines which dashboard they land on after sign-in.
class AuthService {
  AuthService._();

  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;
  static FirebaseFunctions get _functions =>
      FirebaseFunctions.instanceFor(region: 'us-central1');

  /// Signs in with email/password and returns the user's profile
  /// (including their role), or null if the account has no user document.
  ///
  /// Throws [UnverifiedEmailException] if the email hasn't been verified.
  static Future<AppUser?> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) return null;

      await user.reload();
      if (!user.emailVerified) {
        await user.sendEmailVerification();
        throw const UnverifiedEmailException();
      }

      final uid = user.uid;
      final docRef = _db.collection('users').doc(uid);
      final doc = await docRef.get();
      var data = doc.data();

      // Verified account with no profile yet — treat as a new customer.
      if (data == null) {
        await docRef.set({
          'email': user.email ?? email.trim(),
          'role': 'customer',
          'createdAt': FieldValue.serverTimestamp(),
        });
        data = {'email': user.email, 'role': 'customer'};
      }
      return AppUser.fromFirestore(user, data);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AuthException(
          'Signed in, but your Needlefull profile could not be read or '
          'created. Check Firestore access for your user profile.',
        );
      }
      throw const AuthException(
        'Signed in, but your Needlefull profile could not be loaded. '
        'Please try again.',
      );
    }
  }

  /// Sends a short-lived email OTP through the trusted registration backend.
  static Future<void> requestEmailOtp(String email) async {
    try {
      await _functions.httpsCallable('requestEmailOtp').call({
        'email': email.trim(),
      });
    } on FirebaseFunctionsException catch (e) {
      throw AuthException(_friendlyFunctionsError(e));
    }
  }

  /// Verifies an OTP and returns a one-time registration token.
  static Future<String> verifyEmailOtp(String email, String code) async {
    try {
      final result = await _functions.httpsCallable('verifyEmailOtp').call({
        'email': email.trim(),
        'code': code.trim(),
      });
      final data = result.data;
      if (data is Map && data['registrationToken'] is String) {
        return data['registrationToken'] as String;
      }
      throw const AuthException(
        'The verification service returned an invalid response. Please retry.',
      );
    } on FirebaseFunctionsException catch (e) {
      throw AuthException(_friendlyFunctionsError(e));
    }
  }

  /// Completes registration on the trusted backend after OTP verification.
  static Future<void> completeEmailRegistration({
    required String email,
    required String registrationToken,
    required String password,
  }) async {
    try {
      await _functions.httpsCallable('completeEmailRegistration').call({
        'email': email.trim(),
        'registrationToken': registrationToken,
        'password': password,
      });
    } on FirebaseFunctionsException catch (e) {
      throw AuthException(_friendlyFunctionsError(e));
    }
  }

  /// Call after the user confirms their email was verified. Writes the
  /// `users/{uid}` document with role 'customer' if it doesn't exist.
  static Future<void> completeCustomerRegistration() async {
    final user = _auth.currentUser;
    if (user == null) return;
    await user.reload();
    if (!user.emailVerified) {
      throw const UnverifiedEmailException();
    }
    final docRef = _db.collection('users').doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'email': user.email,
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Resends the Firebase email verification link to the signed-in user.
  static Future<void> resendVerificationEmail() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    }
  }

  /// Returns the currently signed-in user's profile, or null.
  static Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data == null) return null;
    return AppUser.fromFirestore(user, data);
  }

  static Future<void> signOut() => _auth.signOut();

  static String? get currentEmail => _auth.currentUser?.email;

  static String _friendlyFunctionsError(FirebaseFunctionsException e) {
    switch (e.code) {
      case 'invalid-argument':
        return e.message ?? 'Please check the information you entered.';
      case 'not-found':
        return e.message ?? 'No active verification code was found.';
      case 'deadline-exceeded':
        return e.message ??
            'The verification code has expired. Request a new one.';
      case 'resource-exhausted':
        return e.message ?? 'Too many attempts. Please wait and try again.';
      case 'already-exists':
        return e.message ?? 'An account with this email already exists.';
      case 'failed-precondition':
        return e.message ??
            'Please restart registration and request a new code.';
      default:
        return e.message ?? 'Registration failed. Please try again.';
    }
  }

  static String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-not-found':
        return 'No Firebase Authentication account was found for this email. '
            'A Firestore record alone cannot be used to sign in.';
      case 'wrong-password':
        return 'Incorrect email or password';
      case 'invalid-credential':
        return 'Incorrect email or password. If the account exists only in '
            'Firestore, it must first be created in Firebase Authentication.';
      case 'email-already-in-use':
        return 'An account with this email already exists';
      case 'weak-password':
        return 'Password is too weak (min 6 characters)';
      default:
        return e.message ?? 'Authentication failed';
    }
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class UnverifiedEmailException implements Exception {
  const UnverifiedEmailException();
}
