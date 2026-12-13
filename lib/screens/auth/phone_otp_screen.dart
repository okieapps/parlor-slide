import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/twilio_service.dart';
import '../../services/auth_service.dart';
import '../../services/purchase_service.dart';
import 'email_verification_screen.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class PhoneOtpScreen extends StatefulWidget {
  final String phoneE164;
  final String displayPhone;
  final String firstName;
  final String lastName;
  final String email;
  final bool rememberMe;
  final bool isNewUser;
  final DateTime? dob;
  final bool ageConfirmed;

  const PhoneOtpScreen({
    super.key,
    required this.phoneE164,
    required this.displayPhone,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.rememberMe,
    required this.isNewUser,
    this.dob,
    this.ageConfirmed = false,
  });

  @override
  State<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

class _PhoneOtpScreenState extends State<PhoneOtpScreen> {
  final _pinCtrl   = TextEditingController();
  final _focusNode = FocusNode();
  bool _isLoading  = false;
  bool _hasError   = false;
  String _errorMsg = '';
  int _countdown   = 30;
  Timer? _timer;

  @override
  void initState() { super.initState(); _startCountdown(); }

  @override
  void dispose() {
    _pinCtrl.dispose(); _focusNode.dispose(); _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    setState(() => _countdown = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_countdown <= 1) { t.cancel(); setState(() => _countdown = 0); }
      else { setState(() => _countdown--); }
    });
  }

  Future<void> _resend() async {
    if (_countdown > 0) return;
    await PSVerifyService.sendOtp(widget.phoneE164);
    _startCountdown();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('A new code has been sent')));
  }

  Future<void> _verify(String code) async {
    if (code.length < 6) return;
    setState(() { _isLoading = true; _hasError = false; });

    final result = await PSVerifyService.verifyOtp(
      phoneE164: widget.phoneE164, code: code);

    if (!mounted) return;

    if (result.success && result.token != null) {
      try {
        await PSAuthService.signInWithCustomToken(result.token!);
      } on FirebaseAuthException catch (e) {
        setState(() {
          _isLoading = false; _hasError = true;
          _errorMsg = e.message ?? 'Sign-in failed. Try again.';
        });
        _pinCtrl.clear();
        return;
      }

      await PSAuthService.persistSession(
        phone: widget.phoneE164,
        firstName: widget.firstName,
        rememberMe: widget.rememberMe,
      );

      // Save full profile to Firestore if new user
      if (widget.isNewUser) {
        final dobVal = widget.dob;
        int? ageVal;
        if (dobVal != null) {
          final now = DateTime.now();
          ageVal = now.year - dobVal.year;
          if (now.month < dobVal.month ||
              (now.month == dobVal.month && now.day < dobVal.day)) ageVal--;
        }
        await PSAuthService.saveUserProfile(
          firstName: widget.firstName,
          lastName: widget.lastName,
          email: widget.email,
          phone: widget.phoneE164,
          dob: dobVal,
          age: ageVal,
          ageConfirmed: widget.ageConfirmed,
        );
      }

      if (!mounted) return;

      // If email provided, go to email verification next
      if (widget.isNewUser && widget.email.isNotEmpty) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => EmailVerificationScreen(email: widget.email)),
          (_) => false,
        );
      } else if (widget.isNewUser) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const OnboardingScreen()),
          (_) => false,
        );
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (_) => false,
        );
      }
    } else {
      setState(() {
        _isLoading = false; _hasError = true;
        _errorMsg  = result.error ?? 'Incorrect code. Try again.';
      });
      _pinCtrl.clear();
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultTheme = PinTheme(
      width: 46, height: 54,
      textStyle: GoogleFonts.dmSans(
        fontSize: 22, fontWeight: FontWeight.w500, color: PSColors.textPrimary),
      decoration: BoxDecoration(
        color: PSColors.bgInput,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: PSColors.borderSubtle)),
    );

    return Scaffold(
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: PSStepIndicator(total: 3, current: 1)),
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            PSBackButton(onTap: () => Navigator.pop(context)),
            const SizedBox(height: 22),
            Text('Check your texts',
              style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            RichText(text: TextSpan(
              style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textSecondary, height: 1.6),
              children: [
                const TextSpan(text: 'We sent a 6-digit code to\n'),
                TextSpan(text: widget.displayPhone,
                  style: const TextStyle(color: PSColors.ember)),
              ],
            )),
            const SizedBox(height: 36),

            Center(child: Pinput(
              controller: _pinCtrl,
              focusNode: _focusNode,
              length: 6,
              autofocus: true,
              defaultPinTheme: defaultTheme,
              focusedPinTheme: defaultTheme.copyWith(
                decoration: defaultTheme.decoration!.copyWith(
                  border: Border.all(color: PSColors.ember.withOpacity(0.7), width: 1.5),
                  color: PSColors.emberGlow)),
              errorPinTheme: defaultTheme.copyWith(
                decoration: defaultTheme.decoration!.copyWith(
                  border: Border.all(color: PSColors.error, width: 1.5),
                  color: PSColors.errorLight)),
              forceErrorState: _hasError,
              hapticFeedbackType: HapticFeedbackType.lightImpact,
              onCompleted: _verify,
              separatorBuilder: (_) => const SizedBox(width: 8),
            )),

            AnimatedOpacity(
              opacity: _hasError ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(child: Text(_errorMsg,
                  style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.error))))),

            const SizedBox(height: 32),
            PSLoadingButton(
              isLoading: _isLoading,
              label: 'Verify',
              onPressed: () => _verify(_pinCtrl.text)),

            const SizedBox(height: 22),
            Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text("Didn't get it? ",
                style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted)),
              GestureDetector(
                onTap: _countdown == 0 ? _resend : null,
                child: Text(
                  _countdown > 0 ? 'Resend in ${_countdown}s' : 'Resend code',
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    color: _countdown > 0 ? PSColors.textMuted : PSColors.ember))),
            ])),
          ]),
        )),
      ])),
    );
  }
}
