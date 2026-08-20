import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatePlan {
  final String id;
  final List<String> participants;
  final String proposedBy;
  final String withName;
  final String activity;
  final String place;
  final DateTime time;
  final String status; // proposed | accepted | declined

  const DatePlan({
    required this.id,
    required this.participants,
    required this.proposedBy,
    required this.withName,
    required this.activity,
    required this.place,
    required this.time,
    required this.status,
  });

  factory DatePlan.fromDoc(String id, Map<String, dynamic> m) => DatePlan(
        id: id,
        participants: ((m['participants'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
        proposedBy: (m['proposedBy'] ?? '').toString(),
        withName: (m['withName'] ?? '').toString(),
        activity: (m['activity'] ?? '').toString(),
        place: (m['place'] ?? '').toString(),
        time: (m['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
        status: (m['status'] ?? 'proposed').toString(),
      );
}

class PSDatePlanService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  static Future<void> propose({
    required String otherUid,
    required String otherName,
    required String activity,
    required String place,
    required DateTime time,
  }) async {
    final uid = currentUid;
    if (uid == null) throw Exception('Not logged in');

    String myName = '';
    try {
      final me = await _db.collection('users').doc(uid).get();
      myName = (me.data()?['firstName'] ?? '').toString();
    } catch (_) {}

    await _db.collection('datePlans').add({
      'participants': [uid, otherUid],
      'proposedBy': uid,
      'withName': otherName,
      'names': {uid: myName, otherUid: otherName},
      'activity': activity,
      'place': place,
      'time': Timestamp.fromDate(time),
      'status': 'proposed',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<List<DatePlan>> myPlans() async {
    final uid = currentUid;
    if (uid == null) return [];
    final snap = await _db
        .collection('datePlans')
        .where('participants', arrayContains: uid)
        .get();
    final plans = snap.docs.map((d) {
      final m = d.data();
      final names = Map<String, dynamic>.from(m['names'] ?? const {});
      final participants = ((m['participants'] as List?) ?? const []);
      final otherUid = participants.firstWhere((p) => p != uid, orElse: () => '');
      final displayName = (names[otherUid] ?? m['withName'] ?? '').toString();
      return DatePlan.fromDoc(d.id, {...m, 'withName': displayName});
    }).toList();
    plans.sort((a, b) => a.time.compareTo(b.time));
    return plans;
  }

  static Future<void> accept(String id) async {
    await _db.collection('datePlans').doc(id).set(
        {'status': 'accepted'}, SetOptions(merge: true));
  }

  static Future<void> decline(String id) async {
    await _db.collection('datePlans').doc(id).set(
        {'status': 'declined'}, SetOptions(merge: true));
  }
}
