import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/safety_service.dart';
import '../../services/profile_service.dart';

/// "Share My Date" — lets a user store trusted contacts and copy a pre-filled
/// safety check-in message to send before a date.
class ShareMyDateScreen extends StatefulWidget {
  const ShareMyDateScreen({super.key});

  @override
  State<ShareMyDateScreen> createState() => _ShareMyDateScreenState();
}

class _ShareMyDateScreenState extends State<ShareMyDateScreen> {
  final TextEditingController _withController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  DateTime _when = DateTime.now().add(const Duration(hours: 2));
  List<TrustedContact> _contacts = [];
  String _userName = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final contacts = await PSSafetyService.loadContacts();
    final profile = await PSProfileService.loadProfile();
    if (!mounted) return;
    setState(() {
      _contacts = contacts;
      _userName = (profile['firstName'] ?? '').toString();
      _loading = false;
    });
  }

  @override
  void dispose() {
    _withController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _when.isBefore(now) ? now : _when,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (!mounted) return;
    setState(() {
      _when = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _when.hour,
        time?.minute ?? _when.minute,
      );
    });
  }

  Future<void> _addContact() async {
    final nameCtl = TextEditingController();
    final phoneCtl = TextEditingController();
    final result = await showDialog<TrustedContact>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PSColors.bgSurface,
        title: Text('Add trusted contact', style: TextStyle(color: PSColors.cream)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtl,
              style: const TextStyle(color: PSColors.textPrimary),
              decoration: const InputDecoration(hintText: 'Name'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtl,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: PSColors.textPrimary),
              decoration: const InputDecoration(hintText: 'Phone number'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: PSColors.textMuted)),
          ),
          TextButton(
            onPressed: () {
              if (nameCtl.text.trim().isEmpty) return;
              Navigator.pop(
                ctx,
                TrustedContact(name: nameCtl.text.trim(), phone: phoneCtl.text.trim()),
              );
            },
            child: Text('Add', style: TextStyle(color: PSColors.copper)),
          ),
        ],
      ),
    );
    if (result != null) {
      final updated = [..._contacts, result];
      setState(() => _contacts = updated);
      await PSSafetyService.saveContacts(updated);
    }
  }

  Future<void> _removeContact(int index) async {
    final updated = [..._contacts]..removeAt(index);
    setState(() => _contacts = updated);
    await PSSafetyService.saveContacts(updated);
  }

  Future<void> _copyMessage() async {
    final msg = PSSafetyService.buildCheckInMessage(
      userName: _userName,
      withWhom: _withController.text,
      location: _locationController.text,
      when: _when,
    );
    await Clipboard.setData(ClipboardData(text: msg));
    await PSSafetyService.logCheckIn(
      withWhom: _withController.text.trim(),
      location: _locationController.text.trim(),
      when: _when,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-in copied — paste it to your contact in Messages.')),
    );
  }

  String get _whenLabel {
    final hour12 = _when.hour % 12 == 0 ? 12 : _when.hour % 12;
    final ampm = _when.hour < 12 ? 'AM' : 'PM';
    final min = _when.minute.toString().padLeft(2, '0');
    return '${_when.month}/${_when.day}/${_when.year}  •  $hour12:$min $ampm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('Share My Date', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: PSColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: PSColors.ember))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Let someone you trust know where you\'ll be. We\'ll build a check-in message you can send before heading out.',
                  style: GoogleFonts.dmSans(color: PSColors.textMuted, height: 1.5),
                ),
                const SizedBox(height: 24),
                _label('Trusted contacts'),
                const SizedBox(height: 8),
                ..._contacts.asMap().entries.map((e) => _contactTile(e.key, e.value)),
                _addContactButton(),
                const SizedBox(height: 24),
                _label('Date details'),
                const SizedBox(height: 8),
                _field(_withController, 'Who are you meeting?'),
                const SizedBox(height: 12),
                _field(_locationController, 'Where? (place or address)'),
                const SizedBox(height: 12),
                _whenPicker(),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _copyMessage,
                    icon: const Icon(Icons.copy_rounded, size: 20),
                    label: const Text('Copy check-in message', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tip: paste it into a text to your contact. Automatic sending is coming soon.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 40),
              ],
            ),
    );
  }

  Widget _label(String text) =>
      Text(text, style: TextStyle(color: PSColors.copper, fontSize: 14, fontWeight: FontWeight.w600));

  Widget _field(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: PSColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: PSColors.textPlaceholder),
        filled: true,
        fillColor: PSColors.bgInput,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: PSColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: PSColors.borderSubtle),
        ),
      ),
    );
  }

  Widget _whenPicker() {
    return InkWell(
      onTap: _pickWhen,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: PSColors.bgInput,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: PSColors.borderSubtle),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule_rounded, color: PSColors.textMuted, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(_whenLabel, style: const TextStyle(color: PSColors.textPrimary))),
            Icon(Icons.chevron_right, color: PSColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _contactTile(int index, TrustedContact c) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PSColors.borderSubtle),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline_rounded, color: PSColors.ember, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.name, style: const TextStyle(color: PSColors.textPrimary, fontWeight: FontWeight.w600)),
                if (c.phone.isNotEmpty)
                  Text(c.phone, style: TextStyle(color: PSColors.textMuted, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close_rounded, color: PSColors.textMuted, size: 18),
            onPressed: () => _removeContact(index),
          ),
        ],
      ),
    );
  }

  Widget _addContactButton() {
    return TextButton.icon(
      onPressed: _addContact,
      icon: const Icon(Icons.add_rounded, color: PSColors.copper, size: 20),
      label: Text('Add contact', style: TextStyle(color: PSColors.copper)),
    );
  }
}
