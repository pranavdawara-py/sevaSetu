import 'package:flutter/material.dart';
import 'auth_page_base.dart';
import 'login_logic.dart';
import 'register_type_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final logic = LoginLogic();
  bool hidePassword = true;
  String selectedRole = 'NGO';

  @override
  Widget build(BuildContext context) {
    return AuthPageBase(
      showBackButton: true,
      title: 'Welcome to SevaSetu',
      subtitle: 'Connecting NGOs with People',
      formContent: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Login to your account',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          
          // Role Selection Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: ['NGO', 'Contributor', 'Seeker'].map((role) {
              bool isSelected = selectedRole == role;
              return ChoiceChip(
                label: Text(role),
                selected: isSelected,
                onSelected: (val) {
                  if (val) setState(() => selectedRole = role);
                },
                selectedColor: Colors.green,
                labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 24),
          TextField(
            controller: logic.usernameController,
            decoration: _inputDecoration(
              'Username',
              Icons.person,
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: logic.passwordController,
            obscureText: hidePassword,
            decoration: _inputDecoration(
              'Password',
              Icons.lock,
              suffix: IconButton(
                icon: Icon(
                  hidePassword ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => hidePassword = !hidePassword);
                },
              ),
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => logic.login(context, selectedRole.toLowerCase()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Login',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegisterTypeScreen(),
                  ),
                );
              },
              child: const Text(
                "Don't have an account? Register",
                style: TextStyle(fontSize: 15),
              ),
            ),
          ),

          Center(
            child: TextButton(
              onPressed: () => logic.continueWithoutLogin(context),
              child: const Text(
                'Continue without login',
                style: TextStyle(fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
      String label,
      IconData icon, {
        Widget? suffix,
      }) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey[200],
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    );
  }
}
