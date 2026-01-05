import 'package:flutter/material.dart';
import 'register_page_base.dart';

class RegisterNgoScreen extends StatelessWidget {
  const RegisterNgoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RegisterPageBase(
      title: 'Register NGO',
      fields: [
        'NGO Name',
        'Username',
        'Password',
        'Aim',
        'Description',
        'Establishment Year',
        'Address (Optional)',
        'Email (Optional)',
        'Mobile Number (Optional)',
        'Services (Comma separated)',
      ],
    );
  }
}
