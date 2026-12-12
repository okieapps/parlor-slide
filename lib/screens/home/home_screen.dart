import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/theme.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../services/push_service.dart';
import '../../services/purchase_service.dart';
import '../../widgets/verified_badge.dart';
import '../auth/auth_landing_screen.dart';
import '../profile/profile_setup_screen.dart';
import '../spectrum/spectrum_questions_screen.dart';
import '../matches/matches_screen.dart';
import '../chat/inbox_screen.dart';
import '../settings/settings_screen.dart';
import '../dates/my_dates_screen.dart';
import '../onboarding/welcome_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const HomeScreen({super.key, this.profile});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  Map<String, dynamic> _profile = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
    PSPushService.init();
  }

  Future<void> _loadProfile() async {
    final data = await PSProfileService.loadProfile();
    if (mounted) setState(() => _profile = data);
  }

  void _signOut() async {
    await PSAuthService.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthLandingScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const MatchesScreen(),
      const InboxScreen(),
      const SpectrumQuestionsScreen(),
      _ProfileTab(profile: _profile, onSignOut: _signOut, onRefresh: _loadProfile),
    ];

    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      body: IndexedStack(index: _currentTab, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: PSColors.bgElevated,
          border: Border(top: BorderSide(color: PSColors.borderSubtle, width: 0.5))),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(icon: Icons.people_outline_rounded, activeIcon: Icons.people_rounded,
                  label: 'Matches', index: 0, current: _currentTab,
                  onTap: () => setState(() => _currentTab = 0)),
                _NavItem(icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded,
                  label: 'Chats', index: 1, current: _currentTab,
                  onTap: () => setState(() => _currentTab = 1)),
                _NavItem(icon: Icons.tune_outlined, activeIcon: Icons.tune_rounded,
                  label: 'My Rooms', index: 2, current: _currentTab,
                  onTap: () => setState(() => _currentTab = 2)),
                _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded,
                  label: 'Profile', index: 3, current: _currentTab,
                  onTap: () => setState(() => _currentTab = 3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int current;
  final VoidCallback onTap;

  const _NavItem({required this.icon, required this.activeIcon, required this.label,
    required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(active ? activeIcon : icon,
            color: active ? PSColors.ember : PSColors.textMuted, size: 26),
          const SizedBox(height: 3),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 11, fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? PSColors.ember : PSColors.textMuted)),
        ]),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final Map<String, dynamic> profile;
  final VoidCallback onSignOut;
  final VoidCallback onRefresh;

  const _ProfileTab({required this.profile, required this.onSignOut, required this.onRefresh});

  String get _roomLabel {
    final tier = PSPurchaseService.userTier;
    switch (tier) {
      case 'chaise': return '🛋️ The Chaise';
      case 'study':  return '📖 The Study';
      default:       return '🕯️ The Parlor';
    }
  }

  void _confirmDelete(BuildContext context) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: PSColors.bgElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Delete account?', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
      content: Text('This will permanently delete your profile, answers, and matches. This cannot be undone.',
        style: GoogleFonts.dmSans(color: PSColors.textSecondary, fontSize: 14, height: 1.6)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: Text('Cancel', style: GoogleFonts.dmSans(color: PSColors.textMuted))),
        TextButton(
          onPressed: () async {
            Navigator.pop(ctx);
            await PSAuthService.deleteAccount();
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthLandingScreen()), (_) => false);
            }
          },
          child: Text('Delete', style: GoogleFonts.dmSans(color: const Color(0xFFE57373), fontWeight: FontWeight.w600))),
      ]));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final firstName = profile['firstName'] ?? user?.displayName ?? 'You';
    final lastName  = profile['lastName'] ?? '';
    final phone     = user?.phoneNumber ?? '';
    final bio       = profile['bio'] as String?;
    final occupation = profile['occupation'] as String?;
    final city      = profile['city'] as String?;
    final photoUrl  = profile['mainPhoto'] as String?;
    final gender    = profile['gender'] as String?;
    final lookingFor = profile['lookingFor'] as String?;

    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface, elevation: 0, automaticallyImplyLeading: false,
        title: Text('My Profile', style: GoogleFonts.playfairDisplay(
          color: PSColors.textPrimary, fontSize: 24, fontWeight: FontWeight.w400)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined, color: PSColors.textMuted, size: 22),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MyDatesScreen()))),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: PSColors.textMuted, size: 22),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileSetupScreen()))),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: PSColors.textMuted, size: 22),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Photo + name
          Row(children: [
            Stack(
              children: [
                Container(width: 80, height: 80,
                  decoration: const BoxDecoration(shape: BoxShape.circle, color: PSColors.bgCard),
                  child: ClipOval(child: photoUrl != null
                    ? Image.network(photoUrl, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, color: PSColors.textMuted, size: 40))
                    : const Icon(Icons.person_rounded, color: PSColors.textMuted, size: 40))),
                if (profile['isVerified'] == true)
                  Positioned(bottom: 0, right: 0, child: VerifiedBadge(size: 24)),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('$firstName $lastName'.trim(),
                  style: GoogleFonts.playfairDisplay(fontSize: 22, color: PSColors.textPrimary)),
                if (profile['isVerified'] == true) ...[
                  const SizedBox(width: 6),
                  const VerifiedBadge(size: 18),
                ],
              ]),
              if (phone.isNotEmpty)
                Text(phone, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted)),
            ])),
          ]),

          const SizedBox(height: 20),

          // Room tier badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: PSColors.ember.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PSColors.ember.withOpacity(0.3))),
            child: Row(children: [
              Text(_roomLabel, style: GoogleFonts.playfairDisplay(
                fontSize: 18, color: PSColors.textPrimary)),
              const Spacer(),
              Text('Current room', style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted)),
            ])),

          const SizedBox(height: 20),

          // Details
          if (bio != null && bio.isNotEmpty) ...[
            Text(bio, style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textSecondary, height: 1.6)),
            const SizedBox(height: 16),
          ],

          Wrap(spacing: 8, runSpacing: 8, children: [
            if (occupation != null && occupation.isNotEmpty)
              _Chip(Icons.work_outline_rounded, occupation),
            if (city != null && city.isNotEmpty)
              _Chip(Icons.location_on_outlined, city),
            if (gender != null && gender.isNotEmpty)
              _Chip(Icons.person_outline_rounded, gender),
            if (lookingFor != null && lookingFor.isNotEmpty)
              _Chip(Icons.favorite_outline_rounded, 'Seeking $lookingFor'),
          ]),

          const SizedBox(height: 32),
          const Divider(color: PSColors.borderSubtle),
          const SizedBox(height: 16),

          // Tutorial
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => WelcomeScreen(onComplete: () => Navigator.pop(context)))),
            child: Row(children: [
              const Icon(Icons.school_rounded, color: PSColors.ember, size: 18),
              const SizedBox(width: 10),
              Text('How Parlor Slide works', style: GoogleFonts.dmSans(fontSize: 15, color: PSColors.ember)),
            ])),
          const SizedBox(height: 16),

          // Sign out
          GestureDetector(
            onTap: onSignOut,
            child: Row(children: [
              const Icon(Icons.logout_rounded, color: PSColors.textMuted, size: 18),
              const SizedBox(width: 10),
              Text('Sign out', style: GoogleFonts.dmSans(fontSize: 15, color: PSColors.textMuted)),
            ])),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _confirmDelete(context),
            child: Row(children: [
              const Icon(Icons.delete_outline_rounded, color: Color(0xFFE57373), size: 18),
              const SizedBox(width: 10),
              Text('Delete account', style: GoogleFonts.dmSans(fontSize: 15, color: const Color(0xFFE57373))),
            ])),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: PSColors.bgCard, borderRadius: BorderRadius.circular(20),
      border: Border.all(color: PSColors.borderSubtle)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: PSColors.textMuted),
      const SizedBox(width: 6),
      Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary)),
    ]));
}
