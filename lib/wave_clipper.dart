import 'package:flutter/material.dart';

/// Custom Clipper for Wave Bottom
/// Creates a wave-like shape for the bottom of the top section on the login screen.
class WaveBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 30); // Start from bottom-left, up by 30 units
    // First quadratic bezier curve for the left wave
    final firstControlPoint = Offset(size.width / 4, size.height);
    final firstEndPoint = Offset(size.width / 2.25, size.height - 30);
    path.quadraticBezierTo(firstControlPoint.dx, firstControlPoint.dy,
        firstEndPoint.dx, firstEndPoint.dy);
    // Second quadratic bezier curve for the right wave
    final secondControlPoint = Offset(size.width - (size.width / 3.25), size.height - 60);
    final secondEndPoint = Offset(size.width, size.height - 30);
    path.quadraticBezierTo(secondControlPoint.dx, secondControlPoint.dy,
        secondEndPoint.dx, secondEndPoint.dy);
    path.lineTo(size.width, 0); // Line to top-right
    path.close(); // Close the path to form a shape
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false; // No need to reclip if size doesn't change
  }
}
