import 'package:flutter/material.dart';
import 'package:frontend/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _aiNameController = TextEditingController();
  bool _isLoading = false;
  bool _passwordTooShort = false;
  String? _error;
  String? _passwordError; // Add password-specific error state

  // Add password validation function
  String? _validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }

    if (password.length < 8) {
      return 'Password must be at least 8 characters long';
    }

    if (!password.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=;:\[\]\\|`~]'))) {
      return 'Password must contain at least one special character';
    }

    return null;
  }

  void _signUp() async {
    // Clear previous errors
    setState(() {
      _error = null;
      _passwordError = null;
    });

    // Validate password first
    final passwordValidation = _validatePassword(
      _passwordController.text.trim(),
    );
    // if password is not valid, show error
    if (passwordValidation != null) {
      setState(() {
        _passwordError = passwordValidation;
      });
      return; // Stop signup if password is not valid
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() {
        _error = 'Please fill all required fields.';
        _isLoading = false;
      });
      return;
    }

    if (password != confirm) {
      setState(() {
        _error = 'Passwords do not match.';
        _isLoading = false;
      });
      return;
    }

    final auth = AuthService();
    final result = await auth.createUserWithEmailAndPassword(email, password);
    if (result == null) {
      setState(() {
        _error = 'Sign up failed. Please try again.';
        _isLoading = false;
      });
    } else {
      // Save user profile to Firestore
      final user = result.user;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': name,
          'email': user.email,
          'hasOnboarded': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      setState(() {
        _isLoading = false;
      });
      Navigator.pushReplacementNamed(context, '/goal');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F4),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: ListView(
          children: [
            const SizedBox(height: 40),
            const Text(
              'Create your\naccount',
              style: TextStyle(fontFamily: 'Bungee', fontSize: 28),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              "Let's start building better habits.",
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Inter'),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: 'Full name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email address',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            if (_error == 'Please enter a valid email address.')
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 6),
                child: Text(
                  'Please enter a valid email address.',
                  style: TextStyle(fontSize: 12, color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              onChanged: (value) {
                // Clear password error when user starts typing
                if (_passwordError != null) {
                  setState(() {
                    _passwordError = null;
                  });
                }
              },
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                errorText:
                    _passwordError, // Add error text for password validation
              ),
            ),
            // Add password requirements hint
            if (_passwordError == null)
              const Padding(
                padding: EdgeInsets.only(top: 6, left: 6),
                child: Text(
                  'Password must be at least 8 characters with 1 uppercase letter and 1 special character',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Confirm password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),
            TextField(
              controller: _aiNameController,
              decoration: InputDecoration(
                labelText: 'Choose your AI name (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6, left: 6),
              child: Text(
                'You can customize later',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            if (_error != null &&
                _error != 'Please enter a valid email address.')
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9D84F7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
              onPressed: _isLoading ? null : _signUp,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Sign Up',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account?'),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Log in'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Image.asset('assets/frog.png', height: 60),
          ],
        ),
      ),
    );
  }
}
