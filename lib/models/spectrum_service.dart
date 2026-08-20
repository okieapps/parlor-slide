import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'spectrum_question.dart';

class SpectrumService {
  static final _db = FirebaseFirestore.instance;
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  // ─── Save a single answer ─────────────────────────────────────────────────
  static Future<void> saveAnswer(SpectrumAnswer answer) async {
    await _db
        .collection('answers')
        .doc(_uid)
        .collection('responses')
        .doc(answer.questionId)
        .set(answer.toMap());

    // Update completion count on user doc
    final responses = await _db
        .collection('answers')
        .doc(_uid)
        .collection('responses')
        .get();

    final answered = responses.docs.where((d) => d.data()['skipped'] == false).length;
    final skipped  = responses.docs.where((d) => d.data()['skipped'] == true).length;

    await _db.collection('users').doc(_uid).update({
      'questionsAnswered': answered,
      'questionsSkipped':  skipped,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ─── Load all answers for current user ───────────────────────────────────
  static Future<Map<String, SpectrumAnswer>> loadMyAnswers() async {
    final snap = await _db
        .collection('answers')
        .doc(_uid)
        .collection('responses')
        .get();

    final map = <String, SpectrumAnswer>{};
    for (final doc in snap.docs) {
      final d = doc.data();
      map[doc.id] = SpectrumAnswer(
        questionId:  doc.id,
        value:       (d['value'] as num?)?.toInt() ?? 50,
        skipped:     d['skipped'] as bool? ?? false,
        answeredAt:  DateTime.tryParse(d['answeredAt'] ?? '') ?? DateTime.now(),
      );
    }
    return map;
  }

  // ─── Load answers for another user (for profile viewing) ─────────────────
  static Future<Map<String, SpectrumAnswer>> loadUserAnswers(String uid) async {
    final snap = await _db
        .collection('answers')
        .doc(uid)
        .collection('responses')
        .get();

    final map = <String, SpectrumAnswer>{};
    for (final doc in snap.docs) {
      final d = doc.data();
      map[doc.id] = SpectrumAnswer(
        questionId:  doc.id,
        value:       (d['value'] as num?)?.toInt() ?? 50,
        skipped:     d['skipped'] as bool? ?? false,
        answeredAt:  DateTime.tryParse(d['answeredAt'] ?? '') ?? DateTime.now(),
      );
    }
    return map;
  }

  // ─── Calculate compatibility score between two users ─────────────────────
  static double calculateCompatibility(
    Map<String, SpectrumAnswer> myAnswers,
    Map<String, SpectrumAnswer> theirAnswers,
  ) {
    final commonIds = myAnswers.keys
        .where((id) => theirAnswers.containsKey(id))
        .where((id) => !myAnswers[id]!.skipped && !theirAnswers[id]!.skipped)
        .toList();

    if (commonIds.isEmpty) return 0.0;

    double totalScore = 0;
    for (final id in commonIds) {
      final diff = (myAnswers[id]!.value - theirAnswers[id]!.value).abs();
      totalScore += (100 - diff) / 100;
    }

    return (totalScore / commonIds.length) * 100;
  }
}
