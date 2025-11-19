import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {

  @override
  void initState() {
    super.initState();
    // After a delay, check auth state and navigate automatically
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        final user = auth.currentUser;
        if (user != null) {
          // If user is logged in, go to home
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          // If not logged in, go to login
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.grey[900]!,
              Theme.of(context).scaffoldBackgroundColor,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/icons/app_icon.png', width: 150)
                  .animate()
                  .slideY(
                  begin: 0.5,
                  end: 0,
                  duration: 800.ms,
                  curve: Curves.easeOutCubic)
                  .fadeIn(duration: 800.ms),
              const SizedBox(height: 25),
              Text(
                'Welcome to',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white, // Ensure text is always visible
                ),
              )
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 800.ms)
                  .slideY(begin: 0.2, end: 0),
              AnimatedTextKit(
                isRepeatingAnimation: false,
                animatedTexts: [
                  TypewriterAnimatedText(
                    'SmartHomeX',
                    textStyle: Theme.of(context)
                        .textTheme
                        .headlineLarge!
                        .copyWith(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Bolt',
                        color: Colors.white),
                    speed: const Duration(milliseconds: 100),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
