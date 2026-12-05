import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:permission_handler/permission_handler.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ChildMonitorApp());
}

class ChildMonitorApp extends StatelessWidget {
  const ChildMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KidsSafe Child',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ChildHomeScreen(),
    );
  }
}

class ChildHomeScreen extends StatefulWidget {
  const ChildHomeScreen({super.key});

  @override
  State<ChildHomeScreen> createState() => _ChildHomeScreenState();
}

class _ChildHomeScreenState extends State<ChildHomeScreen> {
  final DatabaseReference _deviceRef =
      FirebaseDatabase.instance.ref('devices/child_01');
  String _status = "Listening for parent commands...";

  @override
  void initState() {
    super.initState();
    _listenToParentCommands();
    _updatePermissionStatus();
  }

  Future<void> _updatePermissionStatus() async {
    Map<String, bool> statusMap = {
      'camera': await Permission.camera.isGranted,
      'location': await Permission.location.isGranted,
      'microphone': await Permission.microphone.isGranted,
    };
    await _deviceRef.update({'permissions': statusMap});
  }

  void _listenToParentCommands() {
    _deviceRef.child('request_permission').onValue.listen((event) async {
      final requestedPermission = event.snapshot.value as String?;
      if (requestedPermission != null && requestedPermission.isNotEmpty) {
        setState(() {
          _status = "Parent requested: $requestedPermission";
        });
        await _handlePermissionRequest(requestedPermission);
      }
    });
  }

  Future<void> _handlePermissionRequest(String permType) async {
    Permission permission;
    if (permType == 'camera') {
      permission = Permission.camera;
    } else if (permType == 'location') {
      permission = Permission.location;
    } else if (permType == 'microphone') {
      permission = Permission.microphone;
    } else {
      return;
    }

    PermissionStatus status = await permission.request();
    if (status.isGranted) {
      setState(() => _status = "$permType access granted.");
    } else {
      setState(() => _status = "$permType access denied.");
    }

    await _updatePermissionStatus();
    await _deviceRef.update({'request_permission': ''});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("KidsSafe Child Service")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.security, size: 80, color: Colors.blue),
              const SizedBox(height: 24),
              const Text(
                "Protection Active",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                _status,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
