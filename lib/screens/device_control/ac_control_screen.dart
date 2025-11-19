import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class ACControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const ACControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<ACControlScreen> createState() => _ACControlScreenState();
}

class _ACControlScreenState extends State<ACControlScreen> {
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

  /// Logs a device event to Firestore.
  Future<void> _logDeviceEvent(
      String message, String deviceId, String deviceName, String eventType) async {
    try {
      await firestore.collection('device_events').add({
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'deviceId': deviceId,
        'deviceName': deviceName,
        'eventType': eventType,
        'userId': auth.currentUser?.uid,
      });
    } catch (e) {
      print('Error logging device event: $e');
    }
  }

  Future<void> _updateTemperature(double temperature, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'temperature': temperature,
      });
      _logDeviceEvent(
          '$deviceName temperature set to ${temperature.toInt()}°C',
          widget.deviceId,
          deviceName,
          'temperature_change');
    } catch (e) {
      print('Error updating temperature: $e');
    }
  }

  Future<void> _updateMode(String mode, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'mode': mode,
      });
      _logDeviceEvent(
          '$deviceName mode changed to $mode', widget.deviceId, deviceName, 'mode_change');
    } catch (e) {
      print('Error updating mode: $e');
    }
  }

  Future<void> _updateFanSpeed(int speed, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'fanSpeed': speed,
      });
      _logDeviceEvent(
          '$deviceName fan speed set to $speed', widget.deviceId, deviceName, 'fan_speed_change');
    } catch (e) {
      print('Error updating AC fan speed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'AC Control'),
        backgroundColor: Theme.of(context).cardColor,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestore.collection('devices').doc(widget.deviceId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final liveDeviceData = snapshot.data!.data() as Map<String, dynamic>;
          final bool isSwitchedOn = liveDeviceData['isSwitchedOn'] ?? false;
          final double currentTemperature =
              (liveDeviceData['temperature'] as num?)?.toDouble() ?? 24.0;
          final String currentMode = liveDeviceData['mode'] ?? 'Cool';
          final int currentFanSpeed =
              (liveDeviceData['fanSpeed'] as num?)?.toInt() ?? 1;
          final IconData icon = getIconData(liveDeviceData);
          final Color iconColor = getColor(liveDeviceData);

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${liveDeviceData['name']} Status:',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Text(
                  'Location: ${liveDeviceData['location'] ?? 'N/A'}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSwitchedOn ? iconColor.withOpacity(0.15) : Colors.transparent,
                      boxShadow: isSwitchedOn
                          ? [
                        BoxShadow(
                          color: iconColor.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ]
                          : [],
                    ),
                    child: Icon(
                      icon,
                      size: 100,
                      color: isSwitchedOn ? iconColor : Colors.grey[800],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Power:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        await firestore.collection('devices').doc(widget.deviceId).update({'isSwitchedOn': value});
                        _logDeviceEvent('${liveDeviceData['name']} turned ${value ? 'ON' : 'OFF'}', widget.deviceId, liveDeviceData['name'], 'toggle');
                      },
                      activeColor: Theme.of(context).primaryColor,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Temperature: ${currentTemperature.toInt()}°C',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: currentTemperature,
                  min: 16,
                  max: 30,
                  divisions: 14,
                  label: currentTemperature.toInt().toString(),
                  onChanged: isSwitchedOn
                      ? (value) => _updateTemperature(value, liveDeviceData['name'])
                      : null,
                  activeColor: Theme.of(context).primaryColor,
                  inactiveColor: Colors.grey[700],
                ),
                const SizedBox(height: 20),
                Text(
                  'Mode:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('Cool'),
                      selected: currentMode == 'Cool',
                      onSelected: isSwitchedOn
                          ? (selected) {
                        if (selected) _updateMode('Cool', liveDeviceData['name']);
                      }
                          : null,
                      selectedColor: Theme.of(context).primaryColor,
                      backgroundColor: Theme.of(context).cardColor,
                    ),
                    ChoiceChip(
                      label: const Text('Heat'),
                      selected: currentMode == 'Heat',
                      onSelected: isSwitchedOn
                          ? (selected) {
                        if (selected) _updateMode('Heat', liveDeviceData['name']);
                      }
                          : null,
                      selectedColor: Theme.of(context).primaryColor,
                      backgroundColor: Theme.of(context).cardColor,
                    ),
                    ChoiceChip(
                      label: const Text('Fan'),
                      selected: currentMode == 'Fan',
                      onSelected: isSwitchedOn
                          ? (selected) {
                        if (selected) _updateMode('Fan', liveDeviceData['name']);
                      }
                          : null,
                      selectedColor: Theme.of(context).primaryColor,
                      backgroundColor: Theme.of(context).cardColor,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Fan Speed: Level $currentFanSpeed',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: currentFanSpeed.toDouble(),
                  min: 1,
                  max: 3,
                  divisions: 2,
                  label: currentFanSpeed.toString(),
                  onChanged: isSwitchedOn
                      ? (value) => _updateFanSpeed(value.toInt(), liveDeviceData['name'])
                      : null,
                  activeColor: Theme.of(context).primaryColor,
                  inactiveColor: Colors.grey[700],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
