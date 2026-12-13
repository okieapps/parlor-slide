import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../../services/twilio_service.dart';
import 'phone_otp_screen.dart';

class PhoneEntryScreen extends StatefulWidget {
  final bool isNewUser;
  const PhoneEntryScreen({super.key, required this.isNewUser});

  @override
  State<PhoneEntryScreen> createState() => _PhoneEntryScreenState();
}

class _PhoneEntryScreenState extends State<PhoneEntryScreen> {
  final _formKey     = GlobalKey<FormState>();
  final _firstCtrl   = TextEditingController();
  final _lastCtrl    = TextEditingController();
  final _phoneCtrl   = TextEditingController();
  final _emailCtrl   = TextEditingController();
  final _dobCtrl     = TextEditingController();

  bool _rememberMe   = true;
  bool _ageConfirmed = false;
  bool _isLoading    = false;
  String _countryCode = '+1';
  DateTime? _dob;

  @override
  void dispose() {
    _firstCtrl.dispose(); _lastCtrl.dispose(); _phoneCtrl.dispose();
    _emailCtrl.dispose(); _dobCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 26),
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year - 18, now.month, now.day),
      helpText: 'Your date of birth',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: PSColors.ember,
            onPrimary: Color(0xFF2A1206),
            surface: PSColors.bgElevated,
            onSurface: PSColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _dob = picked;
        _dobCtrl.text =
            '${picked.month.toString().padLeft(2,'0')} / '
            '${picked.day.toString().padLeft(2,'0')} / '
            '${picked.year}';
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.isNewUser && !_ageConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please confirm you are 18 or older to continue.')));
      return;
    }
    final phone = '$_countryCode${_phoneCtrl.text.replaceAll(RegExp(r'\D'), '')}';
    setState(() => _isLoading = true);
    final result = await PSVerifyService.sendOtp(phone);
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (result.success) {
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PhoneOtpScreen(
          phoneE164:    phone,
          displayPhone: '$_countryCode ${_phoneCtrl.text}',
          firstName:    _firstCtrl.text.trim(),
          lastName:     _lastCtrl.text.trim(),
          email:        _emailCtrl.text.trim(),
          rememberMe:   _rememberMe,
          isNewUser:    widget.isNewUser,
          dob:          _dob,
          ageConfirmed: _ageConfirmed,
        ),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Something went wrong')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: PSStepIndicator(total: 3, current: 0)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  PSBackButton(onTap: () => Navigator.pop(context)),
                  const SizedBox(height: 22),
                  Text(
                    widget.isNewUser ? "Let's get started" : 'Welcome back',
                    style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                    widget.isNewUser
                        ? 'A few details to get you set up'
                        : 'Enter your phone number to sign in',
                    style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 28),

                  // ── Name (register only)
                  if (widget.isNewUser) ...[
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const PSFieldLabel('First name'),
                        TextFormField(
                          controller: _firstCtrl,
                          textCapitalization: TextCapitalization.words,
                          style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
                          decoration: const InputDecoration(hintText: 'Alex'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ])),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const PSFieldLabel('Last name'),
                        TextFormField(
                          controller: _lastCtrl,
                          textCapitalization: TextCapitalization.words,
                          style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
                          decoration: const InputDecoration(hintText: 'Kim'),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                        ),
                      ])),
                    ]),
                    const SizedBox(height: 16),

                    // ── DOB
                    const PSFieldLabel('Date of birth'),
                    TextFormField(
                      controller: _dobCtrl,
                      readOnly: true,
                      onTap: _pickDob,
                      style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'MM / DD / YYYY',
                        suffixIcon: Icon(Icons.calendar_today_outlined,
                            size: 16, color: PSColors.textMuted)),
                      validator: (_) => _dob == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Phone
                  const PSFieldLabel('Phone number'),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    GestureDetector(
                      onTap: _showCountryPicker,
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: PSColors.bgInput,
                          border: Border.all(color: PSColors.borderSubtle),
                          borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: Text('🇺🇸 $_countryCode',
                          style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [_USPhoneFormatter()],
                      style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
                      decoration: const InputDecoration(hintText: '(555) 000-0000'),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        if (v.replaceAll(RegExp(r'\D'), '').length < 10) return 'Invalid number';
                        return null;
                      },
                    )),
                  ]),

                  // ── Optional email (register only)
                  if (widget.isNewUser) ...[
                    const PSLabeledDivider('optional'),
                    const PSFieldLabel('Email address'),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                        helperText: 'Enables email login and account recovery',
                        helperStyle: TextStyle(color: PSColors.textMuted, fontSize: 11),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return null;
                        if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Invalid email';
                        return null;
                      },
                    ),
                  ],

                  const SizedBox(height: 20),

                  // ── Age confirmation (register only)
                  if (widget.isNewUser) ...[
                    PSCheckboxRow(
                      value: _ageConfirmed,
                      label: 'I confirm I am 18 years of age or older',
                      onChanged: (v) => setState(() => _ageConfirmed = v ?? false),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // ── Remember me
                  PSCheckboxRow(
                    value: _rememberMe,
                    label: 'Remember me on this device',
                    onChanged: (v) => setState(() => _rememberMe = v ?? false),
                  ),

                  const SizedBox(height: 28),

                  PSLoadingButton(
                    isLoading: _isLoading,
                    label: 'Send verification code',
                    onPressed: _submit,
                  ),

                  const SizedBox(height: 14),
                  Center(child: Text(
                    "We'll text a 6-digit code to verify your number",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textMuted))),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => _CountrySheet(
        selected: _countryCode,
        onSelect: (c) => setState(() => _countryCode = c),
      ),
    );
  }
}

// ─── Country Sheet ─────────────────────────────────────────────────────────

class _CountrySheet extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelect;
  const _CountrySheet({required this.selected, required this.onSelect});

  static const _list = [
    ('🇺🇸', 'United States', '+1'), ('🇬🇧', 'United Kingdom', '+44'),
    ('🇨🇦', 'Canada', '+1'),        ('🇦🇺', 'Australia', '+61'),
    ('🇩🇪', 'Germany', '+49'),      ('🇫🇷', 'France', '+33'),
    ('🇯🇵', 'Japan', '+81'),        ('🇧🇷', 'Brazil', '+55'),
    ('🇮🇳', 'India', '+91'),        ('🇲🇽', 'Mexico', '+52'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Text('Select country',
          style: GoogleFonts.dmSans(
            fontSize: 16, fontWeight: FontWeight.w500, color: PSColors.textPrimary))),
      const Divider(color: PSColors.borderSubtle, height: 1),
      ..._list.map((c) => ListTile(
        leading: Text(c.$1, style: const TextStyle(fontSize: 22)),
        title: Text(c.$2, style: GoogleFonts.dmSans(color: PSColors.textPrimary, fontSize: 15)),
        trailing: Text(c.$3, style: GoogleFonts.dmSans(color: PSColors.textSecondary, fontSize: 14)),
        tileColor: PSColors.bgElevated,
        onTap: () { onSelect(c.$3); Navigator.pop(context); },
      )),
      const SizedBox(height: 16),
    ]);
  }
}

// ─── Phone Formatter ────────────────────────────────────────────────────────

class _USPhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(_, TextEditingValue next) {
    final digits = next.text.replaceAll(RegExp(r'\D'), '');
    final buf = StringBuffer();
    for (int i = 0; i < digits.length && i < 10; i++) {
      if (i == 0) buf.write('(');
      if (i == 3) buf.write(') ');
      if (i == 6) buf.write('-');
      buf.write(digits[i]);
    }
    final text = buf.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
