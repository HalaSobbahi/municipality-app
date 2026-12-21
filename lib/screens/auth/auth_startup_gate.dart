
import 'package:flutter/material.dart';

import '../../services/supabase_initializer.dart';
import 'auth_screen.dart';

class AuthStartupGate extends StatefulWidget {
  final Future<bool> supabaseFuture;

  const AuthStartupGate({
    super.key,
    required this.supabaseFuture,
  });

  @override
  State<AuthStartupGate> createState() => _AuthStartupGateState();
}

class _AuthStartupGateState extends State<AuthStartupGate> {
  late Future<bool> _initialization;

  @override
  void initState() {
    super.initState();
    _initialization = widget.supabaseFuture;
  }

  void retryInitialization() {
    setState(() {
      _initialization = initializeSupabase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _initialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFFE6F4EE),
            body: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF014A46),
              ),
            ),
          );
        }

        if (snapshot.data == true) {
          return const AuthScreen();
        }

        return Scaffold(
          backgroundColor: const Color(0xFFE6F4EE),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 55,
                    color: Color(0xFF014A46),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to initialize authentication.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF014A46),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Please check your configuration and try again.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: retryInitialization,
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
