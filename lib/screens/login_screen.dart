import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smarthomex3/screens/home_screen.dart';
import 'package:smarthomex3/services/auth_service.dart';
import 'package:smarthomex3/utils/app_helpers.dart';
import 'package:url_launcher/url_launcher.dart';

import '../wave_clipper.dart';

/// Login Screen
/// Allows users to log in with email/password or Google, and navigate to sign up/reset password.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  String _errorMessage = '';
  bool _obscurePassword = true;

  /// Handles email/password login.
  Future<void> _loginWithEmailPassword() async {
    if (mounted) setState(() => _errorMessage = '');
    try {
      await signInWithEmail(
          _emailController.text.trim(), _passwordController.text.trim());
      if (mounted) {
        Navigator.pushReplacement(context, createRoute(const HomePage()));
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message ?? 'Login failed.');
    } catch (e) {
      if (mounted) setState(() => _errorMessage = 'An unexpected error occurred.');
      print('Error during email/password login: $e');
    }
  }

  /// Toggles the visibility of the password in the text field.
  void _togglePasswordVisibility() {
    if (mounted) setState(() => _obscurePassword = !_obscurePassword);
  }

  /// Launches the Google signup URL.
  Future<void> _launchSignup() async {
    final url = Uri.parse('https://accounts.google.com/signup');
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with wave design
            ClipPath(
              clipper: WaveBottomClipper(),
              child: Container(
                height: screenHeight * 0.4,
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/background.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 0.8, sigmaY: 0.8),
                  child: Container(
                    color: Colors.black.withOpacity(0.3),
                    child: Stack(
                      children: [
                        Positioned(
                          top: screenHeight * 0.1,
                          left: 40,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Image.asset('assets/icons/app_icon.png', height: 80),
                              const SizedBox(height: 15),
                              Text(
                                'Welcome',
                                style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: Colors.white),
                              ).animate().fadeIn(duration: 1000.ms),
                              const SizedBox(height: 8),
                              Text(
                                'Login to your account',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white70),
                              ).animate().fadeIn(delay: 300.ms, duration: 1000.ms),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Login form
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 50),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: Theme.of(context).textTheme.bodyMedium,
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    style: Theme.of(context).textTheme.bodyMedium,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        ),
                        onPressed: _togglePasswordVisibility,
                      ),
                    ),
                  ),
                  if (_errorMessage.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (v) => setState(() => _rememberMe = v!),
                            ),
                            Flexible(
                              child: Text(
                                'Remember me',
                                style: Theme.of(context).textTheme.bodyMedium,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => resetPassword(context),
                        child: Text(
                          'Forgot Password?',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.lightBlue),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loginWithEmailPassword,
                      child: const Text('Login'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        UserCredential? userCredential = await signInWithGoogle(context);
                        if (userCredential != null && mounted) {
                          Navigator.pushReplacement(context, createRoute(const HomePage()));
                        }
                      },
                      icon: Image.asset('assets/icons/google_logo.png', height: 24),
                      label: const Text('Sign in with Google'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _launchSignup,
                    child: Text.rich(
                      TextSpan(
                        text: "Don't have an account? ",
                        style: Theme.of(context).textTheme.bodyMedium,
                        children: [
                          TextSpan(
                            text: 'Sign Up',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).primaryColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
