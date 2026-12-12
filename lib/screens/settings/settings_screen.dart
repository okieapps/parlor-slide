import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../theme/theme.dart';
import '../safety/share_my_date_screen.dart';
import '../onboarding/photo_verification_screen.dart';
import '../admin/verification_review_screen.dart';
import '../profile/video_prompts_screen.dart';
import 'blocked_users_screen.dart';
import '../../services/verification_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('Settings', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: PSColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          _buildSection('Notifications', [
            _buildToggle(context, 'New matches', true),
            _buildToggle(context, 'Messages', true),
            _buildToggle(context, 'Top match answered questions', true),
            _buildToggle(context, 'Weekly question reminders', true),
          ]),
          _buildSection('Privacy', [
            _buildNavItem('Blocked users', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BlockedUsersScreen()))),
            _buildNavItem('Data & privacy', () {}),
          ]),
          _buildSection('Safety', [
            _buildNavItem('Share My Date', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShareMyDateScreen()))),
          ]),
          _buildSection('Account', [
            _buildNavItem('Verify your photos', () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoVerificationScreen(onComplete: () => Navigator.pop(context), onSkip: () => Navigator.pop(context))))),
            _buildNavItem('Video prompts', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VideoPromptsScreen()))),
            _buildDangerItem('Pause my account', () => _showPauseDialog(context)),
            _buildDangerItem('Delete account', () => _showDeleteDialog(context)),
          ]),
          _buildSection('About', [
            _buildNavItem('Terms of service', () {}),
            _buildNavItem('Privacy policy', () {}),
            _buildNavItem('Help & support', () {}),
          ]),
          FutureBuilder<bool>(
            future: PSVerificationService.isCurrentUserAdmin(),
            builder: (context, snap) => snap.data == true
                ? _buildSection('Admin', [
                    _buildNavItem('Review verifications', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VerificationReviewScreen()))),
                  ])
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 40),
          Center(child: Text('Parlor Slide v1.0.0', style: TextStyle(color: PSColors.textMuted, fontSize: 12))),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(title, style: TextStyle(color: PSColors.copper, fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        ...children,
      ],
    );
  }

  Widget _buildToggle(BuildContext context, String title, bool value) {
    return ListTile(
      title: Text(title, style: TextStyle(color: PSColors.cream)),
      trailing: Switch(value: value, onChanged: (v) {}, activeColor: PSColors.copper),
    );
  }

  Widget _buildNavItem(String title, VoidCallback onTap) {
    return ListTile(
      title: Text(title, style: TextStyle(color: PSColors.cream)),
      trailing: Icon(Icons.chevron_right, color: PSColors.textMuted),
      onTap: onTap,
    );
  }

  Widget _buildDangerItem(String title, VoidCallback onTap) {
    return ListTile(
      title: Text(title, style: TextStyle(color: Colors.red.shade300)),
      trailing: Icon(Icons.chevron_right, color: Colors.red.shade300),
      onTap: onTap,
    );
  }

  void _showPauseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PSColors.bgSurface,
        title: Text('Pause Your Account?', style: TextStyle(color: PSColors.cream)),
        content: Text('Your profile will be hidden. You can reactivate anytime.', style: TextStyle(color: PSColors.textMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: PSColors.textMuted))),
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Pause', style: TextStyle(color: PSColors.copper))),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PSColors.bgSurface,
        title: Text('Delete Account', style: TextStyle(color: PSColors.cream)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Why are you leaving?', style: TextStyle(color: PSColors.textMuted)),
            const SizedBox(height: 20),
            _DeleteOption(icon: '💕', title: 'I found someone!', onTap: () => _confirmDelete(ctx, celebration: true)),
            const SizedBox(height: 12),
            _DeleteOption(icon: '😔', title: 'Taking a break', onTap: () => _confirmDelete(ctx)),
            const SizedBox(height: 12),
            _DeleteOption(icon: '🗑️', title: 'Just delete it', onTap: () => _confirmDelete(ctx)),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, {bool celebration = false}) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PSColors.bgSurface,
        title: Text(celebration ? '🎉 Congratulations!' : 'Are you sure?', style: TextStyle(color: PSColors.cream)),
        content: Text(
          celebration ? 'We are thrilled you found your person!' : 'This cannot be undone.',
          style: TextStyle(color: PSColors.textMuted),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: PSColors.textMuted))),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await FirebaseAuth.instance.signOut();
            },
            child: Text(celebration ? 'Goodbye! 💕' : 'Delete', style: TextStyle(color: celebration ? PSColors.copper : Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _DeleteOption extends StatelessWidget {
  final String icon;
  final String title;
  final VoidCallback onTap;
  const _DeleteOption({required this.icon, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: PSColors.walnut.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(child: Text(title, style: TextStyle(color: PSColors.cream, fontWeight: FontWeight.w600))),
            Icon(Icons.chevron_right, color: PSColors.textMuted),
          ],
        ),
      ),
    );
  }
}
