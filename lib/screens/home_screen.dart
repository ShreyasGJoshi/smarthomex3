import 'dart:async';
import 'dart:ui'; // Import for ImageFilter
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:smarthomex3/screens/activity_log_screen.dart';
import 'package:smarthomex3/screens/device_control/ac_control_screen.dart';
import 'package:smarthomex3/screens/device_control/camera_control_screen.dart';
import 'package:smarthomex3/screens/device_control/door_lock_control_screen.dart';
import 'package:smarthomex3/screens/device_control/fan_control_screen.dart';
import 'package:smarthomex3/screens/device_control/gas_flame_control_screen.dart';
import 'package:smarthomex3/screens/device_control/generic_device_control_screen.dart';
import 'package:smarthomex3/screens/device_control/light_control_screen.dart';
import 'package:smarthomex3/screens/device_control/smart_plug_control_screen.dart';
import 'package:smarthomex3/screens/device_control/speaker_control_screen.dart';
import 'package:smarthomex3/screens/device_control/temperature_sensor_control_screen.dart';
import 'package:smarthomex3/screens/device_control/tv_control_screen.dart';
import 'package:smarthomex3/screens/energy_monitoring_screen.dart';
import 'package:smarthomex3/screens/login_screen.dart';
import 'package:smarthomex3/screens/profile_screen.dart';
import 'package:smarthomex3/screens/scene_management_screen.dart';
import 'package:smarthomex3/screens/settings_screen.dart';
import 'package:smarthomex3/services/auth_service.dart';
import 'package:smarthomex3/services/firebase_services.dart';
import 'package:smarthomex3/utils/app_helpers.dart';
import 'package:smarthomex3/widgets/device_card.dart';

// This list defines all the types of devices a user can add.
final List<Map<String, dynamic>> availableDeviceTypes = [
  {'type': 'Light', 'icon': Icons.lightbulb_outline, 'color': Colors.amber},
  {'type': 'Fan', 'icon': Icons.air, 'color': Colors.lightBlueAccent},
  {'type': 'TV', 'icon': Icons.tv, 'color': Colors.indigo},
  {'type': 'AC', 'icon': Icons.ac_unit, 'color': Colors.cyan},
  {'type': 'Speaker', 'icon': Icons.speaker_group, 'color': Colors.purple},
  {'type': 'Gas Flame', 'icon': Icons.fireplace, 'color': Colors.orange},
  {'type': 'Door Lock', 'icon': Icons.lock, 'color': Colors.brown},
  {'type': 'Temperature Sensor', 'icon': Icons.thermostat, 'color': Colors.redAccent},
  {'type': 'Camera', 'icon': Icons.videocam, 'color': Colors.green},
  {'type': 'Smart Plug', 'icon': Icons.power, 'color': Colors.grey},
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String _greeting = '';
  // -- REMOVED CLOCK STATE FROM HERE TO PREVENT REBUILDS --
  // String _currentTime = '';
  // Timer? _timer;
  String _selectedRoomFilter = 'Living Room';

  // State variables for the transition effect
  double _imageScale = 1.0;
  double _imageOpacity = 1.0;
  double _imageBlur = 0.0;
  double _sheetOpacity = 1.0;

  // Controller for the room slider PageView
  late PageController _pageController;
  int _currentPage = 1;

  // Controller to programmatically control the DraggableScrollableSheet
  late DraggableScrollableController _draggableController;

  final List<String> _roomFilters = [
    'All',
    'Living Room',
    'Kitchen',
    'Bedroom',
    'Bathroom',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentPage, viewportFraction: 0.35);
    _draggableController = DraggableScrollableController();
    _updateGreeting();
    // -- REMOVED CLOCK START FROM HERE --
    // _startClock();
  }

  @override
  void dispose() {
    // -- REMOVED TIMER DISPOSE FROM HERE --
    // _timer?.cancel();
    _pageController.dispose();
    _draggableController.dispose();
    super.dispose();
  }

  void _updateGreeting() {
    final hour = DateTime.now().hour;
    if (mounted) {
      setState(() {
        if (hour < 12) {
          _greeting = 'Good Morning';
        } else if (hour < 17) {
          _greeting = 'Good Afternoon';
        } else {
          _greeting = 'Good Evening';
        }
      });
    }
  }

  // -- REMOVED ENTIRE _startClock() METHOD FROM HERE --

  void _onItemTapped(int index) {
    if (mounted) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  String _getRoomImage(String room) {
    switch (room.toLowerCase()) {
      case 'all':
        return 'assets/images/AllHome.jpg';
      case 'living room':
        return 'assets/images/LivingRoom.jpg';
      case 'kitchen':
        return 'assets/images/Kitchen.jpg';
      case 'bedroom':
        return 'assets/images/BedRoom.jpg';
      case 'bathroom':
        return 'assets/images/BathRoom.jpg';
      default:
        return 'assets/images/AllHome.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardTab(),
          const SceneManagementScreen(),
          const ActivityLogScreen(),
          const EnergyMonitoringScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            activeIcon: Icon(Icons.lightbulb),
            label: 'Scenes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Activity',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.power_outlined),
            activeIcon: Icon(Icons.power),
            label: 'Energy',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.white70,
        type: BottomNavigationBarType.fixed,
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
        onPressed: () => _showAddDeviceSheet(context),
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      )
          : null,
    );
  }

  Widget _buildTopOverlay() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _greeting,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      const Shadow(blurRadius: 8, color: Colors.black54)
                    ],
                  ),
                ),
                // -- REPLACED TEXT WIDGET WITH OUR NEW CLOCK WIDGET --
                const ClockWidget(),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.settings, color: Colors.white),
                  onPressed: () {
                    Navigator.push(context, createRoute(const SettingsScreen()));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () async {
                    await signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        createRoute(const LoginScreen()),
                            (Route<dynamic> route) => false,
                      );
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTab() {
    const minSize = 0.25;
    const maxSize = 0.9;

    return NotificationListener<DraggableScrollableNotification>(
      onNotification: (notification) {
        final progress = ((notification.extent - minSize) / (maxSize - minSize)).clamp(0.0, 1.0);
        setState(() {
          _imageScale = 1.0 - (progress * 0.1);
          _imageOpacity = 1.0 - (progress * 0.5);
          _imageBlur = progress * 5.0;
          _sheetOpacity = 0.8 + (progress * 0.2); // Starts more transparent
        });
        return true;
      },
      child: NotificationListener<ScrollEndNotification>(
        onNotification: (notification) {
          Future.delayed(const Duration(milliseconds: 10), () {
            if (!_draggableController.isAttached) return;
            final currentSize = _draggableController.size;
            final threshold = 0.5;
            if (currentSize > threshold) {
              _draggableController.animateTo(maxSize, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
            } else {
              _draggableController.animateTo(minSize, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
            }
          });
          return true;
        },
        child: Stack(
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: _imageBlur, sigmaY: _imageBlur),
              child: Transform.scale(
                scale: _imageScale,
                child: Opacity(
                  opacity: _imageOpacity,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 500),
                    child: SizedBox.expand(
                      key: ValueKey<String>(_selectedRoomFilter),
                      child: Image.asset(
                        _getRoomImage(_selectedRoomFilter),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/images/AllHome.jpg',
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: const Alignment(0.0, 0.3),
                ),
              ),
            ),
            _buildTopOverlay(),
            DraggableScrollableSheet(
              controller: _draggableController,
              initialChildSize: minSize,
              minChildSize: minSize,
              maxChildSize: maxSize,
              builder: (BuildContext context, ScrollController scrollController) {
                return Opacity(
                  opacity: _sheetOpacity,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.9), // Glassy effect
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ],
                    ),
                    child: CustomScrollView(
                      controller: scrollController,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Center(
                                  child: Container(
                                    width: 40,
                                    height: 5,
                                    margin: const EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[700],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 40,
                                  child: PageView.builder(
                                    controller: _pageController,
                                    itemCount: _roomFilters.length,
                                    onPageChanged: (int page) {
                                      setState(() {
                                        _currentPage = page;
                                        _selectedRoomFilter = _roomFilters[page];
                                      });
                                    },
                                    itemBuilder: (context, index) {
                                      final isSelected = _currentPage == index;
                                      return GestureDetector(
                                        onTap: () {
                                          _pageController.animateToPage(
                                            index,
                                            duration: const Duration(milliseconds: 400),
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                          alignment: Alignment.center,
                                          child: Text(
                                            _roomFilters[index],
                                            style: isSelected
                                                ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
                                                : Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white54),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(_roomFilters.length, (index) {
                                    return GestureDetector(
                                      onTap: () {
                                        _pageController.animateToPage(
                                          index,
                                          duration: const Duration(milliseconds: 400),
                                          curve: Curves.easeInOut,
                                        );
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                                        height: 8,
                                        width: _currentPage == index ? 24 : 8,
                                        decoration: BoxDecoration(
                                          color: _currentPage == index
                                              ? Theme.of(context).primaryColor
                                              : Colors.grey[700],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 16.0, top: 20.0),
                                  child: Text(
                                    'Your Devices',
                                    style: Theme.of(context).textTheme.headlineSmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        _buildDeviceGrid(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceGrid() {
    bool hasLoadedOnce = false;

    return StreamBuilder<QuerySnapshot>(
      stream: _selectedRoomFilter == 'All'
          ? firestore.collection('devices').where('userId', isEqualTo: auth.currentUser?.uid).snapshots()
          : firestore
          .collection('devices')
          .where('location', isEqualTo: _selectedRoomFilter)
          .where('userId', isEqualTo: auth.currentUser?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
              child: Center(child: Text('Error: ${snapshot.error}')));
        }

        final devices = snapshot.data?.docs.toList() ?? [];

        if (snapshot.connectionState == ConnectionState.waiting && !hasLoadedOnce) {
          return const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()));
        }

        hasLoadedOnce = true;

        if (devices.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  'No devices found in $_selectedRoomFilter. Tap + to add one!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: Colors.white54),
                ),
              ),
            ),
          );
        }
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 10.0),
          sliver: SliverGrid(
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15.0,
              mainAxisSpacing: 15.0,
              childAspectRatio: 0.9,
            ),
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final deviceData =
                devices[index].data() as Map<String, dynamic>;
                final deviceId = devices[index].id;
                final deviceName = deviceData['name'] ?? 'Device';

                return DeviceCard(
                  name: deviceName,
                  type: deviceData['type'] ?? 'Unknown',
                  isSwitchedOn: deviceData['isSwitchedOn'] ?? false,
                  icon: getIconData(deviceData),
                  color: getColor(deviceData),
                  onToggle: (value) async {
                    try {
                      await firestore
                          .collection('devices')
                          .doc(deviceId)
                          .update({'isSwitchedOn': value});

                      _logDeviceEvent(
                          '$deviceName turned ${value ? 'ON' : 'OFF'}',
                          deviceId,
                          deviceName,
                          'toggle');
                    } catch (e) {
                      print('Error toggling device: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Error: Could not control device.')),
                      );
                    }
                  },
                  onDelete: () => _showDeleteConfirmation(
                      context, deviceId, deviceName),
                  onTap: () {
                    Navigator.push(
                        context,
                        createRoute(_getControlScreen(
                            deviceData, deviceId)));
                  },
                );
              },
              childCount: devices.length,
            ),
          ),
        );
      },
    );
  }

  void _showAddDeviceSheet(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    String? selectedType;
    String? selectedLocation;
    IconData? selectedIcon;
    Color? selectedColor;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add New Device',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Device Name (e.g., Living Room Light)',
                        prefixIcon: Icon(Icons.devices_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Device Type',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: availableDeviceTypes.map<DropdownMenuItem<String>>((typeData) {
                        return DropdownMenuItem<String>(
                          value: typeData['type'] as String,
                          child: Row(
                            children: [
                              Icon(typeData['icon'], color: typeData['color']),
                              const SizedBox(width: 10),
                              Text(typeData['type']),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setModalState(() {
                          selectedType = value;
                          final typeData = availableDeviceTypes.firstWhere(
                                  (element) => element['type'] == selectedType);
                          selectedIcon = typeData['icon'];
                          selectedColor = typeData['color'];
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: selectedLocation,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      items: _roomFilters
                          .where((loc) => loc != 'All')
                          .map((location) {
                        return DropdownMenuItem<String>(
                          value: location,
                          child: Text(location),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setModalState(() {
                          selectedLocation = value;
                        });
                      },
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (nameController.text.isNotEmpty &&
                              selectedType != null &&
                              selectedLocation != null &&
                              selectedIcon != null &&
                              selectedColor != null) {
                            _addNewDevice(
                              nameController.text.trim(),
                              selectedType!,
                              selectedLocation!,
                              selectedIcon!,
                              selectedColor!,
                            );
                            Navigator.pop(context);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please fill all fields to add a device.'),
                              ),
                            );
                          }
                        },
                        child: const Text('Add Device'),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _addNewDevice(
      String name, String type, String location, IconData icon, Color color) async {
    try {
      final user = auth.currentUser;
      if (user == null) return;

      await firestore.collection('devices').add({
        'userId': user.uid,
        'name': name,
        'type': type,
        'location': location,
        'isSwitchedOn': false,
        'iconCodePoint': icon.codePoint,
        'iconFontFamily': icon.fontFamily,
        'iconColorValue': color.value,
        if (type == 'Light') 'brightness': 50.0,
        if (type == 'Light') 'colorHex': 'FFFFFF',
        if (type == 'Fan') 'speed': 0,
        if (type == 'AC') 'temperature': 24.0,
        if (type == 'AC') 'mode': 'Cool',
        if (type == 'TV') 'volume': 20.0,
        if (type == 'TV') 'channel': 1,
        if (type == 'Speaker') 'volume': 50.0,
        if (type == 'Speaker') 'isMuted': false,
        if (type == 'Gas Flame') 'intensity': 0.5,
        if (type == 'Door Lock') 'isLocked': true,
        if (type == 'Temperature Sensor') 'temperature': 25.0,
        if (type == 'Temperature Sensor') 'humidity': 60.0,
        if (type == 'Camera') 'isRecording': false,
        if (type == 'Camera') 'motionDetected': false,
        if (type == 'Smart Plug') 'powerConsumption': 0.0,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Device added successfully!')),
        );
        _logDeviceEvent('"$name" added to $location', 'N/A', name, 'device_added');
      }
    } catch (e) {
      print('Error adding device: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add device: $e')),
        );
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, String deviceId, String deviceName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Device', style: Theme.of(context).textTheme.titleLarge),
          content: Text('Are you sure you want to delete "$deviceName"? This action cannot be undone.',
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
                  await firestore.collection('devices').doc(deviceId).delete();
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('"$deviceName" deleted successfully.')),
                    );
                    _logDeviceEvent('"$deviceName" deleted', deviceId, deviceName, 'device_deleted');
                  }
                } catch (e) {
                  print('Error deleting device: $e');
                  if (mounted) {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to delete device: $e')),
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

  Widget _getControlScreen(Map<String, dynamic> deviceData, String deviceId) {
    final String type = deviceData['type'] ?? 'Unknown';
    switch (type) {
      case 'Light':
        return LightControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Fan':
        return FanControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'TV':
        return TVControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'AC':
        return ACControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Speaker':
        return SpeakerControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Gas Flame':
        return GasFlameControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Door Lock':
        return DoorLockControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Temperature Sensor':
        return TemperatureSensorControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Camera':
        return CameraControlScreen(deviceData: deviceData, deviceId: deviceId);
      case 'Smart Plug':
        return SmartPlugControlScreen(deviceData: deviceData, deviceId: deviceId);
      default:
        return GenericDeviceControlScreen(deviceData: deviceData, deviceId: deviceId);
    }
  }

  IconData getIconData(Map<String, dynamic> data) {
    int codePoint = data['iconCodePoint'] ?? Icons.device_unknown.codePoint;
    String? fontFamily = data['iconFontFamily'] ?? 'MaterialIcons';
    return IconData(codePoint, fontFamily: fontFamily);
  }

  Color getColor(Map<String, dynamic> data) {
    int colorValue = data['iconColorValue'] ?? Colors.grey.value;
    return Color(colorValue);
  }

  Future<void> _logDeviceEvent(
      String message, String deviceId, String deviceName, String eventType) async {
    try {
      final user = auth.currentUser;
      if (user == null) return;

      await firestore.collection('device_events').add({
        'message': message,
        'timestamp': FieldValue.serverTimestamp(),
        'deviceId': deviceId,
        'deviceName': deviceName,
        'eventType': eventType,
        'userId': user.uid,
      });
    } catch (e) {
      print('Error logging device event: $e');
    }
  }
}


// +++ NEW WIDGET TO FIX FLICKERING +++
// This widget manages its own state for the clock, so only the text rebuilds.
class ClockWidget extends StatefulWidget {
  const ClockWidget({super.key});

  @override
  State<ClockWidget> createState() => _ClockWidgetState();
}

class _ClockWidgetState extends State<ClockWidget> {
  String _currentTime = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Set the initial time immediately
    _currentTime = DateFormat('hh:mm a').format(DateTime.now());
    // Start the timer to update it every second
    _startClock();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startClock() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateFormat('hh:mm a').format(DateTime.now());
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _currentTime,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Colors.white70,
        shadows: [
          const Shadow(blurRadius: 8, color: Colors.black54)
        ],
      ),
    );
  }
}