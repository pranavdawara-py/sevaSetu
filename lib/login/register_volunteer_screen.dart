import 'package:flutter/material.dart';
import 'register_page_base.dart';

class RegisterVolunteerScreen extends StatelessWidget {
  const RegisterVolunteerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const RegisterPageBase(
      title: 'Register Volunteer',
      fields: [
        'Full Name',
        'Username',
        'Password (Numeric)',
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
