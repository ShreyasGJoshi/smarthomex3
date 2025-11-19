import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Future<void> resetPassword(BuildContext context) async {
  final TextEditingController controller = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Reset Password'),
      content: Form(
        key: formKey,
        child: TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'Enter your email'),
          validator: (value) =>
          value == null || !value.contains('@') ? 'Enter valid email' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            if (formKey.currentState!.validate()) {
              try {
                await FirebaseAuth.instance
                    .sendPasswordResetEmail(email: controller.text.trim());
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password reset email sent')),
                  );
                }
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to send reset email')),
                );
              }
            }
          },
          child: const Text('Send'),
        ),
      ],
    ),
  );
}

Future<void> signOutUser() async {
  await FirebaseAuth.instance.signOut();
}

Future<User?> signInWithGoogle(BuildContext context) async {
  // Stub logic (replace with actual Google Sign-In if needed)
  return FirebaseAuth.instance.currentUser;
}
