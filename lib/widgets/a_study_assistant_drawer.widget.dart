import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AIStudyAssistantDrawer extends StatelessWidget {
  const AIStudyAssistantDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final photo = user?.photoURL;
    final name = user?.displayName ?? "User";
    final email = user?.email ?? "";

    return Drawer(
      child: Column(
        children: [

          // ───────── HEADER ─────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 50, bottom: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple,
                  Colors.purpleAccent,
                  Colors.blueAccent,
                ],
              ),
            ),
            child: Column(
              children: [

                // PHOTO USER (Firebase photoURL)
                CircleAvatar(
                  radius: 45,
                  backgroundImage: photo != null && photo.isNotEmpty
                      ? NetworkImage(photo)
                      : const AssetImage("images/avatar.jpg")
                  as ImageProvider,
                ),

                const SizedBox(height: 10),

                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ───────── ITEMS ─────────
          ListTile(
            leading: const Icon(Icons.home, color: Colors.deepPurple),
            title: const Text("Home"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/home");
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.person, color: Colors.deepPurple),
            title: const Text("Profile"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/profile");
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.settings, color: Colors.deepPurple),
            title: const Text("Settings"),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, "/settings");
            },
          ),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, "/login");
            },
          ),
        ],
      ),
    );
  }
}