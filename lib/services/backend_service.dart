import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> sendDeviceStatusToPi(String deviceId, String status) async {
  final url = Uri.parse('http://your-pi-ip-address/update-device');
  final body = json.encode({'id': deviceId, 'status': status});

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: body,
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to send status to Raspberry Pi');
  }
}

Future<void> updateDeviceStatus(String deviceId, String status) async {
  await FirebaseFirestore.instance
      .collection('devices')
      .doc(deviceId)
      .update({'status': status});
}