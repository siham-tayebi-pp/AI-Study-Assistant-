import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // CREATE USER IN FIRESTORE
  Future<void> _saveUser(User user, {String provider = "email"}) async {
    final ref = _db.collection("users").doc(user.uid);

    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        "uid": user.uid,
        "email": user.email,
        "firstName": user.displayName?.split(" ").first ?? "",
        "lastName": user.displayName != null
            ? user.displayName!.split(" ").skip(1).join(" ")
            : "",
        "photoURL": user.photoURL,
        "provider": provider,
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  // EMAIL LOGIN
  Future<UserCredential> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _saveUser(cred.user!);
    return cred;
  }

  // EMAIL REGISTER
  Future<UserCredential> signUp(String email, String password, String first, String last) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await cred.user!.updateDisplayName("$first $last");

    await _saveUser(cred.user!);

    return cred;
  }

  // GOOGLE LOGIN
  Future<UserCredential?> signInWithGoogle() async {
    UserCredential cred;

    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      cred = await _auth.signInWithPopup(provider);
    } else {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      cred = await _auth.signInWithCredential(credential);
    }

    await _saveUser(cred.user!, provider: "google");
    return cred;
  }
}