import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// A person the user trusts to receive date check-ins.
class TrustedContact {
  final String name;
  final String phone;
  const TrustedContact({required this.name, required this.phone});

  Map<String, dynamic> toMap() => {'name': name, 'phone': phone};

  factory TrustedContact.fromMap(Map<String, dynamic> m) => TrustedContact(
        name: (m['name'] ?? '').toString(),
        phone: (m['phone'] ?? '').toString(),
      );
}

/// "Share My Date" safety feature. Stores trusted contacts on the user's
/// Firestore doc and builds a check-in message the user can send.
///
/// NOTE: Auto-sending the SMS is not wired here. The existing Twilio service
/// only calls OTP-specific Cloud Functions, so automatic delivery would need a
/// new backend endpoint (or a share/url_launcher plugin). For now the user
/// copies the message and sends it from their own Messages app.
class PSSafetyService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static Future<List<TrustedContact>> loadContacts() async {
    final uid = _uid;
    if (uid == null) return [];
    final doc = await _db.collection('users').doc(uid).get();
    final list = (doc.data()?['trustedContacts'] as List?) ?? const [];
    return list
        .map((e) => TrustedContact.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> saveContacts(List<TrustedContact> contacts) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).set({
      'trustedContacts': contacts.map((c) => c.toMap()).toList(),
    }, SetOptions(merge: true));
  }

  /// Records that a check-in was shared (useful for a future backend sender).
  static Future<void> logCheckIn({
    required String withWhom,
    required String location,
    required DateTime when,
  }) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('users').doc(uid).collection('checkIns').add({
      'withWhom': withWhom,
      'location': location,
      'when': Timestamp.fromDate(when),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _formatWhen(DateTime when) {
    final hour12 = when.hour % 12 == 0 ? 12 : when.hour % 12;
    final ampm = when.hour < 12 ? 'AM' : 'PM';
    return '${when.month}/${when.day} at $hour12:${_two(when.minute)} $ampm';
  }

  /// Builds the check-in message the user shares with a trusted contact.
  static String buildCheckInMessage({
    required String userName,
    required String withWhom,
    required String location,
    required DateTime when,
  }) {
    final name = userName.trim().isEmpty ? 'Your friend' : userName.trim();
    final buffer = StringBuffer();
    buffer.write('Parlor Slide safety check-in: $name is going on a date');
    if (withWhom.trim().isNotEmpty) buffer.write(' with ${withWhom.trim()}');
    if (location.trim().isNotEmpty) buffer.write(' at ${location.trim()}');
    buffer.write(', ${_formatWhen(when)}. ');
    buffer.write('$name will check in afterward. If you don’t hear back, please reach out.');
    return buffer.toString();
  }
}
