import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/theme.dart';
import '../../services/weekly_questions_service.dart';

class WeeklyQuestionsScreen extends StatefulWidget {
  const WeeklyQuestionsScreen({super.key});

  @override
  State<WeeklyQuestionsScreen> createState() => _WeeklyQuestionsScreenState();
}

class _WeeklyQuestionsScreenState extends State<WeeklyQuestionsScreen> {
  List<WeeklyQuestion> _questions = [];
  bool _loading = true;
  int _currentIndex = 0;
  final Map<String, int> _pendingAnswers = {};

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final questions = await WeeklyQuestionsService.getThisWeeksQuestions();
    if (mounted) {
      setState(() {
        _questions = questions;
        _loading = false;
        // Start at first unanswered question
        _currentIndex = questions.indexWhere((q) => !q.isAnswered);
        if (_currentIndex < 0) _currentIndex = 0;
      });
    }
  }

  Future<void> _saveAnswer(String questionId, int value) async {
    setState(() => _pendingAnswers[questionId] = value);
    await WeeklyQuestionsService.saveAnswer(questionId, value);
    
    // Move to next question or finish
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      // All done
      if (mounted) {
        _showCompletionDialog();
      }
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: PSColors.bgElevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 16),
            Text("This week's questions complete!",
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(fontSize: 20, color: PSColors.textPrimary)),
            const SizedBox(height: 8),
            Text('Your matches will be updated with your new answers.',
              textAlign: TextAlign.center,
              style: GoogleFonts.dmSans(fontSize: 14, color: PSColors.textMuted, height: 1.5)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text('Done', style: GoogleFonts.dmSans(color: PSColors.ember, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  String _getWeekLabel() {
    if (_questions.isEmpty) return '';
    final weekStart = _questions.first.weekStarting;
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return 'Week of ${months[weekStart.month - 1]} ${weekStart.day}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: PSColors.bgSurface,
        body: Center(child: CircularProgressIndicator(color: PSColors.ember)),
      );
    }

    final allAnswered = _questions.every((q) => q.isAnswered || _pendingAnswers.containsKey(q.id));
    
    if (allAnswered && _pendingAnswers.isEmpty) {
      return Scaffold(
        backgroundColor: PSColors.bgSurface,
        appBar: AppBar(
          backgroundColor: PSColors.bgSurface,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: PSColors.textMuted),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('✅', style: TextStyle(fontSize: 64)),
                const SizedBox(height: 24),
                Text("You're all caught up!",
                  style: GoogleFonts.playfairDisplay(fontSize: 24, color: PSColors.textPrimary)),
                const SizedBox(height: 12),
                Text('Check back next week for new questions.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(fontSize: 16, color: PSColors.textMuted)),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final currentValue = _pendingAnswers[question.id] ?? question.myAnswer ?? 50;

    return Scaffold(
      backgroundColor: PSColors.bgSurface,
      appBar: AppBar(
        backgroundColor: PSColors.bgSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: PSColors.textMuted),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(_getWeekLabel(), style: GoogleFonts.dmSans(color: PSColors.textMuted, fontSize: 14)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Progress dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_questions.length, (i) {
                  final answered = _questions[i].isAnswered || _pendingAnswers.containsKey(_questions[i].id);
                  final current = i == _currentIndex;
                  return Container(
                    width: current ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: answered
                          ? PSColors.ember
                          : current
                              ? PSColors.ember.withOpacity(0.5)
                              : PSColors.borderSubtle,
                    ),
                  );
                }),
              ),
              
              const Spacer(),
              
              // Question
              Text(
                question.question,
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 26,
                  color: PSColors.textPrimary,
                  height: 1.3,
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Slider
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          question.leftLabel,
                          style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted, fontStyle: FontStyle.italic),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          question.rightLabel,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.dmSans(fontSize: 13, color: PSColors.textMuted, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: PSColors.ember,
                      inactiveTrackColor: PSColors.bgInput,
                      thumbColor: PSColors.ember,
                      overlayColor: PSColors.ember.withOpacity(0.2),
                      trackHeight: 6,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
                    ),
                    child: Slider(
                      value: currentValue.toDouble(),
                      min: 0,
                      max: 100,
                      onChanged: (v) {
                        setState(() => _pendingAnswers[question.id] = v.round());
                      },
                    ),
                  ),
                ],
              ),
              
              const Spacer(),
              
              // Submit button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => _saveAnswer(question.id, _pendingAnswers[question.id] ?? currentValue),
                  child: Text(
                    _currentIndex < _questions.length - 1 ? 'Next Question' : 'Finish',
                    style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Skip button
              TextButton(
                onPressed: () {
                  if (_currentIndex < _questions.length - 1) {
                    setState(() => _currentIndex++);
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Text('Skip this one', style: GoogleFonts.dmSans(color: PSColors.textMuted)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
