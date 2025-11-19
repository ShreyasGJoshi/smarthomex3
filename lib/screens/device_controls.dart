// 📁 lib/screens/device_controls.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DeviceControlsScreen extends StatelessWidget {
  const DeviceControlsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Device Controls'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('devices').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No devices found'));
          }
          final devices = snapshot.data!.docs;
          return ListView.builder(
            itemCount: devices.length,
            itemBuilder: (context, index) {
              final device = devices[index];
              final name = device['name'] ?? 'Unknown';
              final status = device['status'] ?? 'off';
              return ListTile(
                title: Text(name),
                subtitle: Text('Status: $status'),
                trailing: IconButton(
                  icon: Icon(
                    status == 'on' ? Icons.toggle_on : Icons.toggle_off,
                    color: status == 'on' ? Colors.green : Colors.grey,
                  ),
                  onPressed: () {
                    final newStatus = status == 'on' ? 'off' : 'on';
                    FirebaseFirestore.instance
                        .collection('devices')
                        .doc(device.id)
                        .update({'status': newStatus});
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
