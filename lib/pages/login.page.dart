import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sign_in_button/sign_in_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ───────────────────────── EMAIL LOGIN ─────────────────────────
  Future<void> signIn() async {
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      Navigator.pushReplacementNamed(context, "/home");

    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Erreur login")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ───────────────────────── GOOGLE LOGIN + FIRESTORE ─────────────────────────
  Future<void> signInWithGoogle() async {
    setState(() => _isLoading = true);

    try {
      UserCredential userCredential;

      // WEB
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        userCredential =
        await FirebaseAuth.instance.signInWithPopup(provider);
      }

      // MOBILE
      else {
        final googleSignIn = GoogleSignIn();
        final googleUser = await googleSignIn.signIn();

        if (googleUser == null) {
          setState(() => _isLoading = false);
          return;
        }

        final googleAuth = await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);
      }

      final user = userCredential.user;
      if (user == null) return;

      // ───────── SAVE USER IN FIRESTORE (IMPORTANT PART) ─────────
      final ref = FirebaseFirestore.instance.collection("users").doc(user.uid);

      final doc = await ref.get();

      if (!doc.exists) {
        final nameParts = (user.displayName ?? "").split(" ");

        await ref.set({
          "uid": user.uid,
          "email": user.email ?? "",
          "firstName": nameParts.isNotEmpty ? nameParts.first : "",
          "lastName": nameParts.length > 1
              ? nameParts.sublist(1).join(" ")
              : "",
          "photoURL": user.photoURL ?? "",
          "provider": "google",
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      Navigator.pushReplacementNamed(context, "/home");

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google error: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ───────────────────────── UI ─────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.lock, color: Colors.purple),
            SizedBox(width: 10),
            Text(
              "Login Page",
              style: TextStyle(
                color: Colors.purple,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const SizedBox(height: 40),

            const Text(
              "Welcome back 👋",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            // EMAIL
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            // PASSWORD
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // LOGIN BUTTON
            ElevatedButton(
              onPressed: _isLoading ? null : signIn,
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text("Login"),
            ),

            const SizedBox(height: 20),

            // GOOGLE BUTTON
            SignInButton(
              Buttons.google,
              onPressed: signInWithGoogle,
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () => Navigator.pushNamed(context, "/register"),
              child: const Text("Create account"),
            ),
          ],
        ),
      ),
    );
  }
}