import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/date_plan_service.dart';
import '../../services/five_star_life_service.dart';

class PlanDateScreen extends StatefulWidget {
  final String otherUid;
  final String otherName;
  const PlanDateScreen({super.key, required this.otherUid, required this.otherName});

  @override
  State<PlanDateScreen> createState() => _PlanDateScreenState();
}

class _PlanDateScreenState extends State<PlanDateScreen> {
  final TextEditingController _activityController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  DateTime _time = DateTime.now().add(const Duration(days: 1, hours: 2));
  List<String> _ideas = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadIdeas();
  }

  Future<void> _loadIdeas() async {
    final ideas = await FiveStarLifeService.suggestDateIdeas();
    if (!mounted) return;
    setState(() => _ideas = ideas);
  }

  @override
  void dispose() {
    _activityController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _time.isBefore(now) ? now : _time,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_time));
    if (!mounted) return;
    setState(() {
      _time = DateTime(date.year, date.month, date.day, t?.hour ?? _time.hour, t?.minute ?? _time.minute);
    });
  }

  Future<void> _propose() async {
    if (PSDatePlanService.currentUid == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This is a demo — sign up to send real date invites.')));
      return;
    }
    if (_activityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add an activity first.')),
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await PSDatePlanService.propose(
        otherUid: widget.otherUid,
        otherName: widget.otherName,
        activity: _activityController.text.trim(),
        place: _placeController.text.trim(),
        time: _time,
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Date proposed to ${widget.otherName}.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not propose the date. Try again.')),
      );
    }
  }

  String get _timeLabel {
    final h = _time.hour % 12 == 0 ? 12 : _time.hour % 12;
    final ampm = _time.hour < 12 ? 'AM' : 'PM';
    final m = _time.minute.toString().padLeft(2, '0');
    return '${_time.month}/${_time.day}/${_time.year}  •  $h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('Plan a date', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: PSColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (PSDatePlanService.currentUid == null) Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: PSColors.ember.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Text('Demo preview — sign up to actually send this.', style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.ember))),
          Text('with ${widget.otherName}', style: GoogleFonts.dmSans(color: PSColors.textMuted)),
          const SizedBox(height: 20),
          _label('Idea'),
          const SizedBox(height: 8),
          _field(_activityController, 'What do you want to do?'),
          if (_ideas.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _ideas
                  .map((idea) => ActionChip(
                        label: Text(idea, style: GoogleFonts.dmSans(fontSize: 12, color: PSColors.textPrimary)),
                        backgroundColor: PSColors.bgCard,
                        side: BorderSide(color: PSColors.borderSubtle),
                        onPressed: () => setState(() => _activityController.text = idea),
                      ))
                  .toList(),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Ideas from FiveStarLife (sample set — live suggestions coming soon)',
                  style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 11)),
            ),
          ],
          const SizedBox(height: 20),
          _label('Where'),
          const SizedBox(height: 8),
          _field(_placeController, 'Place or address (optional)'),
          const SizedBox(height: 20),
          _label('When'),
          const SizedBox(height: 8),
          _whenPicker(),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _sending ? null : _propose,
              child: _sending
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Propose date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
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
      onTap: _pickTime,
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
            Expanded(child: Text(_timeLabel, style: const TextStyle(color: PSColors.textPrimary))),
            Icon(Icons.chevron_right, color: PSColors.textMuted),
          ],
        ),
      ),
    );
  }
}
