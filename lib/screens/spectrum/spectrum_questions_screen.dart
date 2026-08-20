import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../models/spectrum_question.dart';
import '../../models/spectrum_service.dart';
import '../../services/purchase_service.dart';
import '../../services/weekly_questions_service.dart';
import 'spectrum_slider_screen.dart';
import 'weekly_questions_screen.dart';

class SpectrumQuestionsScreen extends StatefulWidget {
  const SpectrumQuestionsScreen({super.key});
  @override
  State<SpectrumQuestionsScreen> createState() => _SpectrumQuestionsScreenState();
}

class _SpectrumQuestionsScreenState extends State<SpectrumQuestionsScreen> {
  Map<String, SpectrumAnswer> _answers = {};
  bool _loading = true;
  int _weeklyUnanswered = 0;

  @override
  void initState() { super.initState(); _loadAnswers(); _loadWeeklyCount(); }

  Future<void> _loadAnswers() async {
    final answers = await SpectrumService.loadMyAnswers();
    if (mounted) setState(() { _answers = answers; _loading = false; });
  }

  Future<void> _loadWeeklyCount() async {
    final count = await WeeklyQuestionsService.getUnansweredCount();
    if (mounted) setState(() => _weeklyUnanswered = count);
  }

  int _answeredCount(List<SpectrumQuestion> questions) =>
      questions.where((q) => _answers[q.id] != null && !_answers[q.id]!.skipped).length;

  bool get _parlor1Complete => _answeredCount(kTier1Questions) == kTier1Questions.length;
  bool get _tier2Complete => _answeredCount(kTier2Questions) == kTier2Questions.length;
  bool get _hasStudy => PSPurchaseService.hasStudy;
  bool get _hasChaise => PSPurchaseService.hasChaise;

  Future<void> _openQuestion(SpectrumQuestion q, List<SpectrumQuestion> tierQuestions) async {
    final startIndex = tierQuestions.indexOf(q);
    await Navigator.of(context).push(PageRouteBuilder(
      pageBuilder: (_, __, ___) => SpectrumSliderScreen(
        questions: tierQuestions,
        existingAnswers: _answers,
        initialIndex: startIndex,
        onAnswered: (answer) => setState(() => _answers[answer.questionId] = answer),
        onAllDone: () {
          Navigator.of(context).pop();
          _onTierComplete(tierQuestions);
        },
      ),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ));
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
    await _loadAnswers();
  }

  void _onTierComplete(List<SpectrumQuestion> questions) {
    final tier = questions.first.tier;
    String message = tier == 1
        ? "The Parlor is complete! You can now unlock The Study for deeper questions."
        : tier == 2
            ? "The Study is complete! You can now unlock The Chaise."
            : "Your spectrum is complete! Time to see your matches.";
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: PSColors.bgElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text("Room complete! 🎉",
        style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
      content: Text(message,
        style: GoogleFonts.dmSans(color: PSColors.textSecondary, fontSize: 14, height: 1.6)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: Text("Done", style: GoogleFonts.dmSans(color: PSColors.ember, fontWeight: FontWeight.w500))),
      ],
    ));
  }

  void _showUpgradePrompt(String room, String productId) {
    final price = PSPurchaseService.priceFor(productId,
      productId.contains('study') ? '\$4.99/mo' : '\$9.99/mo');
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: PSColors.bgElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Unlock $room',
        style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
      content: Text(
        'Go deeper with $room for $price. Answer more intimate questions and find stronger matches.',
        style: GoogleFonts.dmSans(color: PSColors.textSecondary, fontSize: 14, height: 1.6)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: Text('Not yet', style: GoogleFonts.dmSans(color: PSColors.textMuted))),
        TextButton(
          onPressed: () async {
            Navigator.pop(ctx);
            await PSPurchaseService.purchase(productId);
            if (mounted) setState(() {});
          },
          child: Text('Unlock for $price',
            style: GoogleFonts.dmSans(color: PSColors.ember, fontWeight: FontWeight.w600))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(
      backgroundColor: PSColors.bgSurface,
      body: Center(child: CircularProgressIndicator(color: PSColors.ember)));

    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: PSColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context)),
        title: Text("My Rooms",
          style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w400)),
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 40), children: [
        // Weekly questions banner
        if (_weeklyUnanswered > 0)
          GestureDetector(
            onTap: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const WeeklyQuestionsScreen()));
              _loadWeeklyCount();
            },
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [PSColors.ember.withOpacity(0.2), PSColors.ember.withOpacity(0.1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: PSColors.ember.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: PSColors.ember,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text('$_weeklyUnanswered', style: GoogleFonts.playfairDisplay(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("This week's questions", style: GoogleFonts.playfairDisplay(fontSize: 16, color: PSColors.textPrimary)),
                        Text('$_weeklyUnanswered new questions to answer', style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, color: PSColors.ember, size: 16),
                ],
              ),
            ),
          ),
        _RoomSection(
          icon: "🕯️", name: "The Parlor", tier: 1,
          questions: kTier1Questions, answers: _answers,
          unlocked: true, complete: _parlor1Complete,
          onTap: (q) => _openQuestion(q, kTier1Questions),
          onUnlock: null,
        ),
        _RoomSection(
          icon: "📖", name: "The Study", tier: 2,
          questions: kTier2Questions, answers: _answers,
          unlocked: _hasStudy, complete: _tier2Complete,
          prerequisiteComplete: _parlor1Complete,
          subscriptionPrice: PSPurchaseService.priceFor("com.parlorslide.app.study.monthly", "\$4.99/mo"),
          onTap: (q) => _openQuestion(q, kTier2Questions),
          onUnlock: () => _showUpgradePrompt("The Study", "com.parlorslide.app.study.monthly"),
        ),
        _RoomSection(
          icon: "🛋️", name: "The Chaise", tier: 3,
          questions: kTier3Questions, answers: _answers,
          unlocked: _hasChaise, complete: false,
          prerequisiteComplete: _tier2Complete,
          subscriptionPrice: PSPurchaseService.priceFor("com.parlorslide.app.chaise.monthly", "\$9.99/mo"),
          onTap: (q) => _openQuestion(q, kTier3Questions),
          onUnlock: () => _showUpgradePrompt("The Chaise", "com.parlorslide.app.chaise.monthly"),
        ),
      ]),
    );
  }
}

class _RoomSection extends StatelessWidget {
  final String icon;
  final String name;
  final int tier;
  final List<SpectrumQuestion> questions;
  final Map<String, SpectrumAnswer> answers;
  final bool unlocked;
  final bool complete;
  final bool prerequisiteComplete;
  final String? subscriptionPrice;
  final void Function(SpectrumQuestion q) onTap;
  final VoidCallback? onUnlock;

  const _RoomSection({
    required this.icon, required this.name, required this.tier,
    required this.questions, required this.answers,
    required this.unlocked, required this.complete,
    this.prerequisiteComplete = true,
    this.subscriptionPrice,
    required this.onTap, required this.onUnlock,
  });

  int get _answered => questions.where((q) => answers[q.id] != null && !answers[q.id]!.skipped).length;

  @override
  Widget build(BuildContext context) {
    final canUnlock = !unlocked && prerequisiteComplete;
    final locked = !unlocked;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Room header
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 10),
        child: Row(children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name, style: GoogleFonts.playfairDisplay(
              fontSize: 20, color: locked ? PSColors.textMuted : PSColors.textPrimary,
              fontWeight: FontWeight.w400)),
            Text(locked
                ? canUnlock
                    ? "Complete The Parlor first" == name ? "" : "Unlock for $subscriptionPrice"
                    : "Complete previous room first"
                : complete
                    ? "Complete — ${questions.length}/${questions.length}"
                    : "$_answered/${questions.length} answered",
              style: GoogleFonts.dmSans(fontSize: 13,
                color: complete ? const Color(0xFF80CBC4) : PSColors.textSecondary)),
          ])),
          if (complete)
            const Icon(Icons.check_circle_rounded, color: Color(0xFF80CBC4), size: 20)
          else if (locked && canUnlock)
            GestureDetector(
              onTap: onUnlock,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: PSColors.ember.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: PSColors.ember.withOpacity(0.4))),
                child: Text("Unlock",
                  style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.ember, fontWeight: FontWeight.w600))))
          else if (locked)
            const Icon(Icons.lock_outline_rounded, color: PSColors.textMuted, size: 20),
          // Progress indicator
          if (!locked) ...[
            const SizedBox(width: 10),
            SizedBox(width: 48, child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _answered / questions.length,
                backgroundColor: PSColors.bgCard,
                valueColor: const AlwaysStoppedAnimation(PSColors.ember),
                minHeight: 4))),
          ],
        ]),
      ),

      if (locked && !canUnlock)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PSColors.bgCard, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PSColors.borderSubtle)),
            child: Row(children: [
              const Icon(Icons.lock_outline_rounded, color: PSColors.textMuted, size: 18),
              const SizedBox(width: 10),
              Expanded(child: Text(
                "Answer all ${tier == 2 ? "Parlor" : "Study"} questions to unlock $name",
                style: GoogleFonts.dmSans(fontSize: 15, color: PSColors.textSecondary, height: 1.6))),
            ])))
      else if (locked && canUnlock)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: PSColors.ember.withOpacity(0.05), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: PSColors.ember.withOpacity(0.2))),
            child: Row(children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 10),
              Expanded(child: Text(
                "You've completed The Parlor! Unlock $name for $subscriptionPrice to go deeper.",
                style: GoogleFonts.dmSans(fontSize: 15, color: PSColors.textPrimary, height: 1.6))),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onUnlock,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: PSColors.ember, borderRadius: BorderRadius.circular(16)),
                  child: Text("Unlock", style: GoogleFonts.dmSans(
                    fontSize: 12, color: const Color(0xFF2A1206), fontWeight: FontWeight.w700)))),
            ])))
      else
        // Question list
        ...questions.map((q) {
          final answer = answers[q.id];
          final answered = answer != null && !answer.skipped;
          final skipped = answer?.skipped == true;
          return GestureDetector(
            onTap: () => onTap(q),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: answered ? PSColors.bgCard : PSColors.bgInput,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: answered ? PSColors.ember.withOpacity(0.3) : PSColors.borderSubtle)),
              child: Row(children: [
                Expanded(child: Text(q.question,
                  style: GoogleFonts.dmSans(fontSize: 14,
                    color: answered ? PSColors.textPrimary : PSColors.textSecondary))),
                const SizedBox(width: 8),
                if (answered)
                  const Icon(Icons.check_circle_rounded, color: PSColors.ember, size: 18)
                else if (skipped)
                  const Icon(Icons.remove_circle_outline_rounded, color: PSColors.textMuted, size: 18)
                else
                  const Icon(Icons.chevron_right_rounded, color: PSColors.textMuted, size: 18),
              ]),
            ));
        }),

      const SizedBox(height: 8),
      const Divider(color: PSColors.borderSubtle, indent: 16, endIndent: 16),
    ]);
  }
}
