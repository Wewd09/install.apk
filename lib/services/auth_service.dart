import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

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
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _temporaryPasswordKeyPrefix =
      'needlefull_registration_password_';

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

  /// Creates a temporary Auth account and sends Firebase's verification link.
  static Future<void> startCustomerRegistration(String email) async {
    try {
      final temporaryPassword = _generateTemporaryPassword();
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: temporaryPassword,
      );
      final user = credential.user;
      if (user == null || user.email == null) {
        throw const AuthException('Could not create the account.');
      }

      await _secureStorage.write(
        key: _temporaryPasswordKeyPrefix + user.uid,
        value: temporaryPassword,
      );
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AuthException(
          'The account was created, but its profile could not be saved. '
          'Check Firestore rules for the signed-in user.',
        );
      }
      throw const AuthException(
        'Could not finish setting up registration. Please try again.',
      );
    } on PlatformException {
      throw const AuthException(
        'Could not securely prepare registration on this device.',
      );
    }
  }

  /// Finishes a verified customer's account and signs out to show login.
  static Future<void> completeCustomerPasswordSetup(String password) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(
        'Your registration session has expired. Please start again.',
      );
    }

    final temporaryPasswordKey = _temporaryPasswordKeyPrefix + user.uid;
    try {
      await user.reload();
      if (!user.emailVerified) {
        throw const AuthException(
          'Verify your email before setting a password.',
        );
      }
      final email = user.email;
      if (email == null) {
        throw const AuthException('The verified account has no email address.');
      }

      final temporaryPassword = await _secureStorage.read(
        key: temporaryPasswordKey,
      );
      if (temporaryPassword != null) {
        try {
          await user.reauthenticateWithCredential(
            EmailAuthProvider.credential(
              email: email,
              password: temporaryPassword,
            ),
          );
        } on FirebaseAuthException catch (e) {
          if (e.code != 'wrong-password' && e.code != 'invalid-credential') {
            rethrow;
          }
          await user.reauthenticateWithCredential(
            EmailAuthProvider.credential(email: email, password: password),
          );
        }
      }
      await user.updatePassword(password);
      await _db.collection('users').doc(user.uid).set({
        'email': email,
        'role': 'customer',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await _secureStorage.delete(key: temporaryPasswordKey);
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        throw const AuthException(
          'Your password was set, but the profile could not be updated. '
          'Check Firestore rules and try again.',
        );
      }
      throw const AuthException(
        'Could not finish setting up the account. Please try again.',
      );
    } on PlatformException {
      throw const AuthException(
        'Could not securely finish registration on this device.',
      );
    }
  }

  static Future<bool> hasPendingPasswordSetup() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      return await _secureStorage.read(
            key: _temporaryPasswordKeyPrefix + user.uid,
          ) !=
          null;
    } on PlatformException {
      throw const AuthException(
        'Could not securely resume registration on this device.',
      );
    }
  }

  static Future<bool> refreshCurrentEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
      return user.emailVerified;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_friendlyAuthError(e));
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
      case 'requires-recent-login':
        return 'Your registration session expired. Please sign in or restart '
            'registration to set your password.';
      default:
        return e.message ?? 'Authentication failed';
    }
  }

  static String _generateTemporaryPassword() {
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower = 'abcdefghijkmnopqrstuvwxyz';
    const digits = '23456789';
    const symbols = '!@#\$%_-';
    const alphabet = '$upper$lower$digits$symbols';
    final random = Random.secure();
    final characters = <String>[
      upper[random.nextInt(upper.length)],
      lower[random.nextInt(lower.length)],
      digits[random.nextInt(digits.length)],
      symbols[random.nextInt(symbols.length)],
      ...List.generate(44, (_) => alphabet[random.nextInt(alphabet.length)]),
    ];
    characters.shuffle(random);
    return characters.join();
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
