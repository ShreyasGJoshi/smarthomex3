import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

/// Sends a command to the Raspberry Pi via Firestore.
///
/// [deviceName] must be the unique identifier, e.g., 'living_room_light'.
/// [action] must be 'on' or 'off'.
Future<void> sendCommandToPi(String deviceName, String action) async {
  // Ensure we have a logged-in user to associate the command with.
  final user = auth.currentUser;
  if (user == null) {
    print("Error: No user is logged in. Cannot send command.");
    return;
  }

  try {
    // Get a reference to the specific document for this user's Pi commands.
    final commandDocRef =
    firestore.collection('pi_commands').doc(user.uid);

    // Set the document data with the new command.
    // This will overwrite any previous command and trigger the listener on the Pi.
    await commandDocRef.set({
      'device': deviceName,
      'action': action,
      'timestamp': FieldValue.serverTimestamp(), // So the Pi knows it's a new command
    });
    print("✅ Command sent to Pi: Device='${deviceName}', Action='${action}'");
  } catch (e) {
    print("❌ Failed to send command to Pi: $e");
  }
}

