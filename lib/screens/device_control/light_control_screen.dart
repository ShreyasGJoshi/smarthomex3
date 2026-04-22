import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';

class LightControlScreen extends StatefulWidget {
  final Map<String, dynamic> deviceData;
  final String deviceId;

  const LightControlScreen({
    super.key,
    required this.deviceData,
    required this.deviceId,
  });

  @override
  State<LightControlScreen> createState() => _LightControlScreenState();
}

class _LightControlScreenState extends State<LightControlScreen> {
  bool isOn = false;
  double brightness = 50.0;

  @override
  void initState() {
    super.initState();
    isOn = widget.deviceData['isSwitchedOn'] ?? false;
    brightness = (widget.deviceData['brightness'] ?? 50).toDouble();
  }

  /// Update ON/OFF in Firestore
  Future<void> _updateLight(bool newState) async {
    await FirebaseFirestore.instance
        .collection('devices')
        .doc(widget.deviceId)
        .update({'isSwitchedOn': newState});
    setState(() => isOn = newState);
  }

  /// Update brightness in Firestore
  Future<void> _updateBrightness(double value) async {
    await FirebaseFirestore.instance
        .collection('devices')
        .doc(widget.deviceId)
        .update({'brightness': value});
    setState(() => brightness = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          widget.deviceData['name'] ?? 'Light',
          style: GoogleFonts.poppins(color: Colors.white),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Light ON/OFF toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Light Status",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    color: Colors.white70,
                  ),
                ),
                Switch(
                  activeColor: Colors.amber,
                  value: isOn,
                  onChanged: (value) => _updateLight(value),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Brightness label
            Text(
              "Brightness",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 10),

            // Brightness slider
            Slider(
              min: 1,
              max: 100,
              value: brightness,
              activeColor: Colors.amber,
              thumbColor: Colors.amber,
              onChanged: (value) => _updateBrightness(value),
            ),

            Center(
              child: Text(
                "${brightness.toInt()}%",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 22,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Big glowing bulb icon
            Expanded(
              child: Center(
                child: Icon(
                  Icons.lightbulb,
                  color: Colors.amber.withOpacity(
                    isOn ? brightness / 100 : 0.2,
                  ),
                  size: 180,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
