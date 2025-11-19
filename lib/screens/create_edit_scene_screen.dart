import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smarthomex3/services/firebase_services.dart';
import 'package:smarthomex3/widgets/device_action_card.dart';

import '../device_action_card.dart';

class CreateEditSceneScreen extends StatefulWidget {
  final Map<String, dynamic>? scene; // Null for create, data for edit

  const CreateEditSceneScreen({super.key, this.scene});

  @override
  State<CreateEditSceneScreen> createState() => _CreateEditSceneScreenState();
}

class _CreateEditSceneScreenState extends State<CreateEditSceneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  IconData _selectedIcon = Icons.lightbulb_outline; // Default icon
  Color _selectedColor = Colors.blueGrey; // Default color
  List<Map<String, dynamic>> _deviceActions = [];
  List<Map<String, dynamic>> _allDevices = []; // To fetch all available devices

  @override
  void initState() {
    super.initState();
    _fetchAllDevices();
    if (widget.scene != null) {
      _nameController.text = widget.scene!['name'] ?? '';
      _selectedIcon = IconData(widget.scene!['iconCodePoint'],
          fontFamily: widget.scene!['iconFontFamily']);
      _selectedColor = Color(widget.scene!['iconColorValue']);
      _deviceActions =
      List<Map<String, dynamic>>.from(widget.scene!['actions'] ?? []);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _fetchAllDevices() async {
    try {
      final snapshot = await firestore.collection('devices').get();
      if (mounted) {
        setState(() {
          _allDevices = snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
              .toList();
        });
      }
    } catch (e) {
      print('Error fetching devices: $e');
    }
  }

  void _addDeviceAction() {
    if (mounted) {
      setState(() {
        _deviceActions.add({
          'deviceId': null,
          'actionType': null,
          'value': null,
        });
      });
    }
  }

  void _removeDeviceAction(int index) {
    if (mounted) {
      setState(() {
        _deviceActions.removeAt(index);
      });
    }
  }

  Future<void> _saveScene() async {
    if (_formKey.currentState!.validate()) {
      try {
        final sceneData = {
          'name': _nameController.text.trim(),
          'iconCodePoint': _selectedIcon.codePoint,
          'iconFontFamily': _selectedIcon.fontFamily,
          'iconColorValue': _selectedColor.value,
          'actions': _deviceActions,
          'createdAt': FieldValue.serverTimestamp(),
          'userId': auth.currentUser?.uid,
        };

        if (widget.scene == null) {
          // Create new scene
          await firestore.collection('scenes').add(sceneData);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Scene created successfully!')),
            );
          }
        } else {
          // Update existing scene
          await firestore
              .collection('scenes')
              .doc(widget.scene!['id'])
              .update(sceneData);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Scene updated successfully!')),
            );
          }
        }
        if (mounted) {
          Navigator.pop(context); // Go back to scene list
        }
      } catch (e) {
        print('Error saving scene: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save scene: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scene == null ? 'Create New Scene' : 'Edit Scene'),
        backgroundColor: Theme.of(context).cardColor,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Scene Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a scene name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Text('Scene Icon:', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildIconChoice(Icons.bedtime, 'Good Night'),
                  _buildIconChoice(Icons.wb_sunny, 'Morning'),
                  _buildIconChoice(Icons.movie, 'Movie Night'),
                  _buildIconChoice(Icons.directions_walk, 'Away Mode'),
                ],
              ),
              const SizedBox(height: 20),
              Text('Scene Color:', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _buildColorChoice(Colors.blueGrey),
                  _buildColorChoice(Colors.amber),
                  _buildColorChoice(Colors.deepPurple),
                  _buildColorChoice(Colors.lightGreen),
                ],
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Device Actions:',
                      style: Theme.of(context).textTheme.titleMedium),
                  ElevatedButton.icon(
                    onPressed: _addDeviceAction,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Action'),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _deviceActions.length,
                itemBuilder: (context, index) {
                  return DeviceActionCard(
                    key: ValueKey(_deviceActions[index]),
                    action: _deviceActions[index],
                    allDevices: _allDevices,
                    onChanged: (updatedAction) {
                      if (mounted) {
                        setState(() {
                          _deviceActions[index] = updatedAction;
                        });
                      }
                    },
                    onRemove: () => _removeDeviceAction(index),
                  );
                },
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveScene,
                  child: Text(widget.scene == null ? 'Save Scene' : 'Update Scene'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconChoice(IconData icon, String tooltip) {
    return ChoiceChip(
      label: Icon(icon, color: _selectedIcon == icon ? Colors.white : Colors.white70),
      selected: _selectedIcon == icon,
      onSelected: (selected) {
        if (selected && mounted) {
          setState(() => _selectedIcon = icon);
        }
      },
      selectedColor: Theme.of(context).primaryColor,
      backgroundColor: Theme.of(context).cardColor,
      tooltip: tooltip,
    );
  }

  Widget _buildColorChoice(Color color) {
    return GestureDetector(
      onTap: () {
        if (mounted) {
          setState(() => _selectedColor = color);
        }
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: _selectedColor == color ? Colors.white : Colors.transparent,
            width: 3,
          ),
        ),
      ),
    );
  }
}
