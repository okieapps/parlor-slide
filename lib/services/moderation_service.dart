import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BlockedUser {
  final String uid;
  final String name;
  const BlockedUser({required this.uid, required this.name});
}

/// Block + report. Blocks live at users/{uid}/blocked/{otherUid} (owner-only).
/// Reports go to a top-level `reports` collection (admin-read).
class PSModerationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static const List<String> reportReasons = [
    'Fake profile or catfishing',
    'Inappropriate photos or content',
    'Harassment or abusive behavior',
    'Spam or scam',
    'Appears to be underage',
    'Something else',
  ];

  static Future<void> block(String otherUid, String otherName) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('blocked').doc(otherUid).set({
      'uid': otherUid,
      'name': otherName,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> unblock(String otherUid) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('blocked').doc(otherUid).delete();
  }

  static Future<bool> isBlocked(String otherUid) async {
    final uid = _uid;
    if (uid == null) return false;
    final doc = await _db.collection('users').doc(uid).collection('blocked').doc(otherUid).get();
    return doc.exists;
  }

  static Future<List<BlockedUser>> blockedList() async {
    final uid = _uid;
    if (uid == null) return [];
    final snap = await _db.collection('users').doc(uid).collection('blocked').get();
    return snap.docs
        .map((d) => BlockedUser(uid: (d.data()['uid'] ?? d.id).toString(), name: (d.data()['name'] ?? '').toString()))
        .toList();
  }

  static Future<void> report({required String reportedUid, required String reason, String context = ''}) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('reports').add({
      'reporterUid': uid,
      'reportedUid': reportedUid,
      'reason': reason,
      'context': context,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
