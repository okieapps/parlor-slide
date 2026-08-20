import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/date_plan_service.dart';

class MyDatesScreen extends StatefulWidget {
  const MyDatesScreen({super.key});

  @override
  State<MyDatesScreen> createState() => _MyDatesScreenState();
}

class _MyDatesScreenState extends State<MyDatesScreen> {
  bool _loading = true;
  List<DatePlan> _plans = [];
  final Set<String> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plans = await PSDatePlanService.myPlans();
    if (!mounted) return;
    setState(() {
      _plans = plans;
      _loading = false;
    });
  }

  Future<void> _respond(DatePlan p, bool accept) async {
    setState(() => _busy.add(p.id));
    try {
      if (accept) {
        await PSDatePlanService.accept(p.id);
      } else {
        await PSDatePlanService.decline(p.id);
      }
      await _load();
      if (mounted) setState(() => _busy.remove(p.id));
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy.remove(p.id));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  String _timeLabel(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final ampm = t.hour < 12 ? 'AM' : 'PM';
    final m = t.minute.toString().padLeft(2, '0');
    return '${t.month}/${t.day}/${t.year} • $h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.background,
      appBar: AppBar(
        backgroundColor: PSColors.background,
        elevation: 0,
        title: Text('My dates', style: TextStyle(color: PSColors.cream, fontFamily: 'Playfair Display')),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: PSColors.cream),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: PSColors.ember))
          : _plans.isEmpty
              ? Center(
                  child: Text('No dates planned yet.', style: TextStyle(color: PSColors.textMuted)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _plans.length,
                  itemBuilder: (_, i) => _planCard(_plans[i]),
                ),
    );
  }

  Widget _planCard(DatePlan p) {
    final myUid = PSDatePlanService.currentUid;
    final iProposed = p.proposedBy == myUid;
    final busy = _busy.contains(p.id);

    Color statusColor;
    String statusText;
    switch (p.status) {
      case 'accepted':
        statusColor = PSColors.success;
        statusText = 'Accepted';
        break;
      case 'declined':
        statusColor = PSColors.error;
        statusText = 'Declined';
        break;
      default:
        statusColor = PSColors.copper;
        statusText = iProposed ? 'Waiting for reply' : 'Awaiting your reply';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PSColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(p.activity,
                    style: const TextStyle(color: PSColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text('with ${p.withName}', style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 13)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.schedule_rounded, color: PSColors.textMuted, size: 14),
            const SizedBox(width: 6),
            Text(_timeLabel(p.time), style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 13)),
          ]),
          if (p.place.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.place_outlined, color: PSColors.textMuted, size: 14),
              const SizedBox(width: 6),
              Expanded(child: Text(p.place, style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 13))),
            ]),
          ],
          if (p.status == 'proposed' && !iProposed) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: busy ? null : () => _respond(p, false),
                  child: const Text('Decline'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: busy ? null : () => _respond(p, true),
                  child: busy
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Accept'),
                ),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}
