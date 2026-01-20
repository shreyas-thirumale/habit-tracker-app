import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:frontend/services/auth_service.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/error_text.dart';
import '../widgets/password_hint.dart';
import '../widgets/primary_button.dart';
import 'dart:ui';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _aiNameController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  String? _passwordError;

  String? _validatePassword(String? password) {
    if (password == null || password.isEmpty) return 'Password is required';
    if (password.length < 8)
      return 'Password must be at least 8 characters long';
    if (!password.contains(RegExp(r'[A-Z]')))
      return 'Password must contain at least one uppercase letter';
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=;:\[\]\\|`~]')))
      return 'Password must contain at least one special character';
    return null;
  }

  void _signUp() async {
    setState(() {
      _error = null;
      _passwordError = null;
    });

    final passwordValidation = _validatePassword(
      _passwordController.text.trim(),
    );
    if (passwordValidation != null) {
      setState(() => _passwordError = passwordValidation);
      return;
    }

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || password.isEmpty || confirm.isEmpty || name.isEmpty) {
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
      final user = result.user;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': name,
          'email': user.email,
          'onboardingComplete':
              false, // Fixed: use onboardingComplete instead of hasOnboarded
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      setState(() => _isLoading = false);
      Navigator.pushReplacementNamed(context, '/goal');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F4),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFCF9F4),
              const Color(0xFFE8E4F8).withOpacity(0.8),
            ],
          ),
        ),
        child: Padding(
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
              // Frosted glass container for form
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withOpacity(0.1)
                            : Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      CustomTextField(controller: _nameController, label: 'Full name'),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email address',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _passwordController,
                        label: 'Password',
                        obscureText: true,
                        errorText: _passwordError,
                        onChanged: (_) {
                          if (_passwordError != null)
                            setState(() => _passwordError = null);
                        },
                      ),
                      if (_passwordError == null) const PasswordHint(),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _confirmController,
                        label: 'Confirm password',
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _aiNameController,
                        label: 'Choose your AI name (optional)',
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 6, left: 6),
                        child: Text(
                          'You can customize later',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_error != null) ErrorText(_error!),
                      PrimaryButton(
                        text: 'Sign Up',
                        isLoading: _isLoading,
                        onPressed: _signUp,
                      ),
                    ],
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
      ),
    );
  }
}
