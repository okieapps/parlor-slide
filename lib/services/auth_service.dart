import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PSAuthService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const _keyRememberMe = 'ps_remember_me';
  static const _keyPhone      = 'ps_phone';
  static const _keyFirstName  = 'ps_first_name';

  // ─── Sign in with Firebase custom token ──────────────────────────────────
  static Future<User?> signInWithCustomToken(String firebaseToken) async {
    final cred = await FirebaseAuth.instance.signInWithCustomToken(firebaseToken);
    return cred.user;
  }

  // ─── Save initial user profile to Firestore ───────────────────────────────
  static Future<void> saveUserProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    DateTime? dob,
    int? age,
    bool ageConfirmed = false,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'uid':       user.uid,
      'firstName': firstName,
      'lastName':  lastName,
      'email':     email.isNotEmpty ? email : null,
      'phone':     phone,
      if (dob != null) 'dob': Timestamp.fromDate(dob),
      if (age != null) 'age': age,
      'ageConfirmed': ageConfirmed,
      'ageConfirmedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'profileComplete': false,
      'emailVerified':   false,
    }, SetOptions(merge: true));

    // Update Firebase Auth display name
    await user.updateDisplayName('$firstName $lastName');
  }

  // ─── Persist session ────────────────────────────────────────────────────
  static Future<void> persistSession({
    required String phone,
    required String firstName,
    required bool rememberMe,
  }) async {
    await _storage.write(key: _keyRememberMe, value: rememberMe.toString());
    await _storage.write(key: _keyPhone,      value: phone);
    await _storage.write(key: _keyFirstName,  value: firstName);
  }

  // ─── Check remembered session ────────────────────────────────────────────
  static Future<bool> hasRememberedSession() async {
    final user    = FirebaseAuth.instance.currentUser;
    final flagRaw = await _storage.read(key: _keyRememberMe);
    return user != null && flagRaw == 'true';
  }

  // ─── Get stored first name ───────────────────────────────────────────────
  static Future<String?> getFirstName() => _storage.read(key: _keyFirstName);

  // ─── Current user ────────────────────────────────────────────────────────
  static User? get currentUser => FirebaseAuth.instance.currentUser;

  // ─── Sign out ────────────────────────────────────────────────────────────
  // Data is preserved in Firestore — user can sign back in anytime
  static Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    // Only clear the remember-me flag, not the phone (for convenience on re-login)
    await _storage.delete(key: _keyRememberMe);
  }

  // ─── Delete account ──────────────────────────────────────────────────────
  // Permanently removes all user data from Firestore and Firebase Auth
  static Future<void> deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final uid = user.uid;
    final db  = FirebaseFirestore.instance;

    // Delete all user data from Firestore
    // Use a batch for atomicity
    final batch = db.batch();
    batch.delete(db.collection('users').doc(uid));
    batch.delete(db.collection('answers').doc(uid));
    batch.delete(db.collection('matches').doc(uid));
    batch.delete(db.collection('friendProfiles').doc(uid));
    batch.delete(db.collection('notifications').doc(uid));
    await batch.commit();

    // Delete survey tokens created by this user
    final surveyTokens = await db.collection('surveyTokens')
        .where('ownerUid', isEqualTo: uid)
        .get();
    for (final doc in surveyTokens.docs) {
      await doc.reference.delete();
    }

    // Delete Firebase Auth account
    await user.delete();

    // Clear all local storage
    await _storage.deleteAll();
  }
}
