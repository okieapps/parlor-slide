import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/profile_service.dart';
import 'profile_photos_screen.dart';
import 'profile_about_screen.dart';
import 'profile_details_screen.dart';
import 'profile_preview_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final PageController _pageCtrl = PageController();
  int _currentStep = 0;
  final int _totalSteps = 4;
  bool _loading = true;
  final List<String?> _photoUrls = List.filled(6, null);
  String _bio = '';
  String _occupation = '';
  String _education = '';
  String _city = '';
  String _height = '';
  String _gender = '';
  String _lookingFor = '';

  @override
  void initState() { super.initState(); _loadExistingProfile(); }

  Future<void> _loadExistingProfile() async {
    final data = await PSProfileService.loadProfile();
    if (mounted) {
      setState(() {
        _bio = data['bio'] ?? '';
        _occupation = data['occupation'] ?? '';
        _education = data['education'] ?? '';
        _city = data['city'] ?? '';
        _height = data['height'] ?? '';
        final photos = data['photos'] as List<dynamic>?;
        if (photos != null) {
          for (int i = 0; i < photos.length && i < 6; i++) {
            _photoUrls[i] = photos[i] as String?;
          }
        }
        _loading = false;
      });
    }
  }

  @override
  void dispose() { _pageCtrl.dispose(); super.dispose(); }

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageCtrl.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageCtrl.previousPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
      setState(() => _currentStep--);
    }
  }

  String _stepTitle(int step) {
    switch (step) {
      case 0: return 'Your photos';
      case 1: return 'About you';
      case 2: return 'Your details';
      case 3: return 'Preview';
      default: return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: PSColors.ember)));
    return Scaffold(
      body: SafeArea(child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(children: [
            if (_currentStep > 0) PSBackButton(onTap: _prevStep) else const SizedBox(width: 48),
            const Spacer(),
            Column(children: [
              Text(_stepTitle(_currentStep), style: GoogleFonts.playfairDisplay(fontSize: 16, color: PSColors.textPrimary)),
              const SizedBox(height: 2),
              Text('Step ${_currentStep + 1} of $_totalSteps', style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted)),
            ]),
            const Spacer(),
            GestureDetector(onTap: _nextStep,
              child: Text('Skip', style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textMuted,
                decoration: TextDecoration.underline, decorationColor: PSColors.textMuted))),
          ]),
        ),
        Padding(padding: const EdgeInsets.symmetric(vertical: 12),
          child: PSStepIndicator(total: _totalSteps, current: _currentStep)),
        Expanded(child: PageView(
          controller: _pageCtrl,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            ProfilePhotosScreen(photoUrls: _photoUrls,
              onChanged: (urls) => setState(() { for (int i = 0; i < urls.length; i++) _photoUrls[i] = urls[i]; }),
              onNext: _nextStep),
            ProfileAboutScreen(bio: _bio, occupation: _occupation, education: _education,
              onChanged: (bio, occ, edu) => setState(() { _bio = bio; _occupation = occ; _education = edu; }),
              onNext: _nextStep),
            ProfileDetailsScreen(city: _city, height: _height, gender: _gender, lookingFor: _lookingFor,
              onChanged: (city, height, gender, lookingFor) => setState(() { _city = city; _height = height; _gender = gender; _lookingFor = lookingFor; }),
              onNext: _nextStep),
            ProfilePreviewScreen(photoUrls: _photoUrls, bio: _bio, occupation: _occupation,
              education: _education, city: _city, height: _height, gender: _gender, lookingFor: _lookingFor),
          ],
        )),
      ])),
    );
  }
}
