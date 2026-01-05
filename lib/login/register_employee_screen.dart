import 'package:flutter/material.dart';
import 'register_page_base.dart';

class RegisterEmployeeScreen extends StatelessWidget {
  const RegisterEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const RegisterPageBase(
      title: 'Register Employee',
      fields: [
        'Full Name',
        'Gender',
        'Date of Birth (YYYY-MM-DD)',
        'City',
        'State',
        'Email',
        'Mobile Number',
        'Education',
        'Total Experience Years',
        'Skills (Comma separated)',
        'Password',
      ],
    );
  }
}
