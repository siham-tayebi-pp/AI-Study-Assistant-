import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();

  bool _loading = false;

  User? get user => _auth.currentUser;

  Future<void> changePassword() async {
    setState(() => _loading = true);

    try {
      final email = user?.email;

      if (email == null) throw "Utilisateur non connecté";

      // 1. Re-authentification (OBLIGATOIRE Firebase)
      final cred = EmailAuthProvider.credential(
        email: email,
        password: _oldPasswordController.text.trim(),
      );

      await user!.reauthenticateWithCredential(cred);

      // 2. Update password
      await user!.updatePassword(_newPasswordController.text.trim());

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Mot de passe mis à jour ✅")),
      );

      _oldPasswordController.clear();
      _newPasswordController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil"),
        backgroundColor: Colors.deepPurple,
      ),
      body: user == null
          ? const Center(child: Text("Aucun utilisateur connecté"))
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👤 Infos user
            const Text(
              "Informations du profil",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Text("UID: ${user!.uid}"),
            Text("Email: ${user!.email ?? 'N/A'}"),

            const SizedBox(height: 30),

            // 🔐 Change password
            const Text(
              "Changer mot de passe",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: _oldPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Ancien mot de passe",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Nouveau mot de passe",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : changePassword,
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Mettre à jour"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}