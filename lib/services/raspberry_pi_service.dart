import 'dart:convert';
import 'package:http/http.dart' as http;

// IMPORTANT: Replace with your Raspberry Pi's actual IP address
const String raspberryPiBaseUrl = 'http://192.168.31.18:5000';

/// Function to send commands to the Raspberry Pi.
Future<void> sendDeviceCommand(String deviceType, String action) async {
  final url = Uri.parse('$raspberryPiBaseUrl/device/$deviceType');
  try {
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"state": action}),
    );
    if (response.statusCode == 200) {
      print('$deviceType $action successful on Raspberry Pi');
    } else {
      print('Failed to $action $deviceType on Raspberry Pi: ${response.body}');
    }
  } catch (e) {
    print('Error sending command to Pi: $e');
  }
}
