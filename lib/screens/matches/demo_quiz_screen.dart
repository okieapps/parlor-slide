import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../models/spectrum_question.dart';
import '../../services/demo_service.dart';
import 'demo_matches_screen.dart';

/// Interactive demo: the viewer answers a few spectrum questions with sliders,
/// then sees demo matches scored against THEIR answers. No account/Firestore.
class DemoQuizScreen extends StatefulWidget {
  const DemoQuizScreen({super.key});

  @override
  State<DemoQuizScreen> createState() => _DemoQuizScreenState();
}

class _DemoQuizScreenState extends State<DemoQuizScreen> {
  late final List<SpectrumQuestion> _questions;
  final Map<String, double> _values = {};

  @override
  void initState() {
    super.initState();
    _questions = _pickQuiz();
    for (final q in _questions) {
      _values[q.id] = 50;
    }
  }

  List<SpectrumQuestion> _pickQuiz() {
    final picked = <SpectrumQuestion>[];
    for (final c in ['personality', 'social', 'values', 'relationships']) {
      final inCat = kTier1Questions.where((q) => q.category == c).toList();
      if (inCat.isNotEmpty) picked.add(inCat.first);
    }
    for (final c in ['personality', 'social']) {
      final inCat = kTier1Questions.where((q) => q.category == c).toList();
      if (inCat.length > 1) picked.add(inCat[1]);
    }
    return picked;
  }

  void _showResults() {
    final answers = <String, SpectrumAnswer>{};
    for (final q in kTier1Questions) {
      final v = (_values[q.id] ?? 50).round();
      answers[q.id] = SpectrumAnswer(questionId: q.id, value: v, skipped: false, answeredAt: DateTime.now());
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => DemoMatchesScreen(
        matches: DemoService.buildDemoMatches(myAnswers: answers),
        myAnswers: answers,
      )));
  }

  void _skip() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => DemoMatchesScreen(
        matches: DemoService.buildDemoMatches(),
        myAnswers: DemoService.myDemoAnswers,
      )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: PSColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Demo — Quick quiz', style: GoogleFonts.playfairDisplay(color: PSColors.textPrimary, fontSize: 20)),
        actions: [
          TextButton(onPressed: _skip, child: Text('Skip', style: GoogleFonts.dmSans(color: PSColors.textMuted))),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Text(
              'Slide to answer, then see who you match with. No account needed.',
              style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted, height: 1.4),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _questions.length,
              itemBuilder: (_, i) => _questionCard(_questions[i]),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _showResults,
                  child: const Text('See my matches →', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _questionCard(SpectrumQuestion q) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PSColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PSColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q.question, style: GoogleFonts.dmSans(fontSize: 15, color: PSColors.textPrimary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Slider(
            value: _values[q.id] ?? 50,
            min: 0,
            max: 100,
            activeColor: PSColors.ember,
            inactiveColor: PSColors.bgInput,
            onChanged: (v) => setState(() => _values[q.id] = v),
          ),
          Row(
            children: [
              Expanded(child: Text(q.leftLabel, style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted))),
              Expanded(child: Text(q.rightLabel, textAlign: TextAlign.right, style: GoogleFonts.dmSans(fontSize: 11, color: PSColors.textMuted))),
            ],
          ),
        ],
      ),
    );
  }
}
