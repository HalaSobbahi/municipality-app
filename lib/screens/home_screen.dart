
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F4EE),
      body: const Center(
        child: Text(
          'Welcome to Kafardines',
          style: TextStyle(
            fontSize: 24,
            color: Color(0xFF014A46),
          ),
        ),
      ),
    );
  }
}
