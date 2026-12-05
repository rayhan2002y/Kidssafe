import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ParentMonitorApp());
}

class ParentMonitorApp extends StatelessWidget {
  const ParentMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KidsSafe Parent',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const ParentHomeScreen(),
    );
  }
}

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final DatabaseReference _deviceRef =
      FirebaseDatabase.instance.ref('devices/child_01');

  Map<dynamic, dynamic> _permissions = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _listenToDeviceState();
  }

  void _listenToDeviceState() {
    _deviceRef.onValue.listen((event) {
      final data = event.snapshot.value as Map?;
      if (data != null) {
        setState(() {
          _permissions = data['permissions'] ?? {};
          _isLoading = false;
        });
      }
    });
  }

  Future<void> _requestPermission(String permissionType) async {
    await _deviceRef.update({'request_permission': permissionType});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Requested $permissionType access from child.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("KidsSafe Parent Dashboard")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Child Device Status",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildPermissionTile(
                            "Camera Permission", _permissions['camera']),
                        _buildPermissionTile(
                            "Location Permission", _permissions['location']),
                        _buildPermissionTile("Microphone Permission",
                            _permissions['microphone']),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildPermissionTile(String title, dynamic isGranted) {
    bool granted = isGranted == true;
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        trailing: Icon(
          granted ? Icons.check_circle : Icons.error,
          color: granted ? Colors.green : Colors.red,
        ),
        subtitle: Text(granted ? "Granted" : "Missing / Denied"),
        onTap: () {
          String permKey = "";
          if (title.contains("Camera")) permKey = "camera";
          if (title.contains("Location")) permKey = "location";
          if (title.contains("Microphone")) permKey = "microphone";
          if (permKey.isNotEmpty) _requestPermission(permKey);
        },
      ),
    );
  }
}
