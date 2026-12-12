import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Interest signals between users: glance / raiseGlass / nod.
/// A MUTUAL nod (both directions) is the gate that unlocks conversation.
class PSSignalService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static const String glance = 'glance';
  static const String raiseGlass = 'raiseGlass';
  static const String nod = 'nod';

  static String _id(String from, String to, String type) => '${from}_${to}_$type';

  static Future<void> send(String toUid, String type) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not logged in');
    await _db.collection('signals').doc(_id(uid, toUid, type)).set({
      'from': uid,
      'to': toUid,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<bool> _exists(String from, String to, String type) async {
    final doc = await _db.collection('signals').doc(_id(from, to, type)).get();
    return doc.exists;
  }

  static Future<bool> sentNod(String otherUid) async {
    final uid = _uid;
    if (uid == null) return false;
    return _exists(uid, otherUid, nod);
  }

  /// True only when both users have nodded at each other.
  static Future<bool> isMutualNod(String otherUid) async {
    final uid = _uid;
    if (uid == null) return false;
    if (!await _exists(uid, otherUid, nod)) return false;
    return _exists(otherUid, uid, nod);
  }
}
