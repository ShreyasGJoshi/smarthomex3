import 'package:flutter/material.dart';

class LightControlScreen extends StatelessWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const LightControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(deviceData['name'] ?? 'Light Control')),
      body: Center(
        child: Text('Controls for ${deviceData['name']}'),
      ),
    );
  }
}
