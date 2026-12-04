import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'customerdashboard.dart';
import 'set_password_screen.dart';

/// Shown after registration (and when signing in with an unverified email).
/// Polls Firebase Auth until the user clicks the verification link, then
/// completes registration and opens the customer dashboard.
class EmailVerificationScreen extends StatefulWidget {
  final bool setPasswordAfterVerification;

  const EmailVerificationScreen({
    super.key,
    this.setPasswordAfterVerification = false,
  });

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  Timer? _pollTimer;
  bool _checking = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _check());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await user.reload();
      if (!mounted) return;
      if (user.emailVerified) {
        _pollTimer?.cancel();
        if (widget.setPasswordAfterVerification) {
          final email = user.email;
          if (email == null) {
            setState(() => _message = 'The verified account has no email.');
            return;
          }
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => SetPasswordScreen(email: email)),
          );
          return;
        }
        await AuthService.completeCustomerRegistration();
        final appUser = await AuthService.currentUser();
        if (!mounted) return;
        if (appUser == null) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => CustomerDashboard(user: appUser)),
        );
      }
    } finally {
      _checking = false;
    }
  }

  Future<void> _resend() async {
    setState(() => _message = null);
    try {
      await AuthService.resendVerificationEmail();
      if (mounted) {
        setState(() => _message = 'Verification email resent.');
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _message = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthService.currentEmail ?? '';
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Your Email')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.mark_email_read_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Check your email',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'We sent a verification link to $email.\n'
                    'Open the link on this device, then return to the app to continue.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.tonal(
                    onPressed: _check,
                    child: const Text("I've verified my email"),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _resend,
                    child: const Text('Resend email'),
                  ),
                  if (_message != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _message!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
