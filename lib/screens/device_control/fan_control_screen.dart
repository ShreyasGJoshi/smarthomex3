import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class FanControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const FanControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<FanControlScreen> createState() => _FanControlScreenState();
}

class _FanControlScreenState extends State<FanControlScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fanSpinController;

  @override
  void initState() {
    super.initState();
    _fanSpinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // Base duration
    );
  }

  void _updateFanAnimation(int speed, bool isSwitchedOn) {
    if (isSwitchedOn && speed > 0) {
      // Adjust duration based on speed: faster for higher speed
      double newDurationSeconds = 1.5 / speed;
      _fanSpinController.duration =
          Duration(milliseconds: (newDurationSeconds * 1000).toInt());
      if (!_fanSpinController.isAnimating) {
        _fanSpinController.repeat();
      }
    } else {
      _fanSpinController.stop();
    }
  }

  @override
  void dispose() {
    _fanSpinController.dispose();
    super.dispose();
  }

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

  Future<void> _updateFanSpeed(int speed, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'speed': speed,
      });
      _logDeviceEvent(
          '$deviceName speed set to level $speed', widget.deviceId, deviceName, 'speed_change');
    } catch (e) {
      print('Error updating fan speed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Fan Control'),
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
          final int currentSpeed = (liveDeviceData['speed'] as num?)?.toInt() ?? 0;
          final IconData icon = getIconData(liveDeviceData);
          final Color iconColor = getColor(liveDeviceData);

          // Update animation based on the latest data
          _updateFanAnimation(currentSpeed, isSwitchedOn);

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
                  child: RotationTransition(
                    turns: _fanSpinController,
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
                        // If turning off, also set speed to 0
                        if (!value) {
                          await _updateFanSpeed(0, liveDeviceData['name']);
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
                  'Fan Speed: ${currentSpeed == 0 ? 'Off' : 'Level $currentSpeed'}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: currentSpeed.toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 3,
                  label: currentSpeed == 0 ? 'Off' : 'Level $currentSpeed',
                  onChanged: isSwitchedOn
                      ? (value) => _updateFanSpeed(value.toInt(), liveDeviceData['name'])
                      : null, // Disable slider if power is off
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
