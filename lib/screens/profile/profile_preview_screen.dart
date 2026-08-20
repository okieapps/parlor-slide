import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/profile_service.dart';
import '../home/home_screen.dart';

class ProfilePreviewScreen extends StatefulWidget {
  final List<String?> photoUrls;
  final String bio;
  final String occupation;
  final String education;
  final String city;
  final String height;
  final String gender;
  final String lookingFor;
  const ProfilePreviewScreen({super.key, required this.photoUrls, required this.bio, required this.occupation, required this.education, required this.city, required this.height, this.gender = '', this.lookingFor = ''});

  @override
  State<ProfilePreviewScreen> createState() => _ProfilePreviewScreenState();
}

class _ProfilePreviewScreenState extends State<ProfilePreviewScreen> {
  bool _isSaving = false;
  int _currentPhoto = 0;

  List<String> get _photos => widget.photoUrls
      .where((u) => u != null && u.isNotEmpty)
      .cast<String>()
      .toList();

  Future<void> _finish() async {
    setState(() => _isSaving = true);
    await PSProfileService.markProfileComplete();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final photos = _photos;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Looking good!', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('Here\'s how your profile will appear to others.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 20),

        if (photos.isNotEmpty) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 0.8,
              child: Stack(children: [
                PageView.builder(
                  itemCount: photos.length,
                  onPageChanged: (i) => setState(() => _currentPhoto = i),
                  itemBuilder: (_, i) => Image.network(photos[i], fit: BoxFit.cover,
                    loadingBuilder: (_, child, p) => p == null ? child
                        : Container(color: PSColors.bgCard,
                            child: const Center(child: CircularProgressIndicator(color: PSColors.ember, strokeWidth: 2))),
                    errorBuilder: (_, __, ___) => Container(color: PSColors.bgCard,
                      child: const Icon(Icons.broken_image_outlined, color: PSColors.textMuted, size: 40))),
                ),
                if (photos.length > 1)
                  Positioned(bottom: 12, left: 0, right: 0,
                    child: Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(photos.length, (i) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: _currentPhoto == i ? 16 : 6, height: 6,
                        decoration: BoxDecoration(
                          color: _currentPhoto == i ? PSColors.ember : Colors.white.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(3)))))),
              ]),
            ),
          ),
          const SizedBox(height: 16),
        ] else ...[
          Container(height: 200,
            decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PSColors.borderSubtle)),
            child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.photo_outlined, color: PSColors.textMuted, size: 40),
              const SizedBox(height: 8),
              Text('No photos added yet', style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 14)),
            ]))),
          const SizedBox(height: 16),
        ],

        Container(
          width: double.infinity, padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: PSColors.bgCard, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: PSColors.borderSubtle)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (widget.bio.isNotEmpty) ...[
              Text(widget.bio, style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15, height: 1.6)),
              const SizedBox(height: 16),
              const Divider(color: PSColors.borderSubtle, height: 1),
              const SizedBox(height: 16),
            ],
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (widget.occupation.isNotEmpty) _DetailChip(Icons.work_outline_rounded, widget.occupation),
              if (widget.education.isNotEmpty) _DetailChip(Icons.school_outlined, widget.education),
              if (widget.city.isNotEmpty) _DetailChip(Icons.location_on_outlined, widget.city),
              if (widget.height.isNotEmpty) _DetailChip(Icons.height_rounded, widget.height),
            ]),
          ]),
        ),

        const SizedBox(height: 28),
        PSLoadingButton(isLoading: _isSaving, label: 'Save and continue', onPressed: _finish),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Edit profile')),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _DetailChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: PSColors.bgInput, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: PSColors.borderSubtle)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 14, color: PSColors.textMuted),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textSecondary)),
      ]),
    );
  }
}
