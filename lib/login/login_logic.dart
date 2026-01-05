import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ngoinfo/ngolistscreen.dart';
import '../ngo_dashboard/ngo_dashboard_screen.dart';

class LoginLogic {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  Future<void> login(BuildContext context, String role) async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter both username and password")),
      );
      return;
    }

    try {
      String collection = '';
      String typeTag = '';
      if (role == 'ngo') {
        collection = 'ngos';
        typeTag = 'ngo';
      } else if (role == 'contributor') {
        collection = 'contributors';
        typeTag = 'contributor';
      } else {
        collection = 'service_seekers';
        typeTag = 'seeker';
      }

      // Query without the userType tag first to check if credentials exist
      Query query = FirebaseFirestore.instance
          .collection(collection)
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: password);

      final querySnapshot = await query.get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        final data = doc.data() as Map<String, dynamic>;
        
        // Safety check: if userType exists in DB, it MUST match the selected role.
        // If it doesn't exist in DB (old records), we allow login for backward compatibility.
        if (data.containsKey('userType') && data['userType'] != typeTag) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Account exists, but not for the selected role.")),
            );
          }
          return;
        }

        String displayName = data['name'] ?? data['fullName'] ?? username;
        
        await _saveSession(typeTag, doc.id, displayName);

        if (context.mounted) {
          if (typeTag == 'ngo') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => NgoDashboardScreen(
                  ngoId: doc.id,
                  ngoName: displayName,
                ),
              ),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => NgoListScreen(
                  userName: displayName,
                  userId: doc.id,
                  userType: typeTag,
                ),
              ),
            );
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Invalid credentials for the selected role")),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Login error: $e")),
        );
      }
    }
  }

  Future<void> _saveSession(String type, String id, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userType', type);
    await prefs.setString('userId', id);
    await prefs.setString('userName', name);
  }

  void continueWithoutLogin(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const NgoListScreen(userName: "Guest", userId: null, userType: "Viewer"),
      ),
    );
  }

  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
  }
}
