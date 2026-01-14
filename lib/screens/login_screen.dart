import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatelessWidget {
  final AuthService _auth = AuthService();

  Future<void> _login(BuildContext context) async {
    try {
      await _auth.signInAnonymously();
      // on success, AuthGate will switch to TaskListScreen
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _login(context),
          child: Text('Login Anonymously'),
        ),
      ),
    );
  }
}
