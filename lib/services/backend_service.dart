import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ============================================================================
/// LEGACY HTTP + FIRESTORE HELPERS (optional / legacy)
/// ============================================================================

Future<void> sendDeviceStatusToPi(String deviceId, String status) async {
  // Legacy helper – not used by the new SmartHomeBackend.
  final url = Uri.parse('http://your-pi-ip-address/update-device');
  final body = json.encode({'id': deviceId, 'status': status});

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: body,
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to send status to Raspberry Pi');
  }
}

Future<void> updateDeviceStatus(String deviceId, String status) async {
  await FirebaseFirestore.instance
      .collection('devices')
      .doc(deviceId)
      .update({'status': status});
}

/// ============================================================================
/// HTTP BACKEND FOR LIVE CONTROL & SENSOR DATA (PI <-> APP)
///   - Talks to your smarthome_pi.py Flask server
///   - Per-room AUTO / ON / OFF
///   - Kitchen GAS automation
///   - Polls /status for live updates
///
/// IMPORTANT: For "any Wi-Fi", _piBaseUrl must be a PUBLIC URL
/// (ngrok / DDNS / public IP with port forward), not a local 192.168.x.x IP.
/// ============================================================================

// EXAMPLE:
// const String _piBaseUrl = 'https://your-ngrok-or-ddns-url'; // NO trailing slash
const String _piBaseUrl = 'http://192.168.128.138:5000';


// TODO: change this to your public/tunnel URL to work from any Wi-Fi.

/// Light modes used by the Pi logic
enum LightMode {
  auto,   // sensor controlled
  manual, // app controlled (on/off)
}

class LightState {
  LightMode mode;
  bool value; // true = ON, false = OFF

  LightState({
    required this.mode,
    required this.value,
  });

  Map<String, dynamic> toJson() {
    return {
      'mode': mode == LightMode.auto ? 'auto' : 'manual',
      'value': value,
    };
  }
}

class PirState {
  bool living;
  bool kitchen;
  bool bedroom;
  bool bathroom;

  PirState({
    this.living = false,
    this.kitchen = false,
    this.bedroom = false,
    this.bathroom = false,
  });
}

class GasState {
  bool auto;   // GAS automation enabled (from /mode/gas)
  bool leak;   // gas alert active
  bool buzzer; // buzzer state

  GasState({
    this.auto = false,
    this.leak = false,
    this.buzzer = false,
  });
}

///
/// SmartHomeBackend (HTTP version):
/// - Polls Flask Pi at /status
/// - Sends control commands to Pi:
///     - POST /light/<room>
///     - POST /mode/pir/<room>
///     - POST /mode/gas
/// - Exposed via Provider to your widgets
///
class SmartHomeBackend extends ChangeNotifier {
  bool _isConnected = false;
  bool get isConnected => _isConnected;

  // App-side states, mirrored from Pi
  Map<String, LightState> lights = {
    'living': LightState(mode: LightMode.manual, value: false),
    'kitchen': LightState(mode: LightMode.manual, value: false),
    'bedroom': LightState(mode: LightMode.manual, value: false),
    'bathroom': LightState(mode: LightMode.manual, value: false),
  };

  PirState pirState = PirState();
  GasState gasState = GasState();

  // Gas alert stream (for snackbars/dialogs)
  final StreamController<String> _gasAlertController =
  StreamController<String>.broadcast();
  Stream<String> get gasAlertStream => _gasAlertController.stream;

  Timer? _pollTimer;
  bool _lastGasAlert = false;

  SmartHomeBackend() {
    // do nothing here – call connect() from main
  }

  /// Call this once (e.g., in main.dart in a Provider) to start polling Pi.
  Future<void> connect() async {
    // Start polling loop if not started
    _pollTimer ??=
        Timer.periodic(const Duration(milliseconds: 900), (_) => _pollPiStatus());
    // Do an immediate first poll
    await _pollPiStatus();
  }

  Future<void> _pollPiStatus() async {
    try {
      final uri = Uri.parse('$_piBaseUrl/status');
      final res = await http.get(uri).timeout(const Duration(seconds: 2));

      if (res.statusCode != 200) {
        _setDisconnected();
        return;
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;

      // Expected from smarthome_pi.py:
      // {
      //   "pir_auto": { "living": bool, "kitchen": bool, "bedroom": bool, "bathroom": bool },
      //   "gas_auto": bool,
      //   "led_state": { "living": bool, "kitchen": bool, "bedroom": bool, "bathroom": bool },
      //   "gas_alert": bool
      // }

      final pirAuto = (data['pir_auto'] as Map?)?.cast<String, dynamic>() ?? {};
      final ledStates = (data['led_state'] as Map?)?.cast<String, dynamic>() ?? {};
      final bool gasAuto = data['gas_auto'] == true;
      final bool gasAlert = data['gas_alert'] == true;

      // Update lights: if pir_auto is true => auto, else manual
      for (final room in ['living', 'kitchen', 'bedroom', 'bathroom']) {
        final bool isAuto = pirAuto[room] == true;
        final bool ledOn = ledStates[room] == true;

        lights[room] = LightState(
          mode: isAuto ? LightMode.auto : LightMode.manual,
          value: ledOn,
        );
      }

      // PIR state: approximate "motion" as "auto + light ON"
      pirState = PirState(
        living: pirAuto['living'] == true && ledStates['living'] == true,
        kitchen: pirAuto['kitchen'] == true && ledStates['kitchen'] == true,
        bedroom: pirAuto['bedroom'] == true && ledStates['bedroom'] == true,
        bathroom: pirAuto['bathroom'] == true && ledStates['bathroom'] == true,
      );

      // Gas state:
      gasState = GasState(
        auto: gasAuto,
        leak: gasAlert,
        buzzer: gasAlert, // In your Pi script, buzzer is ON when gas alert active
      );

      // Emit a stream event when gas alert newly becomes active
      if (gasAlert && !_lastGasAlert) {
        _gasAlertController.add('GAS LEAK DETECTED');
      }
      _lastGasAlert = gasAlert;

      _isConnected = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error polling Pi: $e');
      }
      _setDisconnected();
    }
  }

  void _setDisconnected() {
    if (_isConnected) {
      _isConnected = false;
      notifyListeners();
    }
  }

  // Helper to POST JSON to Pi
  Future<void> _postJson(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_piBaseUrl$path');
    try {
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      if (kDebugMode) {
        print('POST $path -> ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error POST $path: $e');
      }
      _setDisconnected();
    }
  }

  // ----------------------------------------------------------------------------
  // LOGGING: write automation events into Firestore "device_events"
  // ----------------------------------------------------------------------------

  Future<void> _logAutomationEvent({
    required String message,
    required String eventType,
    required String roomKey,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final roomName = _roomDisplayName(roomKey);

      await FirebaseFirestore.instance.collection('device_events').add({
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'deviceId': 'automation_$roomKey',
        'deviceName': roomName,
        'eventType': eventType, // e.g. pir_mode_changed / gas_auto_changed
        'userId': user?.uid,
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error logging automation event: $e');
      }
    }
  }

  String _roomDisplayName(String roomKey) {
    switch (roomKey) {
      case 'living':
        return 'Living Room';
      case 'kitchen':
        return 'Kitchen';
      case 'bedroom':
        return 'Bedroom';
      case 'bathroom':
        return 'Bathroom';
      default:
        return roomKey;
    }
  }

  // ----------------------------------------------------------------------------
  // PUBLIC CONTROL METHODS (used by RoomAutomationCard & device cards)
  // mode: 'auto', 'on', 'off'
  // ----------------------------------------------------------------------------

  Future<void> setLivingMode(String modeString) async {
    await _setRoomMode('living', modeString);
  }

  Future<void> setKitchenMode(String modeString) async {
    await _setRoomMode('kitchen', modeString);
  }

  Future<void> setBedroomMode(String modeString) async {
    await _setRoomMode('bedroom', modeString);
  }

  Future<void> setBathroomMode(String modeString) async {
    await _setRoomMode('bathroom', modeString);
  }

  /// Convenience: used by RoomAutomationCard for bathroom ON/OFF.
  Future<void> setBathroomOnOff(bool isOn) async {
    await _setRoomMode('bathroom', isOn ? 'on' : 'off');
  }

  /// 🔥 Master control from "All" tab (if you ever use it in UI)
  /// - 'auto' => all rooms go to AUTO (PIR controls all)
  /// - 'on'   => all rooms manual ON
  /// - 'off'  => all rooms manual OFF
  Future<void> setAllMode(String modeString) async {
    modeString = modeString.toLowerCase().trim();
    if (!['auto', 'on', 'off'].contains(modeString)) return;

    await Future.wait([
      setLivingMode(modeString),
      setKitchenMode(modeString),
      setBedroomMode(modeString),
      setBathroomMode(modeString),
    ]);
  }

  /// Core logic:
  /// - 'auto' => enable PIR for that room, PIR directly controls LED
  /// - 'on'   => disable PIR for that room, force LED ON
  /// - 'off'  => disable PIR for that room, force LED OFF
  Future<void> _setRoomMode(String roomKey, String modeString) async {
    modeString = modeString.toLowerCase().trim();
    if (!['auto', 'on', 'off'].contains(modeString)) return;

    if (modeString == 'auto') {
      // enable PIR for this room
      await _postJson('/mode/pir/$roomKey', {'auto': true});
      await _logAutomationEvent(
        message: '${_roomDisplayName(roomKey)} Automation set to AUTO',
        eventType: 'pir_mode_changed',
        roomKey: roomKey,
      );
    } else {
      // manual: sensors off for this room
      await _postJson('/mode/pir/$roomKey', {'auto': false});
      final bool turnOn = (modeString == 'on');
      await _postJson('/light/$roomKey', {'on': turnOn});
      await _logAutomationEvent(
        message:
        '${_roomDisplayName(roomKey)} manually turned ${turnOn ? 'ON' : 'OFF'}',
        eventType: 'pir_mode_changed',
        roomKey: roomKey,
      );
    }

    // After set, refresh local state
    await _pollPiStatus();
  }

  // ----------------------------------------------------------------------------
  // GAS AUTOMATION (Kitchen)
  // ----------------------------------------------------------------------------

  Future<void> setGasAuto(bool autoOn) async {
    await _postJson('/mode/gas', {'auto': autoOn});
    await _logAutomationEvent(
      message: 'Kitchen GAS Automation turned ${autoOn ? 'ON' : 'OFF'}',
      eventType: 'gas_auto_changed',
      roomKey: 'kitchen',
    );
    await _pollPiStatus();
  }

  @override
  void dispose() {
    _gasAlertController.close();
    _pollTimer?.cancel();
    super.dispose();
  }
}
