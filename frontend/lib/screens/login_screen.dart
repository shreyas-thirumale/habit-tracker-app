import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../shared_components/shared_components.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  String? _error;

  void _login() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    
    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Please enter email and password.';
        _isLoading = false;
      });
      return;
    }
    
    final auth = AuthService();
    final result = await auth.signInWithEmailAndPassword(email, password);
    
    if (result == null) {
      setState(() {
        _error = 'Login failed. Please check your credentials.';
        _isLoading = false;
      });
    } else {
      await _handleSuccessfulLogin(result.user!);
    }
  }

  void _signInWithGoogle() async {
    setState(() {
      _isGoogleLoading = true;
      _error = null;
    });

    final auth = AuthService();
    final result = await auth.signInWithGoogle();
    
    if (result == null) {
      setState(() {
        _error = 'Google sign-in failed. Please try again.';
        _isGoogleLoading = false;
      });
    } else {
      await _handleSuccessfulLogin(result.user!);
    }
  }

  Future<void> _handleSuccessfulLogin(User user) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final hasOnboarded = doc.data()?['onboardingComplete'] ?? false;

      if (hasOnboarded) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        Navigator.pushReplacementNamed(context, '/goal');
      }
    } catch (e) {
      setState(() {
        _error = 'Something went wrong. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
        _isGoogleLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F4),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const AuthHeader(
              title: 'Welcome back',
              subtitle: 'Log in to continue\nbuilding your habits.',
            ),
            const SizedBox(height: 32),
            
            AuthTextField(
              controller: _emailController,
              labelText: 'Email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AuthTextField(
              controller: _passwordController,
              labelText: 'Password',
              isPassword: true,
            ),
            const SizedBox(height: 12),
            ForgotPasswordLink(
              email: _emailController.text.trim(),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 8),
            
            // Email/Password Login Button
            AuthButton(
              label: 'Log In',
              onPressed: _login,
              isLoading: _isLoading,
            ),
            
            const SizedBox(height: 16),
            
            // Google Sign-In Button
            SocialLoginButton(
              label: 'Continue with Google',
              onPressed: _signInWithGoogle,
              isLoading: _isGoogleLoading,
              assetPath: 'assets/google_logo.png',
            ),
            
            const SizedBox(height: 16),
            AuthFooter(
              questionText: "Don't have an account?",
              actionText: 'Create account',
              onActionPressed: () => Navigator.pushNamed(context, '/signup'),
            ),
          ],
        ),
      ),
    );
  }
} 