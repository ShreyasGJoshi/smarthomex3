import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class TemperatureSensorControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const TemperatureSensorControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<TemperatureSensorControlScreen> createState() =>
      _TemperatureSensorControlScreenState();
}

class _TemperatureSensorControlScreenState
    extends State<TemperatureSensorControlScreen> {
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

  // Simulate updating sensor data (for demonstration purposes)
  Future<void> _simulateSensorUpdate(String deviceName) async {
    try {
      final double newTemp = (20 + (DateTime.now().second % 10)).toDouble(); // Example: 20-29°C
      final double newHumidity = (40 + (DateTime.now().minute % 20)).toDouble(); // Example: 40-59%
      await firestore.collection('devices').doc(widget.deviceId).update({
        'temperature': newTemp,
        'humidity': newHumidity,
      });
      _logDeviceEvent(
          '$deviceName simulated update: Temp ${newTemp.toStringAsFixed(1)}°C, Hum ${newHumidity.toStringAsFixed(1)}%',
          widget.deviceId,
          deviceName,
          'sensor_update');
    } catch (e) {
      print('Error simulating sensor update: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deviceData['name'] ?? 'Temperature Sensor'),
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
          final double currentTemperature =
              (liveDeviceData['temperature'] as num?)?.toDouble() ?? 0.0;
          final double currentHumidity =
              (liveDeviceData['humidity'] as num?)?.toDouble() ?? 0.0;
          final IconData icon = getIconData(liveDeviceData);
          final Color iconColor = getColor(liveDeviceData);

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${liveDeviceData['name']} Readings:',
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
                      color: iconColor.withOpacity(0.15),
                      boxShadow: [
                        BoxShadow(
                          color: iconColor.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      icon,
                      size: 100,
                      color: iconColor,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  color: Theme.of(context).cardColor,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Temperature:',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${currentTemperature.toStringAsFixed(1)}°C',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: Theme.of(context).primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Humidity:',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${currentHumidity.toStringAsFixed(1)}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: Theme.of(context).primaryColor),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Center(
                  child: ElevatedButton(
                    onPressed: () => _simulateSensorUpdate(liveDeviceData['name']),
                    child: const Text('Simulate New Reading'),
                  ),
                ),
                const SizedBox(height: 20),
                // Placeholder for historical data chart
                Text(
                  'Historical Data (Placeholder):',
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
                      'A chart showing temperature/humidity trends would go here.',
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
