import 'package:flutter/material.dart';

/// Creates a custom page route with a fade and scale transition.
PageRouteBuilder createRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 400), // Controls the speed of the transition
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // Define the fade animation
      var fadeTween = Tween<double>(begin: 0.0, end: 1.0);
      var fadeAnimation = fadeTween.animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeIn,
        ),
      );

      // Define the scale animation
      var scaleTween = Tween<double>(begin: 0.95, end: 1.0);
      var scaleAnimation = scaleTween.animate(
        CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOut,
        ),
      );

      // Combine both animations
      return FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(
          scale: scaleAnimation,
          child: child,
        ),
      );
    },
  );
}
