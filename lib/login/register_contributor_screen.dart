import 'package:flutter/material.dart';
import 'register_page_base.dart';

class RegisterContributorScreen extends StatelessWidget {
  const RegisterContributorScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const RegisterPageBase(
      title: 'Register Contributor',
      fields: [
        'Full Name',
        'Username',
        'Password',
        'Gender',
        'Date of Birth (YYYY-MM-DD)',
        'City (Optional)',
        'State (Optional)',
        'Email (Optional)',
        'Mobile Number (Optional)',
        'Education',
        'Skills (Comma separated)',
      ],
    );
  }
}
