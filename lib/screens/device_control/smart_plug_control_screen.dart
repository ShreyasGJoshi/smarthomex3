import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class SmartPlugControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const SmartPlugControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<SmartPlugControlScreen> createState() => _SmartPlugControlScreenState();
}

class _SmartPlugControlScreenState extends State<SmartPlugControlScreen> {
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

  Future<void> _simulatePowerConsumption(String deviceName) async {
    try {
      // Simulate a random power consumption value (e.g., between 10W and 60W)
      final double newConsumption = (10 + (DateTime.now().second % 50)).toDouble();
      await firestore.collection('devices').doc(widget.deviceId).update({
        'powerConsumption': newConsumption,
      });
      _logDeviceEvent(
          '$deviceName simulated power consumption: ${newConsumption.toStringAsFixed(2)}W',
          widget.deviceId,
          deviceName,
          'power_consumption_update');
    } catch (e) {
      print('Error simulating power consumption: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Smart Plug Control'),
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
          final double powerConsumption =
              (liveDeviceData['powerConsumption'] as num?)?.toDouble() ?? 0.0;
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
                  'Current Power Consumption: ${powerConsumption.toStringAsFixed(2)} W',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: isSwitchedOn
                        ? () => _simulatePowerConsumption(liveDeviceData['name'])
                        : null,
                    child: const Text('Simulate Power Reading'),
                  ),
                ),
                const SizedBox(height: 30),
                // Placeholder for historical power consumption chart
                Text(
                  'Historical Power Consumption (Placeholder):',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Center(
                    child: Text(
                      'A chart showing power trends would go here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white54),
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
