import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/spectrum_question.dart';

class WeeklyQuestion {
  final String id;
  final String question;
  final String leftLabel;
  final String rightLabel;
  final String category;
  final DateTime weekStarting;
  final bool isAnswered;
  final int? myAnswer;

  const WeeklyQuestion({
    required this.id,
    required this.question,
    required this.leftLabel,
    required this.rightLabel,
    required this.category,
    required this.weekStarting,
    this.isAnswered = false,
    this.myAnswer,
  });
}

class WeeklyQuestionsService {
  static final _firestore = FirebaseFirestore.instance;

  // Get the start of the current week (Monday)
  static DateTime _getWeekStart() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return DateTime(monday.year, monday.month, monday.day);
  }

  // Get this week's questions (3 per week)
  static Future<List<WeeklyQuestion>> getThisWeeksQuestions() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final weekStart = _getWeekStart();
    final weekKey = '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';

    // Get user's answered questions for this week
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final weeklyAnswers = Map<String, int>.from(userDoc.data()?['weeklyAnswers']?[weekKey] ?? {});

    // Pick 3 questions deterministically based on week
    final weekNumber = weekStart.difference(DateTime(2024, 1, 1)).inDays ~/ 7;
    final questionIndices = [
      weekNumber * 3 % kTier1Questions.length,
      (weekNumber * 3 + 1) % kTier1Questions.length,
      (weekNumber * 3 + 2) % kTier1Questions.length,
    ];

    return questionIndices.map((i) {
      final q = kTier1Questions[i];
      return WeeklyQuestion(
        id: q.id,
        question: q.question,
        leftLabel: q.leftLabel,
        rightLabel: q.rightLabel,
        category: q.category,
        weekStarting: weekStart,
        isAnswered: weeklyAnswers.containsKey(q.id),
        myAnswer: weeklyAnswers[q.id],
      );
    }).toList();
  }

  // Get unanswered count for badge
  static Future<int> getUnansweredCount() async {
    final questions = await getThisWeeksQuestions();
    return questions.where((q) => !q.isAnswered).length;
  }

  // Save an answer
  static Future<void> saveAnswer(String questionId, int value) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final weekStart = _getWeekStart();
    final weekKey = '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';

    await _firestore.collection('users').doc(uid).set({
      'weeklyAnswers': {
        weekKey: {questionId: value}
      }
    }, SetOptions(merge: true));

    // Also save to regular answers
    await _firestore.collection('users').doc(uid).collection('answers').doc(questionId).set({
      'value': value,
      'skipped': false,
      'answeredAt': FieldValue.serverTimestamp(),
    });
  }

  // Get past weeks the user hasn't completed
  static Future<List<DateTime>> getMissedWeeks() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final userDoc = await _firestore.collection('users').doc(uid).get();
    final weeklyAnswers = Map<String, dynamic>.from(userDoc.data()?['weeklyAnswers'] ?? {});
    final userCreated = (userDoc.data()?['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    final missedWeeks = <DateTime>[];
    var checkWeek = _getWeekStart();
    
    // Go back up to 4 weeks
    for (var i = 0; i < 4; i++) {
      if (checkWeek.isBefore(userCreated)) break;
      
      final weekKey = '${checkWeek.year}-${checkWeek.month.toString().padLeft(2, '0')}-${checkWeek.day.toString().padLeft(2, '0')}';
      final answers = weeklyAnswers[weekKey] as Map<String, dynamic>?;
      
      if (answers == null || answers.length < 3) {
        if (i > 0) missedWeeks.add(checkWeek); // Don't include current week
      }
      
      checkWeek = checkWeek.subtract(const Duration(days: 7));
    }

    return missedWeeks;
  }
}
