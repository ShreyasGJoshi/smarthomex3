import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/screens/create_edit_scene_screen.dart';
import 'package:smarthomex3/services/firebase_services.dart';
import 'package:smarthomex3/utils/app_helpers.dart';

class SceneManagementScreen extends StatefulWidget {
  const SceneManagementScreen({super.key});

  @override
  State<SceneManagementScreen> createState() => _SceneManagementScreenState();
}

class _SceneManagementScreenState extends State<SceneManagementScreen> {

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

  /// Activates a scene by applying all its defined actions to the devices.
  Future<void> _activateScene(Map<String, dynamic> sceneData) async {
    try {
      final List<dynamic> actions = sceneData['actions'] ?? [];
      for (var action in actions) {
        final String deviceId = action['deviceId'];
        final String actionType = action['actionType'];
        final dynamic value = action['value'];
        final deviceRef = firestore.collection('devices').doc(deviceId);

        // Update device state based on the action type
        switch (actionType) {
          case 'turnOn':
            await deviceRef.update({'isSwitchedOn': true});
            break;
          case 'turnOff':
            await deviceRef.update({'isSwitchedOn': false});
            break;
          case 'setBrightness':
            await deviceRef.update({'brightness': value});
            break;
        // Add other cases for different actions (e.g., setTemperature, setVolume)
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scene "${sceneData['name']}" activated!')),
        );
        _logDeviceEvent('Scene "${sceneData['name']}" activated', 'N/A',
            sceneData['name'], 'scene_activated');
      }
    } catch (e) {
      print('Error activating scene: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to activate scene: $e')),
        );
      }
    }
  }

  /// Shows a confirmation dialog before deleting a scene.
  void _showDeleteConfirmation(
      BuildContext context, String sceneId, String sceneName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Scene', style: Theme.of(context).textTheme.titleLarge),
          content: Text(
              'Are you sure you want to delete scene "$sceneName"? This action cannot be undone.',
              style: Theme.of(context).textTheme.bodyMedium),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel', style: Theme.of(context).textTheme.labelLarge),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                try {
                  await firestore.collection('scenes').doc(sceneId).delete();
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Scene "$sceneName" deleted successfully.')),
                    );
                    _logDeviceEvent('Scene "$sceneName" deleted', 'N/A', sceneName,
                        'scene_deleted');
                  }
                } catch (e) {
                  print('Error deleting scene: $e');
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to delete scene: $e')),
                    );
                  }
                }
              },
              child: Text('Delete', style: Theme.of(context).textTheme.labelLarge),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scenes'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestore.collection('scenes').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final scenes = snapshot.data?.docs ?? [];
                if (scenes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(
                        'No scenes created yet. Tap + to create your first scene!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: Colors.white54),
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(15.0),
                  itemCount: scenes.length,
                  itemBuilder: (context, index) {
                    final sceneData = scenes[index].data() as Map<String, dynamic>;
                    final sceneId = scenes[index].id;
                    final String name = sceneData['name'] ?? 'Unnamed Scene';
                    final IconData icon = getIconData(sceneData);
                    final Color color = getColor(sceneData);
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Row(
                          children: [
                            Icon(icon, size: 40, color: color),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: Theme.of(context).textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${(sceneData['actions'] as List?)?.length ?? 0} device actions',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(color: Colors.white54),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.play_arrow,
                                  color: Theme.of(context).primaryColor, size: 30),
                              onPressed: () => _activateScene(sceneData),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.white70),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  createRoute(
                                    CreateEditSceneScreen(
                                      scene: {'id': sceneId, ...sceneData},
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.redAccent),
                              onPressed: () =>
                                  _showDeleteConfirmation(context, sceneId, name),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    createRoute(const CreateEditSceneScreen()),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Create New Scene'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
