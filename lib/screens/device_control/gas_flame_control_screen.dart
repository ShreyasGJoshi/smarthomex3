import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class GasFlameControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const GasFlameControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<GasFlameControlScreen> createState() => _GasFlameControlScreenState();
}

class _GasFlameControlScreenState extends State<GasFlameControlScreen> {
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

  Future<void> _updateIntensity(double intensity, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'intensity': intensity,
      });
      _logDeviceEvent(
          '$deviceName intensity set to ${(intensity * 100).toInt()}%',
          widget.deviceId,
          deviceName,
          'intensity_change');
    } catch (e) {
      print('Error updating intensity: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Gas Flame Control'),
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
          final double currentIntensity =
              (liveDeviceData['intensity'] as num?)?.toDouble() ?? 0.0;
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
                      'Gas Flow:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        await firestore.collection('devices').doc(widget.deviceId).update({'isSwitchedOn': value});
                        if (!value) {
                          // If turning off, also set intensity to 0
                          await _updateIntensity(0.0, liveDeviceData['name']);
                        }
                        _logDeviceEvent('${liveDeviceData['name']} turned ${value ? 'ON' : 'OFF'}', widget.deviceId, liveDeviceData['name'], 'toggle');
                      },
                      activeColor: Theme.of(context).primaryColor,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Intensity: ${(currentIntensity * 100).toInt()}%',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: currentIntensity,
                  min: 0.0,
                  max: 1.0,
                  divisions: 10,
                  label: '${(currentIntensity * 100).toInt()}%',
                  onChanged: isSwitchedOn
                      ? (value) => _updateIntensity(value, liveDeviceData['name'])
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
