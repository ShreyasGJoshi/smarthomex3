import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smarthomex3/services/firebase_services.dart';

class EnergyMonitoringScreen extends StatefulWidget {
  const EnergyMonitoringScreen({super.key});

  @override
  State<EnergyMonitoringScreen> createState() => _EnergyMonitoringScreenState();
}

class _EnergyMonitoringScreenState extends State<EnergyMonitoringScreen> {
  double _electricityRate = 7.5; // Default rate per unit (kWh) for India

  @override
  void initState() {
    super.initState();
    _loadElectricityRate();
  }

  /// Loads the user's saved electricity rate from Firestore.
  Future<void> _loadElectricityRate() async {
    final user = auth.currentUser;
    if (user != null) {
      final doc = await firestore.collection('users').doc(user.uid).get();
      if (doc.exists && doc.data()!.containsKey('electricityRate') && mounted) {
        setState(() {
          _electricityRate = (doc.data()!['electricityRate'] as num).toDouble().clamp(5.0, 15.0);
        });
      }
    }
  }

  /// Saves the new electricity rate to Firestore for the current user.
  Future<void> _saveElectricityRate(double rate) async {
    final user = auth.currentUser;
    if (user != null) {
      await firestore.collection('users').doc(user.uid).set(
        {'electricityRate': rate},
        SetOptions(merge: true),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Electricity rate updated.')),
        );
      }
    }
  }

  /// Shows a dialog with a QR code for UPI payment.
  void _showPayWithQrDialog(double amount) {
    // **IMPORTANT**: Replace with your actual UPI ID and Name
    const upiId = 'your-upi-id@ybl';
    const payeeName = 'SmartHomeX Billing';
    final transactionNote = 'SmartHomeX Electricity Bill';

    // Format the amount to two decimal places
    final formattedAmount = amount.toStringAsFixed(2);

    // Create the UPI payment string
    final upiString = 'upi://pay?pa=$upiId&pn=$payeeName&am=$formattedAmount&cu=INR&tn=$transactionNote';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pay with UPI'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Scan the QR code with any UPI app to pay ₹$formattedAmount',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              height: 200,
              child: QrImageView(
                data: upiString,
                version: QrVersions.auto,
                backgroundColor: Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Energy Monitoring'),
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: Theme.of(context).textTheme.titleLarge,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection('devices')
            .where('type', isEqualTo: 'Smart Plug')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final smartPlugs = snapshot.data?.docs ?? [];
          double totalCurrentConsumption = 0.0;
          for (var doc in smartPlugs) {
            final data = doc.data() as Map<String, dynamic>;
            totalCurrentConsumption +=
                (data['powerConsumption'] as num?)?.toDouble() ?? 0.0;
          }

          final double estimatedDailyConsumptionKWh =
              (totalCurrentConsumption * 24) / 1000;
          final double estimatedDailyCost =
              estimatedDailyConsumptionKWh * _electricityRate;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Overall Home Consumption',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Current Usage:',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              '${totalCurrentConsumption.toStringAsFixed(2)} W',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                  color: Theme.of(context).primaryColor),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Estimated Daily Cost:',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (totalCurrentConsumption == 0.0)
                              Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Text(
                                  '(No usage detected)',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            Text(
                              '₹${estimatedDailyCost.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(color: Colors.greenAccent),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _showPayWithQrDialog(estimatedDailyCost),
                            icon: const Icon(Icons.qr_code_scanner),
                            label: const Text('Pay Bill with UPI'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  'Electricity Rate (per unit): ₹${_electricityRate.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: _electricityRate.clamp(5.0, 15.0),
                  min: 5.0,
                  max: 15.0,
                  divisions: 10,
                  label: '₹${_electricityRate.toStringAsFixed(2)}',
                  onChanged: (value) {
                    if (mounted) {
                      setState(() {
                        _electricityRate = value;
                      });
                    }
                  },
                  onChangeEnd: (value) {
                    _saveElectricityRate(value);
                  },
                  activeColor: Theme.of(context).primaryColor,
                  inactiveColor: Colors.grey[700],
                ),
                const SizedBox(height: 30),
                Text(
                  'Power Consumption Trends (Last 24 Hours - Simulated)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 15),
                Container(
                  height: 250,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Center(child: Text("Chart Placeholder")),
                ),
                const SizedBox(height: 30),
                Text(
                  'Individual Smart Plug Consumption:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                if (smartPlugs.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'No Smart Plugs added to monitor energy.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Colors.white54),
                      ),
                    ),
                  ),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: smartPlugs.length,
                  itemBuilder: (context, index) {
                    final plugData =
                    smartPlugs[index].data() as Map<String, dynamic>;
                    final String name = plugData['name'] ?? 'Smart Plug';
                    final double consumption =
                        (plugData['powerConsumption'] as num?)?.toDouble() ??
                            0.0;
                    return Card(
                      color: Theme.of(context).canvasColor,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(name,
                                style: Theme.of(context).textTheme.bodyLarge),
                            Text('${consumption.toStringAsFixed(2)} W',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(color: Colors.orangeAccent)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
