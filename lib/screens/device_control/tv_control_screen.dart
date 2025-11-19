import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class TVControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const TVControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<TVControlScreen> createState() => _TVControlScreenState();
}

class _TVControlScreenState extends State<TVControlScreen> {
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

  Future<void> _updateChannel(int channel, String deviceName) async {
    // Basic validation to prevent negative channels
    if (channel < 1) return;
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'channel': channel,
      });
      _logDeviceEvent(
          '$deviceName channel changed to $channel',
          widget.deviceId,
          deviceName,
          'channel_change');
    } catch (e) {
      print('Error updating channel: $e');
    }
  }

  Future<void> _updateSource(String source, String deviceName) async {
    try {
      await firestore.collection('devices').doc(widget.deviceId).update({
        'source': source,
      });
      _logDeviceEvent(
          '$deviceName source changed to $source',
          widget.deviceId,
          deviceName,
          'source_change');
    } catch (e) {
      print('Error updating source: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'TV Control'),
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
              (liveDeviceData['volume'] as num?)?.toDouble() ?? 20.0;
          final int currentChannel =
              (liveDeviceData['channel'] as num?)?.toInt() ?? 1;
          final String currentSource = liveDeviceData['source'] ?? 'HDMI 1';
          final IconData icon = getIconData(liveDeviceData);
          final Color iconColor = getColor(liveDeviceData);

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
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
                  Text(
                    'Channel: $currentChannel',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: isSwitchedOn
                            ? () => _updateChannel(currentChannel - 1, liveDeviceData['name'])
                            : null,
                        child: const Icon(Icons.remove),
                      ),
                      const SizedBox(width: 20),
                      ElevatedButton(
                        onPressed: isSwitchedOn
                            ? () => _updateChannel(currentChannel + 1, liveDeviceData['name'])
                            : null,
                        child: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: currentSource,
                    decoration: const InputDecoration(
                      labelText: 'Input Source',
                      prefixIcon: Icon(Icons.input),
                    ),
                    items: ['HDMI 1', 'HDMI 2', 'AV', 'USB', 'Smart TV']
                        .map<DropdownMenuItem<String>>((source) =>
                        DropdownMenuItem<String>(value: source, child: Text(source)))
                        .toList(),
                    onChanged: isSwitchedOn
                        ? (value) {
                      if (value != null) {
                        _updateSource(value, liveDeviceData['name']);
                      }
                    }
                        : null,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
