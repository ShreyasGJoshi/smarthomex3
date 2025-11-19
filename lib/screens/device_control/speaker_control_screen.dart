import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class SpeakerControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const SpeakerControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<SpeakerControlScreen> createState() => _SpeakerControlScreenState();
}

class _SpeakerControlScreenState extends State<SpeakerControlScreen> {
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

  Future<void> _updateVolume(double volume, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'volume': volume,
      });
      _logDeviceEvent(
          '$deviceName volume set to ${volume.toInt()}',
          widget.deviceId,
          deviceName,
          'volume_change');
    } catch (e) {
      print('Error updating volume: $e');
    }
  }

  Future<void> _toggleMute(bool isMuted, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'isMuted': isMuted,
      });
      _logDeviceEvent(
          '$deviceName ${isMuted ? 'muted' : 'unmuted'}',
          widget.deviceId,
          deviceName,
          'mute_toggle');
    } catch (e) {
      print('Error toggling mute: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Speaker Control'),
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
          final double currentVolume =
              (liveDeviceData['volume'] as num?)?.toDouble() ?? 50.0;
          final bool isMuted = liveDeviceData['isMuted'] ?? false;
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
                  'Volume: ${currentVolume.toInt()}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: currentVolume,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: currentVolume.toInt().toString(),
                  onChanged: isSwitchedOn
                      ? (value) => _updateVolume(value, liveDeviceData['name'])
                      : null,
                  activeColor: Theme.of(context).primaryColor,
                  inactiveColor: Colors.grey[700],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mute:',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Switch(
                      value: isMuted,
                      onChanged: isSwitchedOn
                          ? (value) => _toggleMute(value, liveDeviceData['name'])
                          : null,
                      activeColor: Theme.of(context).primaryColor,
                      inactiveTrackColor: Colors.grey[600],
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                // Placeholder for music playback controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous, size: 40),
                      onPressed: isSwitchedOn
                          ? () => _logDeviceEvent(
                          '${liveDeviceData['name']} skipped previous',
                          widget.deviceId,
                          liveDeviceData['name'],
                          'music_control')
                          : null,
                      color: isSwitchedOn ? Colors.white : Colors.grey[700],
                    ),
                    IconButton(
                      icon: Icon(
                          isSwitchedOn ? Icons.pause_circle_filled : Icons.play_circle_filled,
                          size: 60),
                      onPressed: isSwitchedOn
                          ? () => _logDeviceEvent(
                          '${liveDeviceData['name']} toggled play/pause',
                          widget.deviceId,
                          liveDeviceData['name'],
                          'music_control')
                          : null,
                      color: isSwitchedOn ? Theme.of(context).primaryColor : Colors.grey[700],
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next, size: 40),
                      onPressed: isSwitchedOn
                          ? () => _logDeviceEvent(
                          '${liveDeviceData['name']} skipped next',
                          widget.deviceId,
                          liveDeviceData['name'],
                          'music_control')
                          : null,
                      color: isSwitchedOn ? Colors.white : Colors.grey[700],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
