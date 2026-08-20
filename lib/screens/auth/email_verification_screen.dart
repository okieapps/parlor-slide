import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

/// Shown after phone verification when the user provided an email.
/// Sends a Firebase email verification link and waits for confirmation.
class EmailVerificationScreen extends StatefulWidget {
  final String email;
  const EmailVerificationScreen({super.key, required this.email});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isSending    = false;
  bool _emailSent    = false;
  bool _isChecking   = false;
  int _resendCountdown = 0;
  Timer? _resendTimer;
  Timer? _checkTimer;

  @override
  void initState() {
    super.initState();
    _sendVerificationEmail();
    // Poll Firebase every 4 seconds to see if user verified
    _checkTimer = Timer.periodic(const Duration(seconds: 4), (_) => _checkVerified());
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _checkTimer?.cancel();
    super.dispose();
  }

  Future<void> _sendVerificationEmail() async {
    setState(() => _isSending = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Link email to account first
        final credential = EmailAuthProvider.credential(
          email: widget.email,
          password: _generateTempPassword(user.uid),
        );
        try {
          await user.linkWithCredential(credential);
        } catch (_) {
          // May already be linked — that's fine
        }
        await user.sendEmailVerification();
        setState(() { _emailSent = true; _isSending = false; });
        _startResendCountdown();
      }
    } catch (e) {
      setState(() => _isSending = false);
    }
  }

  // Generate a deterministic temp password from UID for email linking
  String _generateTempPassword(String uid) => 'PS_${uid}_temp_2024!';

  Future<void> _checkVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await user.reload();
    if (user.emailVerified && mounted) {
      _checkTimer?.cancel();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (_) => false,
      );
    }
  }

  void _startResendCountdown() {
    setState(() => _resendCountdown = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendCountdown <= 1) { t.cancel(); setState(() => _resendCountdown = 0); }
      else { setState(() => _resendCountdown--); }
    });
  }

  Future<void> _resend() async {
    if (_resendCountdown > 0) return;
    await _sendVerificationEmail();
  }

  void _skipForNow() {
    _checkTimer?.cancel();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: PSStepIndicator(total: 3, current: 2)),
            const Spacer(flex: 2),

            // Email icon
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: PSColors.ember, width: 1.5)),
              child: const Icon(Icons.mail_outline_rounded,
                color: PSColors.ember, size: 34),
            ),
            const SizedBox(height: 24),

            Text('Verify your email',
              style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 10),

            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: GoogleFonts.dmSans(
                  fontSize: 14, color: PSColors.textSecondary, height: 1.7),
                children: [
                  const TextSpan(text: "We sent a verification link to\n"),
                  TextSpan(text: widget.email,
                    style: const TextStyle(color: PSColors.ember)),
                  const TextSpan(text: "\n\nClick the link in that email to\nenable email login for your account."),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Resend button
            if (_emailSent)
              OutlinedButton(
                onPressed: _resendCountdown == 0 ? _resend : null,
                child: Text(
                  _resendCountdown > 0
                      ? 'Resend in ${_resendCountdown}s'
                      : 'Resend verification email'),
              ),

            if (_isSending)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                      color: PSColors.ember, strokeWidth: 2)),
                  const SizedBox(width: 12),
                  Text('Sending...', style: GoogleFonts.dmSans(
                    color: PSColors.textMuted, fontSize: 14)),
                ]),
              ),

            const Spacer(flex: 2),

            // Checking indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: PSColors.bgCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: PSColors.borderSubtle)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(width: 12, height: 12,
                  child: CircularProgressIndicator(
                    color: PSColors.ember.withOpacity(0.6), strokeWidth: 1.5)),
                const SizedBox(width: 8),
                Text('Waiting for verification...',
                  style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted)),
              ]),
            ),

            const SizedBox(height: 20),

            // Skip
            GestureDetector(
              onTap: _skipForNow,
              child: Text('Skip for now',
                style: GoogleFonts.dmSans(
                  fontSize: 13, color: PSColors.textMuted,
                  decoration: TextDecoration.underline,
                  decorationColor: PSColors.textMuted)),
            ),
            const SizedBox(height: 32),
          ]),
        ),
      ),
    );
  }
}
