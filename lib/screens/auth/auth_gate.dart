import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_landing_screen.dart';
import '../home/home_screen.dart';
import '../onboarding/welcome_screen.dart';
import '../onboarding/photo_verification_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _ready = false;
  Map<String, dynamic>? _profile;
  bool _showOnboarding = false;
  bool _showPhotoVerification = false;

  @override
  void initState() {
    super.initState();
    _initServices();
  }

  Future<void> _initServices() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) await _loadProfile(user.uid);
    } catch (e) {
      debugPrint("Init error: $e");
    }
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _loadProfile(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        setState(() {
          _profile = data;
          // Show onboarding if user hasn't completed it
          _showOnboarding = data?['onboardingComplete'] != true;
          // Prompt for photo verification after onboarding only if they haven't
          // been approved AND haven't already submitted (status 'pending').
          _showPhotoVerification = data?['onboardingComplete'] == true &&
              data?['isVerified'] != true &&
              data?['verificationStatus'] != 'pending';
        });
      } else if (mounted) {
        // New user - show onboarding
        setState(() => _showOnboarding = true);
      }
    } catch (e) {
      debugPrint("Profile load error: $e");
    }
  }

  Future<void> _completeOnboarding() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('users').doc(uid).set(
        {'onboardingComplete': true}, SetOptions(merge: true));
    }
    if (mounted) {
      setState(() {
        _showOnboarding = false;
        // Prompt for photo verification after onboarding (unless already verified)
        if (_profile?['isVerified'] != true) {
          _showPhotoVerification = true;
        }
      });
    }
  }

  Future<void> _completePhotoVerification() async {
    // The actual submission (verificationStatus = 'pending') is handled inside
    // PhotoVerificationScreen via PSVerificationService. The verified badge
    // (isVerified) is granted ONLY on review/approval — never here. This just
    // dismisses the prompt.
    if (mounted) setState(() => _showPhotoVerification = false);
  }

  void _skipPhotoVerification() {
    setState(() => _showPhotoVerification = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          // Show onboarding for first-time users
          if (_showOnboarding) {
            return WelcomeScreen(onComplete: _completeOnboarding);
          }
          // Show photo verification after onboarding
          if (_showPhotoVerification) {
            return PhotoVerificationScreen(
              onComplete: _completePhotoVerification,
              onSkip: _skipPhotoVerification,
            );
          }
          return HomeScreen(profile: _profile);
        }
        return const AuthLandingScreen();
      },
    );
  }
}
