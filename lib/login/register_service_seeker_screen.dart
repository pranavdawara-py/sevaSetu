import 'package:flutter/material.dart';
import 'register_page_base.dart';

class RegisterServiceSeekerScreen extends StatelessWidget {
  const RegisterServiceSeekerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RegisterPageBase(
      title: 'Register Service Seeker',
      fields: [
        'Full Name',
        'Username',
        'Password',
        'Gender',
        'Date of Birth (YYYY-MM-DD)',
        'Address (Optional)',
        'Email (Optional)',
        'Mobile Number (Optional)',
      ],
    );
  }
}
