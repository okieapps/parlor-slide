import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class VideoPrompt {
  final String prompt;
  final String videoUrl;
  const VideoPrompt({required this.prompt, required this.videoUrl});

  bool get isEmpty => videoUrl.isEmpty;

  Map<String, dynamic> toMap() => {'prompt': prompt, 'videoUrl': videoUrl};

  factory VideoPrompt.fromMap(Map<String, dynamic> m) => VideoPrompt(
        prompt: (m['prompt'] ?? '').toString(),
        videoUrl: (m['videoUrl'] ?? '').toString(),
      );
}

/// Video prompts: users record short clips answering a prompt. Recording uses
/// the existing image_picker (ImageSource.camera, pickVideo) — no new plugin.
///
/// NOTE: PLAYBACK (showing these clips on profiles/match cards) needs the
/// `video_player` package — not added here to avoid a new native dependency.
/// This service handles recording + upload + storage of the URLs.
class PSVideoPromptService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final ImagePicker _picker = ImagePicker();
  static String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static const int maxPrompts = 3;

  static const List<String> promptOptions = [
    'A perfect first date is…',
    'The way to win me over is…',
    'My most controversial (harmless) opinion…',
    'I get way too competitive about…',
    'The best trip I ever took…',
    'Something I could talk about for hours…',
  ];

  static Future<File?> recordVideo() async {
    final picked = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: const Duration(seconds: 30),
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<List<VideoPrompt>> load() async {
    final uid = _uid;
    if (uid == null) return [];
    final doc = await _db.collection('users').doc(uid).get();
    return ((doc.data()?['videoPrompts'] as List?) ?? const [])
        .map((e) => VideoPrompt.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<List<VideoPrompt>> save({
    required int index,
    required String prompt,
    required File video,
  }) async {
    final uid = _uid;
    if (uid == null) throw Exception('Not logged in');

    final ref = _storage.ref('users/$uid/prompts/prompt_$index.mp4');
    await ref.putFile(video, SettableMetadata(contentType: 'video/mp4'));
    final url = await ref.getDownloadURL();

    final current = await load();
    while (current.length <= index) {
      current.add(const VideoPrompt(prompt: '', videoUrl: ''));
    }
    current[index] = VideoPrompt(prompt: prompt, videoUrl: url);

    await _db.collection('users').doc(uid).set({
      'videoPrompts': current.map((e) => e.toMap()).toList(),
    }, SetOptions(merge: true));
    return current;
  }
}
