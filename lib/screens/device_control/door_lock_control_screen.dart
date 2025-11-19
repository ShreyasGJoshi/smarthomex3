import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class DoorLockControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const DoorLockControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<DoorLockControlScreen> createState() => _DoorLockControlScreenState();
}

class _DoorLockControlScreenState extends State<DoorLockControlScreen> {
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

  Future<void> _toggleLock(bool isLocked, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'isLocked': isLocked,
      });
      _logDeviceEvent(
          '$deviceName ${isLocked ? 'locked' : 'unlocked'}',
          widget.deviceId,
          deviceName,
          'lock_toggle');
    } catch (e) {
      print('Error toggling lock: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Door Lock Control'),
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
          final bool isSwitchedOn = liveDeviceData['isSwitchedOn'] ?? false; // Represents if the lock is online
          final bool isLocked = liveDeviceData['isLocked'] ?? false;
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
                      isLocked ? icon : Icons.lock_open_outlined, // Change icon based on state
                      size: 100,
                      color: isSwitchedOn
                          ? (isLocked ? iconColor : Colors.green)
                          : Colors.grey[800],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Device Online:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: isSwitchedOn,
                      onChanged: (value) async {
                        await firestore.collection('devices').doc(widget.deviceId).update({'isSwitchedOn': value});
                        _logDeviceEvent('${liveDeviceData['name']} online status: ${value ? 'Online' : 'Offline'}', widget.deviceId, liveDeviceData['name'], 'online_status');
                      },
                      activeColor: Theme.of(context).primaryColor,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'Lock Status: ${isLocked ? 'Locked' : 'Unlocked'}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: isLocked ? Colors.redAccent : Colors.greenAccent,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Center(
                  child: SizedBox(
                    width: 200,
                    height: 60,
                    child: ElevatedButton.icon(
                      onPressed: isSwitchedOn
                          ? () => _toggleLock(!isLocked, liveDeviceData['name'])
                          : null,
                      icon: Icon(isLocked ? Icons.lock_open : Icons.lock),
                      label: Text(isLocked ? 'Unlock' : 'Lock', style: Theme.of(context).textTheme.titleMedium),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isLocked ? Colors.green : Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
