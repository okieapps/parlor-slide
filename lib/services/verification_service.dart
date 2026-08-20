import 'dart:io';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// A pending verification awaiting review.
class PendingVerification {
  final String uid;
  final String gesture;
  final String selfieUrl;
  final List<String> profilePhotos;
  const PendingVerification({
    required this.uid,
    required this.gesture,
    required this.selfieUrl,
    required this.profilePhotos,
  });
}

/// In-house photo verification: the user submits a selfie performing a random
/// gesture; it's stored for review. The verified badge (users/{uid}.isVerified)
/// is granted ONLY on approval — never automatically.
///
/// Admin review is in-app (see VerificationReviewScreen), gated by an
/// `isAdmin: true` flag you set on your own user doc in Firestore. Add security
/// rules so only admins read the `verifications` collection and a user can only
/// write their own doc.
class PSVerificationService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static const List<String> gesturePrompts = [
    'hold up two fingers ✌️',
    'give a thumbs up 👍',
    'give a big wave 👋',
    'hold up three fingers',
    'place your right hand on your left shoulder',
    'rest your chin on your hand',
  ];

  static String randomGesture() =>
      gesturePrompts[Random().nextInt(gesturePrompts.length)];

  /// Uploads the selfie and records a pending verification. Does NOT set
  /// isVerified — approval is a separate review step.
  static Future<void> submitSelfie(File selfie, String gesture) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not logged in');

    final ref = _storage.ref('users/$uid/verification/selfie.jpg');
    await ref.putFile(selfie, SettableMetadata(contentType: 'image/jpeg'));
    final url = await ref.getDownloadURL();

    await _db.collection('verifications').doc(uid).set({
      'uid': uid,
      'gesture': gesture,
      'selfieUrl': url,
      'status': 'pending',
      'submittedAt': FieldValue.serverTimestamp(),
    });

    await _db.collection('users').doc(uid).set({
      'verificationStatus': 'pending',
      'verificationSubmittedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<String> getStatus() async {
    final uid = _uid;
    if (uid == null) return 'none';
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    if (data?['isVerified'] == true) return 'approved';
    return (data?['verificationStatus'] ?? 'none').toString();
  }

  // ---------------- Admin review ----------------

  static Future<bool> isCurrentUserAdmin() async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data()?['isAdmin'] == true;
    } catch (_) {
      return false;
    }
  }

  static Future<List<PendingVerification>> pendingVerifications() async {
    final snap = await _db
        .collection('verifications')
        .where('status', isEqualTo: 'pending')
        .get();
    final result = <PendingVerification>[];
    for (final d in snap.docs) {
      final data = d.data();
      final uid = (data['uid'] ?? d.id).toString();
      List<String> photos = const [];
      try {
        final userDoc = await _db.collection('users').doc(uid).get();
        photos = ((userDoc.data()?['photos'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList();
      } catch (_) {}
      result.add(PendingVerification(
        uid: uid,
        gesture: (data['gesture'] ?? '').toString(),
        selfieUrl: (data['selfieUrl'] ?? '').toString(),
        profilePhotos: photos,
      ));
    }
    return result;
  }

  static Future<void> approve(String uid) async {
    await _db.collection('users').doc(uid).set({
      'isVerified': true,
      'verificationStatus': 'approved',
    }, SetOptions(merge: true));
    await _db.collection('verifications').doc(uid).set({
      'status': 'approved',
      'reviewedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> reject(String uid) async {
    await _db.collection('users').doc(uid).set({
      'verificationStatus': 'rejected',
    }, SetOptions(merge: true));
    await _db.collection('verifications').doc(uid).set({
      'status': 'rejected',
      'reviewedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
