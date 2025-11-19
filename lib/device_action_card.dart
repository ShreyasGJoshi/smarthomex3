import 'package:flutter/material.dart';

class DeviceActionCard extends StatefulWidget {
  final Map<String, dynamic> action;
  final List<Map<String, dynamic>> allDevices;
  final ValueChanged<Map<String, dynamic>> onChanged;
  final VoidCallback onRemove;

  const DeviceActionCard({
    super.key,
    required this.action,
    required this.allDevices,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<DeviceActionCard> createState() => _DeviceActionCardState();
}

class _DeviceActionCardState extends State<DeviceActionCard> {
  String? _selectedDeviceId;
  String? _selectedActionType;
  dynamic _actionValue;

  @override
  void initState() {
    super.initState();
    _selectedDeviceId = widget.action['deviceId'];
    _selectedActionType = widget.action['actionType'];
    _actionValue = widget.action['value'];
  }

  void _updateAction() {
    widget.onChanged({
      'deviceId': _selectedDeviceId,
      'actionType': _selectedActionType,
      'value': _actionValue,
    });
  }

  List<Map<String, String>> _getAvailableActionsForDevice(String? deviceId) {
    if (deviceId == null) return [];
    final device = widget.allDevices.firstWhere((d) => d['id'] == deviceId);
    final deviceType = device['type'];

    switch (deviceType) {
      case 'Light':
        return [
          {'type': 'turnOn', 'name': 'Turn On'},
          {'type': 'turnOff', 'name': 'Turn Off'},
          {'type': 'setBrightness', 'name': 'Set Brightness'},
        ];
      case 'Fan':
        return [
          {'type': 'turnOn', 'name': 'Turn On'},
          {'type': 'turnOff', 'name': 'Turn Off'},
          {'type': 'setSpeed', 'name': 'Set Speed'},
        ];
      default:
        return [
          {'type': 'turnOn', 'name': 'Turn On'},
          {'type': 'turnOff', 'name': 'Turn Off'},
        ];
    }
  }

  Widget _buildActionValueInput(String? actionType) {
    if (actionType == 'setBrightness') {
      return Slider(
        value: (_actionValue as double? ?? 50.0).clamp(0.0, 100.0),
        min: 0,
        max: 100,
        divisions: 100,
        label: (_actionValue as double? ?? 50.0).toInt().toString(),
        onChanged: (value) {
          if (mounted) {
            setState(() {
              _actionValue = value;
              _updateAction();
            });
          }
        },
      );
    }
    // Add other inputs for other action types (e.g., speed, temperature)
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final availableActions = _getAvailableActionsForDevice(_selectedDeviceId);

    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Device Action', style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            DropdownButtonFormField<String>(
              value: _selectedDeviceId,
              decoration: const InputDecoration(labelText: 'Select Device'),
              items: widget.allDevices.map((device) {
                return DropdownMenuItem<String>(
                  value: device['id'],
                  child: Text(device['name']),
                );
              }).toList(),
              onChanged: (value) {
                if (mounted) {
                  setState(() {
                    _selectedDeviceId = value;
                    _selectedActionType = null;
                    _actionValue = null;
                    _updateAction();
                  });
                }
              },
            ),
            if (_selectedDeviceId != null)
              DropdownButtonFormField<String>(
                value: _selectedActionType,
                decoration: const InputDecoration(labelText: 'Select Action'),
                items: availableActions.map((action) {
                  return DropdownMenuItem<String>(
                    value: action['type'],
                    child: Text(action['name']!),
                  );
                }).toList(),
                onChanged: (value) {
                  if (mounted) {
                    setState(() {
                      _selectedActionType = value;
                      // Set default values for actions that need them
                      if (value == 'setBrightness') _actionValue = 50.0;
                      _updateAction();
                    });
                  }
                },
              ),
            if (_selectedActionType != null)
              _buildActionValueInput(_selectedActionType),
          ],
        ),
      ),
    );
  }
}
