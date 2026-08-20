import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/profile_service.dart';

class ProfileDetailsScreen extends StatefulWidget {
  final String city;
  final String height;
  final String gender;
  final String lookingFor;
  final void Function(String city, String height, String gender, String lookingFor) onChanged;
  final VoidCallback onNext;
  const ProfileDetailsScreen({super.key, required this.city, required this.height,
    required this.gender, required this.lookingFor,
    required this.onChanged, required this.onNext});

  @override
  State<ProfileDetailsScreen> createState() => _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends State<ProfileDetailsScreen> {
  late TextEditingController _cityCtrl;
  bool _isSaving = false;
  String _selectedHeight = '';
  String _selectedGender = '';
  String _selectedLookingFor = '';

  static const List<String> _heights = [
    "4'10\"", "4'11\"", "5'0\"", "5'1\"", "5'2\"", "5'3\"", "5'4\"", "5'5\"",
    "5'6\"", "5'7\"", "5'8\"", "5'9\"", "5'10\"", "5'11\"",
    "6'0\"", "6'1\"", "6'2\"", "6'3\"", "6'4\"", "6'5\"", "6'6\"", "6'7\"",
  ];

  @override
  void initState() {
    super.initState();
    _cityCtrl = TextEditingController(text: widget.city);
    _selectedHeight = widget.height;
    _selectedGender = widget.gender;
    _selectedLookingFor = widget.lookingFor;
  }

  @override
  void dispose() { _cityCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    widget.onChanged(_cityCtrl.text.trim(), _selectedHeight, _selectedGender, _selectedLookingFor);
    await PSProfileService.saveProfileData({
      'city': _cityCtrl.text.trim(),
      'height': _selectedHeight,
      'gender': _selectedGender,
      'lookingFor': _selectedLookingFor,
    });
    setState(() => _isSaving = false);
    widget.onNext();
  }

  void _showHeightPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: PSColors.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
        Container(margin: const EdgeInsets.only(top: 12, bottom: 8), width: 36, height: 4,
          decoration: BoxDecoration(color: PSColors.borderDefault, borderRadius: BorderRadius.circular(2))),
        Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Text('Select height', style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w500, color: PSColors.textPrimary))),
        const Divider(color: PSColors.borderSubtle, height: 1),
        SizedBox(height: 300,
          child: ListView.builder(
            itemCount: _heights.length,
            itemBuilder: (_, i) {
              final h = _heights[i];
              final selected = h == _selectedHeight;
              return ListTile(
                title: Text(h, style: GoogleFonts.dmSans(
                  color: selected ? PSColors.ember : PSColors.textPrimary,
                  fontWeight: selected ? FontWeight.w500 : FontWeight.w400, fontSize: 15)),
                trailing: selected ? const Icon(Icons.check_rounded, color: PSColors.ember, size: 18) : null,
                tileColor: PSColors.bgElevated,
                onTap: () { setState(() => _selectedHeight = h); Navigator.pop(context); });
            })),
        const SizedBox(height: 16),
      ]));
  }

  Widget _genderButton(String label) {
    final selected = _selectedGender == label;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _selectedGender = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? PSColors.ember.withOpacity(0.15) : PSColors.bgInput,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? PSColors.ember : PSColors.borderSubtle, width: selected ? 1.5 : 1)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (selected) const Icon(Icons.check_rounded, color: PSColors.ember, size: 16),
          if (selected) const SizedBox(width: 6),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? PSColors.ember : PSColors.textPrimary)),
        ]),
      )));
  }

  Widget _lookingForButton(String label) {
    final selected = _selectedLookingFor == label;
    return Expanded(child: GestureDetector(
      onTap: () => setState(() => _selectedLookingFor = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? PSColors.ember.withOpacity(0.15) : PSColors.bgInput,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? PSColors.ember : PSColors.borderSubtle, width: selected ? 1.5 : 1)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (selected) const Icon(Icons.check_rounded, color: PSColors.ember, size: 16),
          if (selected) const SizedBox(width: 6),
          Text(label, style: GoogleFonts.dmSans(
            fontSize: 15, fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? PSColors.ember : PSColors.textPrimary)),
        ]),
      )));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('A few more details', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text('These help people find you and know what to expect.', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 28),

        const PSFieldLabel('I am a'),
        Row(children: [
          _genderButton('Man'),
          const SizedBox(width: 12),
          _genderButton('Woman'),
        ]),
        const SizedBox(height: 24),

        const PSFieldLabel('Looking for'),
        Row(children: [
          _lookingForButton('Men'),
          const SizedBox(width: 12),
          _lookingForButton('Women'),
        ]),
        const SizedBox(height: 24),

        const PSFieldLabel('City'),
        TextFormField(
          controller: _cityCtrl,
          textCapitalization: TextCapitalization.words,
          style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
          decoration: const InputDecoration(
            hintText: 'e.g. Oklahoma City, Edmond...',
            prefixIcon: Icon(Icons.location_on_outlined, color: PSColors.textMuted, size: 18)),
        ),
        const SizedBox(height: 24),

        const PSFieldLabel('Height'),
        GestureDetector(
          onTap: _showHeightPicker,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: PSColors.bgInput, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: PSColors.borderSubtle)),
            child: Row(children: [
              Expanded(child: Text(
                _selectedHeight.isEmpty ? 'Select your height' : _selectedHeight,
                style: GoogleFonts.dmSans(fontSize: 15,
                  color: _selectedHeight.isEmpty ? PSColors.textPlaceholder : PSColors.textPrimary))),
              const Icon(Icons.keyboard_arrow_down_rounded, color: PSColors.textMuted, size: 20),
            ]),
          ),
        ),
        const SizedBox(height: 40),
        PSLoadingButton(isLoading: _isSaving, label: 'Continue', onPressed: _save),
        const SizedBox(height: 20),
      ]),
    );
  }
}
