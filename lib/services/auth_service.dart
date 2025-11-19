import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smarthomex3/services/firebase_services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Handles Google Sign-In.
Future<UserCredential?> signInWithGoogle(BuildContext context) async {
  try {
    final GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();
    if (googleSignInAccount != null) {
      final GoogleSignInAuthentication googleSignInAuthentication =
      await googleSignInAccount.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleSignInAuthentication.accessToken,
        idToken: googleSignInAuthentication.idToken,
      );
      return await auth.signInWithCredential(credential);
    }
    return null;
  } on FirebaseAuthException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Firebase Auth error: ${e.message}')),
    );
    return null;
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Error signing in with Google.')),
    );
    return null;
  }
}

/// Handles Email/Password Sign-In.
Future<UserCredential> signInWithEmail(String email, String password) async {
  return await auth.signInWithEmailAndPassword(email: email, password: password);
}

/// Handles user sign-out.
Future<void> signOut() async {
  await auth.signOut();
  await googleSignIn.signOut();
}

/// Launches the password reset URL.
Future<void> resetPassword(BuildContext context) async {
  final Uri resetPasswordUrl =
  Uri.parse('https://accounts.google.com/signin/v2/recoveryidentifier');
  if (!await launchUrl(resetPasswordUrl, mode: LaunchMode.externalApplication)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not launch reset password URL.')),
    );
  }
}
