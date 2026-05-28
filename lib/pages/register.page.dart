import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
const RegisterPage({super.key});

@override
State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

final _firstNameController = TextEditingController();
final _lastNameController = TextEditingController();
final _emailController = TextEditingController();
final _passwordController = TextEditingController();
final _confirmPasswordController = TextEditingController();

bool _obscurePassword = true;
bool _isLoading = false;

@override
void dispose() {
_firstNameController.dispose();
_lastNameController.dispose();
_emailController.dispose();
_passwordController.dispose();
_confirmPasswordController.dispose();
super.dispose();
}

Future<void> signUp() async {

FocusScope.of(context).unfocus();

final firstName = _firstNameController.text.trim();
final lastName = _lastNameController.text.trim();
final email = _emailController.text.trim();
final password = _passwordController.text.trim();
final confirmPassword = _confirmPasswordController.text.trim();

// VALIDATION
if (firstName.isEmpty ||
lastName.isEmpty ||
email.isEmpty ||
password.isEmpty ||
confirmPassword.isEmpty) {

_showError("Tous les champs sont obligatoires");
return;
}

if (password != confirmPassword) {
_showError("Les mots de passe ne correspondent pas");
return;
}

if (password.length < 6) {
_showError("Mot de passe minimum 6 caractères");
return;
}

setState(() {
_isLoading = true;
});

try {

print("🔥 CREATE AUTH USER");

// CREATE AUTH USER
final credential = await FirebaseAuth.instance
    .createUserWithEmailAndPassword(
email: email,
password: password,
);

final user = credential.user;

if (user == null) {
throw Exception("Utilisateur null");
}

print("✅ AUTH CREATED ${user.uid}");

// UPDATE DISPLAY NAME
await user.updateDisplayName("$firstName $lastName");

print("🔥 CREATE FIRESTORE USER");

// CREATE FIRESTORE USER
await FirebaseFirestore.instance
    .collection('users')
    .doc(user.uid)
    .set({

'uid': user.uid,
'firstName': firstName,
'lastName': lastName,
'email': email,

'photoURL': '',

'authProvider': 'email',

'createdAt': Timestamp.now(),

});

print("✅ FIRESTORE USER CREATED");

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text("Compte créé avec succès"),
backgroundColor: Colors.green,
),
);

Navigator.pushReplacementNamed(context, '/home');

}

on FirebaseAuthException catch (e) {

print("❌ FIREBASE AUTH ERROR ${e.code}");

switch (e.code) {

case 'email-already-in-use':
_showError("Email déjà utilisé");
break;

case 'invalid-email':
_showError("Email invalide");
break;

case 'weak-password':
_showError("Mot de passe faible");
break;

default:
_showError(e.message ?? "Erreur Auth");
}
}

on FirebaseException catch (e) {

print("❌ FIRESTORE ERROR ${e.message}");

_showError("Erreur Firestore : ${e.message}");
}

on SocketException {

_showError("Erreur réseau");
}

catch (e) {

print("❌ UNKNOWN ERROR $e");

_showError("Erreur : $e");
}

finally {

if (mounted) {

setState(() {
_isLoading = false;
});

}
}
}

void _showError(String message) {

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
backgroundColor: Colors.red,
content: Text(message),
),
);
}

InputDecoration _inputDecoration({
required String label,
required IconData icon,
Widget? suffixIcon,
}) {

return InputDecoration(

labelText: label,

prefixIcon: Icon(icon),

suffixIcon: suffixIcon,

filled: true,

fillColor: Colors.grey.shade100,

border: OutlineInputBorder(
borderRadius: BorderRadius.circular(14),
borderSide: BorderSide.none,
),
);
}

@override
Widget build(BuildContext context) {

return Scaffold(

appBar: AppBar(
backgroundColor: Colors.deepPurple,
centerTitle: true,
title: const Text(
"Créer un compte",
style: TextStyle(color: Colors.white),
),
),

body: SingleChildScrollView(

padding: const EdgeInsets.all(20),

child: Column(

children: [

const SizedBox(height: 20),

TextField(
controller: _firstNameController,
decoration: _inputDecoration(
label: "Prénom",
icon: Icons.person,
),
),

const SizedBox(height: 16),

TextField(
controller: _lastNameController,
decoration: _inputDecoration(
label: "Nom",
icon: Icons.person_outline,
),
),

const SizedBox(height: 16),

TextField(
controller: _emailController,
keyboardType: TextInputType.emailAddress,
decoration: _inputDecoration(
label: "Email",
icon: Icons.email,
),
),

const SizedBox(height: 16),

TextField(
controller: _passwordController,
obscureText: _obscurePassword,
decoration: _inputDecoration(
label: "Mot de passe",
icon: Icons.lock,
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

const SizedBox(height: 16),

TextField(
controller: _confirmPasswordController,
obscureText: _obscurePassword,
decoration: _inputDecoration(
label: "Confirmer mot de passe",
icon: Icons.lock_outline,
),
),

const SizedBox(height: 30),

SizedBox(

width: double.infinity,
height: 55,

child: ElevatedButton(

onPressed: _isLoading
? null
    : signUp,

style: ElevatedButton.styleFrom(
backgroundColor: Colors.deepPurple,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),

child: _isLoading

? const CircularProgressIndicator(
color: Colors.white,
)

    : const Text(
"Créer un compte",
style: TextStyle(
color: Colors.white,
fontSize: 18,
fontWeight: FontWeight.bold,
),
),
),
),

],
),
),
);
}
}
