import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore.service.dart';
import '../models/user.model.dart';
import '../widgets/a_study_assistant_drawer.widget.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final userAuth = FirebaseAuth.instance.currentUser;

    if (userAuth == null) {
      return const Scaffold(
        body: Center(child: Text("Not authenticated")),
      );
    }

    final firestoreService = FirestoreService();

    return Scaffold(
      drawer: const AIStudyAssistantDrawer(),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        title: const Text(
          "AI Study Assistant",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              // await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/logout');
            },
          ),
        ],
      ),

      body: StreamBuilder<UserModel?>(
        stream: firestoreService.userStream(userAuth.uid),
        builder: (context, snapshot) {
          final user = snapshot.data;

          final name = user != null
              ? "${user.firstName} ${user.lastName}"
              : (userAuth.displayName ?? "Étudiant");

          final email = userAuth.email ?? "";
          final photo = userAuth.photoURL;

          return SingleChildScrollView(
            child: Column(
              children: [

                // HEADER
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.purpleAccent],
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [

                      CircleAvatar(
                        radius: 45,
                        backgroundImage: (photo != null && photo.isNotEmpty)
                            ? NetworkImage(photo)
                            : null,
                        child: (photo == null || photo.isEmpty)
                            ? Text(
                          name.isNotEmpty ? name[0].toUpperCase() : "?",
                          style: const TextStyle(
                            fontSize: 30,
                            color: Colors.white,
                          ),
                        )
                            : null,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      Text(
                        email,
                        style: const TextStyle(color: Colors.white70),
                      ),

                      const SizedBox(height: 10),

                      Chip(
                        label: Text(
                          user?.authProvider == 'google'
                              ? "Google Account"
                              : "Email Account",
                          style: const TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.black26,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _buildCard(
                  icon: Icons.smart_toy,
                  title: "Chat IA",
                  subtitle: "Pose tes questions intelligemment",
                  color: Colors.deepPurple,
                  onTap: () => Navigator.pushNamed(context, '/chat'),
                ),

                const SizedBox(height: 12),

                _buildCard(
                  icon: Icons.note_alt,
                  title: "Notes",
                  subtitle: "Résumés automatiques",
                  color: Colors.blue,
                  onTap: () {},
                ),

                const SizedBox(height: 12),

                _buildCard(
                  icon: Icons.schedule,
                  title: "Organisation",
                  subtitle: "Planifie tes révisions",
                  color: Colors.green,
                  onTap: () {},
                ),

                const SizedBox(height: 20),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "UID: ${userAuth.uid}",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            )
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle,
                      style:
                      const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),

          ],
        ),
      ),
    );
  }
}