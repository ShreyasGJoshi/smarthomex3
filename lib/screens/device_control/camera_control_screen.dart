import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class CameraControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const CameraControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<CameraControlScreen> createState() => _CameraControlScreenState();
}

class _CameraControlScreenState extends State<CameraControlScreen> {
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

  Future<void> _toggleRecording(bool isRecording, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'isRecording': isRecording,
      });
      _logDeviceEvent(
          '$deviceName recording ${isRecording ? 'started' : 'stopped'}',
          widget.deviceId,
          deviceName,
          'recording_toggle');
    } catch (e) {
      print('Error toggling recording: $e');
    }
  }

  Future<void> _simulateMotionDetection(
      String deviceName, String location) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'motionDetected': true,
      });
      _logDeviceEvent(
          'Motion detected by $deviceName in $location!',
          widget.deviceId,
          deviceName,
          'motion_detection');
      // Reset motion detected after a short delay
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          firestore.collection('devices').doc(widget.deviceId).update({
            'motionDetected': false,
          });
        }
      });
    } catch (e) {
      print('Error simulating motion detection: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Camera Control'),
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
          final bool isRecording = liveDeviceData['isRecording'] ?? false;
          final bool motionDetected = liveDeviceData['motionDetected'] ?? false;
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
                // Placeholder for live camera feed
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Theme.of(context).primaryColor, width: 2),
                  ),
                  child: Center(
                    child: Text(
                      isSwitchedOn ? 'Live Camera Feed (Placeholder)' : 'Camera Offline',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white54),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Camera Online:',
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recording:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: isRecording,
                      onChanged: isSwitchedOn
                          ? (value) => _toggleRecording(value, liveDeviceData['name'])
                          : null,
                      activeColor: Theme.of(context).primaryColor,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (motionDetected)
                  Center(
                    child: Text(
                      'Motion Detected!',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.orangeAccent),
                    ),
                  ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: isSwitchedOn
                        ? () => _simulateMotionDetection(
                        liveDeviceData['name'], liveDeviceData['location'])
                        : null,
                    child: const Text('Simulate Motion Detection'),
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
