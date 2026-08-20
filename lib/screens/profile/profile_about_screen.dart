import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/profile_service.dart';

class ProfileAboutScreen extends StatefulWidget {
  final String bio;
  final String occupation;
  final String education;
  final void Function(String bio, String occupation, String education) onChanged;
  final VoidCallback onNext;
  const ProfileAboutScreen({super.key, required this.bio, required this.occupation, required this.education, required this.onChanged, required this.onNext});

  @override
  State<ProfileAboutScreen> createState() => _ProfileAboutScreenState();
}

class _ProfileAboutScreenState extends State<ProfileAboutScreen> {
  late TextEditingController _bioCtrl;
  late TextEditingController _occCtrl;
  bool _isSaving = false;
  String _selectedEducation = '';
  static const int _bioMaxChars = 300;

  static const List<String> _educationLevels = [
    'High school diploma',
    'Some college',
    'Associate degree',
    'Bachelor\'s degree',
    'Master\'s degree',
    'Doctoral degree (PhD)',
    'Professional degree (JD, MD, etc.)',
    'Trade / vocational certification',
    'Prefer not to say',
  ];

  @override
  void initState() {
    super.initState();
    _bioCtrl = TextEditingController(text: widget.bio);
    _occCtrl = TextEditingController(text: widget.occupation);
    _selectedEducation = widget.education;
  }

  @override
  void dispose() { _bioCtrl.dispose(); _occCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    widget.onChanged(_bioCtrl.text.trim(), _occCtrl.text.trim(), _selectedEducation);
    await PSProfileService.saveProfileData({
      'bio': _bioCtrl.text.trim(),
      'occupation': _occCtrl.text.trim(),
      'education': _selectedEducation,
    });
    setState(() => _isSaving = false);
    widget.onNext();
  }

  void _showEducationPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: PSColors.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
        Container(margin: const EdgeInsets.only(top: 12, bottom: 8), width: 36, height: 4,
          decoration: BoxDecoration(color: PSColors.borderDefault, borderRadius: BorderRadius.circular(2))),
        Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Text('Highest level of education',
            style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w500, color: PSColors.textPrimary))),
        const Divider(color: PSColors.borderSubtle, height: 1),
        SizedBox(
          height: 320,
          child: ListView.builder(
            itemCount: _educationLevels.length,
            itemBuilder: (_, i) {
              final level = _educationLevels[i];
              final selected = level == _selectedEducation;
              return ListTile(
                title: Text(level, style: GoogleFonts.dmSans(
                  color: selected ? PSColors.ember : PSColors.textPrimary,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400, fontSize: 15)),
                trailing: selected ? const Icon(Icons.check_rounded, color: PSColors.ember, size: 18) : null,
                tileColor: PSColors.bgElevated,
                onTap: () { setState(() => _selectedEducation = level); Navigator.pop(context); },
              );
            },
          ),
        ),
        const SizedBox(height: 16),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tell people about yourself', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('You can always update this later.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 28),
        const PSFieldLabel('Bio'),
        ValueListenableBuilder(
          valueListenable: _bioCtrl,
          builder: (_, val, __) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            TextFormField(
              controller: _bioCtrl, maxLines: 5, maxLength: _bioMaxChars,
              buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
              style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Share a little about who you are, what you love, what makes you you...',
                alignLabelWithHint: true),
            ),
            Padding(padding: const EdgeInsets.only(top: 4),
              child: Text('${val.text.length}/$_bioMaxChars',
                style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted))),
          ]),
        ),
        const SizedBox(height: 20),
        const PSFieldLabel('Occupation'),
        TextFormField(
          controller: _occCtrl,
          textCapitalization: TextCapitalization.words,
          style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
          decoration: const InputDecoration(hintText: 'e.g. Product designer, Teacher, Chef...'),
        ),
        const SizedBox(height: 20),
        const PSFieldLabel('Highest level of education'),
        GestureDetector(
          onTap: _showEducationPicker,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: PSColors.bgInput, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: PSColors.borderSubtle)),
            child: Row(children: [
              Expanded(child: Text(
                _selectedEducation.isEmpty ? 'Select your education level' : _selectedEducation,
                style: GoogleFonts.dmSans(fontSize: 15,
                  color: _selectedEducation.isEmpty ? PSColors.textPlaceholder : PSColors.textPrimary))),
              const Icon(Icons.keyboard_arrow_down_rounded, color: PSColors.textMuted, size: 20),
            ]),
          ),
        ),
        const SizedBox(height: 32),
        PSLoadingButton(isLoading: _isSaving, label: 'Continue', onPressed: _save),
        const SizedBox(height: 20),
      ]),
    );
  }
}
