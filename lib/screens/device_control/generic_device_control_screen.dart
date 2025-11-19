import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class GenericDeviceControlScreen extends StatelessWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const GenericDeviceControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  // Helper to get IconData from stored code point and font family
  IconData getIconData(Map<String, dynamic> data) {
    int codePoint = data['iconCodePoint'] ?? Icons.device_unknown.codePoint;
    String? fontFamily = data['iconFontFamily'] ?? 'MaterialIcons';
    return IconData(codePoint, fontFamily: fontFamily);
  }

  // Helper to get Color from stored color value
  Color getColor(Map<String, dynamic> data) {
    int colorValue = data['iconColorValue'] ?? Colors.grey.value;
    return Color(colorValue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(deviceData['name'] ?? 'Device Control'),
        backgroundColor: Theme.of(context).cardColor,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestore.collection('devices').doc(deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final liveData = snapshot.data!.data() as Map<String, dynamic>;
          final isSwitchedOn = liveData['isSwitchedOn'] ?? false;

          return Center(
            child: Text(
              '${liveData['name']} is currently ${isSwitchedOn ? 'ON' : 'OFF'}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          );
        },
      ),
    );
  }
}
