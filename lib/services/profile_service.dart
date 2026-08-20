import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class PSProfileService {
  static final _db      = FirebaseFirestore.instance;
  static final _storage = FirebaseStorage.instance;
  static final _picker  = ImagePicker();
  static String get _uid => FirebaseAuth.instance.currentUser!.uid;

  static Future<File?> pickImage({bool fromCamera = false}) async {
    final picked = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85, maxWidth: 1200, maxHeight: 1200,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<String> uploadPhoto(File file, int index) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Not logged in');
    final ref = _storage.ref('users/$uid/photos/photo_$index.jpg');
    final task = await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return await task.ref.getDownloadURL();
  }

  static Future<void> deletePhoto(int index) async {
    try { await _storage.ref('users/$_uid/photos/photo_$index.jpg').delete(); } catch (_) {}
  }

  static Future<void> saveProfileData(Map<String, dynamic> data) async {
    await _db.collection('users').doc(_uid).set({
      ...data, 'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> markProfileComplete() async {
    await _db.collection('users').doc(_uid).update({
      'profileComplete': true, 'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<Map<String, dynamic>> loadProfile() async {
    final doc = await _db.collection('users').doc(_uid).get();
    return doc.data() ?? {};
  }
}
