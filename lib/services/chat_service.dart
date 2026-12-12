import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatMessage {
  final String from;
  final String text;
  final DateTime createdAt;
  const ChatMessage({required this.from, required this.text, required this.createdAt});

  factory ChatMessage.fromDoc(Map<String, dynamic> m) => ChatMessage(
        from: (m['from'] ?? '').toString(),
        text: (m['text'] ?? '').toString(),
        createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}

class Conversation {
  final String id;
  final List<String> participants;
  final String otherName;
  final String lastMessage;
  final DateTime? lastAt;
  const Conversation({
    required this.id,
    required this.participants,
    required this.otherName,
    required this.lastMessage,
    this.lastAt,
  });
}

/// 1:1 conversations. Conversation id is the sorted uid pair. Access is gated
/// in the UI on (mutual nod) && (viewer has Chaise); rules enforce
/// participant-only. HARDENING TODO: enforce the nod+tier gate server-side.
class PSChatService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static String? get currentUid => FirebaseAuth.instance.currentUser?.uid;

  static String convId(String a, String b) {
    final list = [a, b]..sort();
    return list.join('_');
  }

  static Future<String> openConversation(String otherUid, String otherName) async {
    final uid = currentUid;
    if (uid == null) throw Exception('Not logged in');
    final id = convId(uid, otherUid);
    String myName = '';
    try {
      final me = await _db.collection('users').doc(uid).get();
      myName = (me.data()?['firstName'] ?? '').toString();
    } catch (_) {}
    await _db.collection('conversations').doc(id).set({
      'participants': [uid, otherUid],
      'names': {uid: myName, otherUid: otherName},
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    return id;
  }

  static Stream<List<ChatMessage>> messages(String conversationId) {
    return _db
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('createdAt')
        .snapshots()
        .map((s) => s.docs.map((d) => ChatMessage.fromDoc(d.data())).toList());
  }

  static Future<void> send(String conversationId, String text) async {
    final uid = currentUid;
    final t = text.trim();
    if (uid == null || t.isEmpty) return;
    final conv = _db.collection('conversations').doc(conversationId);
    await conv.collection('messages').add({
      'from': uid,
      'text': t,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await conv.set({
      'lastMessage': t,
      'lastMessageAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// The signed-in user's conversations, newest activity first. Uses
  /// arrayContains only (no composite index) and sorts client-side.
  static Stream<List<Conversation>> myConversations() {
    final uid = currentUid;
    if (uid == null) return const Stream.empty();
    return _db
        .collection('conversations')
        .where('participants', arrayContains: uid)
        .snapshots()
        .map((s) {
      final list = s.docs.map((d) {
        final m = d.data();
        final names = Map<String, dynamic>.from(m['names'] ?? const {});
        final parts = ((m['participants'] as List?) ?? const []).map((e) => e.toString()).toList();
        final otherUid = parts.firstWhere((p) => p != uid, orElse: () => '');
        return Conversation(
          id: d.id,
          participants: parts,
          otherName: (names[otherUid] ?? '').toString(),
          lastMessage: (m['lastMessage'] ?? '').toString(),
          lastAt: (m['lastMessageAt'] as Timestamp?)?.toDate(),
        );
      }).toList();
      list.sort((a, b) => (b.lastAt ?? DateTime(1970)).compareTo(a.lastAt ?? DateTime(1970)));
      return list;
    });
  }
}
