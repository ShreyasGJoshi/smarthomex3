import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  /// Determines the appropriate icon and color for a given event type.
  Map<String, dynamic> _getEventIcon(String eventType, BuildContext context) {
    switch (eventType) {
      case 'toggle':
      case 'online_status':
        return {'icon': Icons.power_settings_new, 'color': Theme.of(context).primaryColor};
      case 'brightness_change':
      case 'color_change':
        return {'icon': Icons.lightbulb, 'color': Colors.amber};
      case 'speed_change':
      case 'fan_speed_change':
        return {'icon': Icons.air, 'color': Colors.lightBlueAccent};
      case 'volume_change':
      case 'mute_toggle':
      case 'music_control':
        return {'icon': Icons.volume_up, 'color': Colors.purpleAccent};
      case 'temperature_change':
      case 'mode_change':
        return {'icon': Icons.ac_unit, 'color': Colors.cyan};
      case 'intensity_change':
        return {'icon': Icons.local_fire_department, 'color': Colors.orange};
      case 'lock_toggle':
        return {'icon': Icons.lock, 'color': Colors.brown};
      case 'sensor_update':
        return {'icon': Icons.sensors, 'color': Colors.redAccent};
      case 'recording_toggle':
      case 'motion_detection':
        return {'icon': Icons.videocam, 'color': Colors.green};
      case 'power_consumption_update':
        return {'icon': Icons.power, 'color': Colors.grey};
      case 'scene_activated':
        return {'icon': Icons.play_circle_fill, 'color': Theme.of(context).primaryColor};
      case 'device_added':
        return {'icon': Icons.add_box, 'color': Colors.lightGreen};
      case 'device_deleted':
        return {'icon': Icons.delete_forever, 'color': Colors.red};
      case 'scene_created':
      case 'scene_updated':
      case 'scene_deleted':
        return {'icon': Icons.palette, 'color': Colors.deepPurple};
      default:
        return {'icon': Icons.info_outline, 'color': Colors.white70};
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Log'),
        backgroundColor: Theme.of(context).cardColor,
      ),
      body: user == null
          ? const Center(child: Text('Please log in to see your activity.'))
          : StreamBuilder<QuerySnapshot>(
        // This query fetches events from the 'device_events' collection.
        // It is filtered to show only events for the current user and is
        // ordered by the newest events first.
        stream: firestore
            .collection('device_events')
            .where('userId', isEqualTo: user.uid)
            .orderBy('timestamp', descending: true)
            .limit(50)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            // This error often means you need to create an index in Firebase.
            // The terminal will print a link to create it automatically.
            print(" Firestore Error: ${snapshot.error}");
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Error loading activity. You may need to create a database index in Firebase. See the debug console for a link.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = snapshot.data?.docs ?? [];
          if (events.isEmpty) {
            return Center(
              child: Text(
                'No activity recorded yet.',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white54),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(15.0),
            itemCount: events.length,
            itemBuilder: (context, index) {
              final eventData = events[index].data() as Map<String, dynamic>;
              final String message = eventData['message'] ?? 'No message';
              final Timestamp? timestamp = eventData['timestamp'];
              final String deviceName = eventData['deviceName'] ?? 'N/A';
              final String eventType = eventData['eventType'] ?? 'N/A';

              final String formattedTime = timestamp != null
                  ? DateFormat('MMM d, yyyy hh:mm a').format(timestamp.toDate())
                  : 'No timestamp';

              final iconData = _getEventIcon(eventType, context);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(iconData['icon'], color: iconData['color'], size: 30),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 5),
                            Text(
                              formattedTime,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.white54),
                            ),
                            if (deviceName != 'N/A')
                              Text(
                                'Device: $deviceName',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: Colors.white54),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
