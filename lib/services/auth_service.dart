import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseDatabase.instance.ref();

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get user => _auth.currentUser;

  Future<Map<String, dynamic>?> _profile(String uid) async {
    final value = (await _db.child('users/$uid').get()).value;
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  Future<String> currentRole() async {
    final u = user;
    if (u == null) return 'citizen';
    return (await _profile(u.uid))?['role'] as String? ?? 'citizen';
  }

  Future<void> _ensureUser(User u) async {
    final ref = _db.child('users/${u.uid}');
    final profile = await _profile(u.uid);
    if (profile == null) {
      await ref.set({
        'role': 'citizen',
        'reporterRef': const Uuid().v4(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    } else if (profile['reporterRef'] == null || profile['createdAt'] == null) {
      await ref.update({
        if (profile['reporterRef'] == null) 'reporterRef': const Uuid().v4(),
        if (profile['createdAt'] == null)
          'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<void> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _ensureUser(credential.user!);
  }

  Future<void> signUp(String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await _ensureUser(credential.user!);
  }

  Future<void> googleSignIn() async {
    if (kIsWeb) {
      final credential = await _auth.signInWithPopup(GoogleAuthProvider());
      await _ensureUser(credential.user!);
      return;
    }
    final account = await GoogleSignIn().signIn();
    if (account == null) return;
    final tokens = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: tokens.accessToken,
      idToken: tokens.idToken,
    );
    final userCredential = await _auth.signInWithCredential(credential);
    await _ensureUser(userCredential.user!);
  }

  Future<void> signOut() async {
    if (!kIsWeb) await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}
