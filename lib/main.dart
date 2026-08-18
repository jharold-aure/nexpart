import 'package:flutter/material.dart';
import 'dart:convert';
import 'login_page.dart';
import 'main_page.dart'; // MainPage widget
import 'orders.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'globals.dart';
import 'package:my_app/helpers/zkey_db.dart';
import 'package:my_app/helpers/system_settings_db.dart';

import 'zsync_manager.dart';
import 'zglobal_sync.dart';

import 'package:my_app/widget/notification_service.dart';

// Load global user data from SharedPreferences
Future<void> loadGlobals() async {
  final prefs = await SharedPreferences.getInstance();
  globalUsername = prefs.getString('globalUsername') ?? '';
  globalToken = prefs.getString('globalToken') ?? '';
  String? userData = prefs.getString('globalUserData');
  if (userData != null) {
    globalUserData = json.decode(userData);
  }
}

// Load key from database and return item value
Future<int> loadKey() async {
  final data = await Zkey_Db.getzkey();
  if (data != null && data['message'] == 'success') return 1;
  return 0;
}

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  final syncManager = SyncManager();
  GlobalSync();
   await NotificationService.init();
  runApp(const MyApp());
 
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Drawer Navigation Demo',
      // Use SplashPage as home to decide first page
      home: const SplashPage(),
      routes: {
        '/orders': (context) => Orders(),
        '/main': (context) => MainPage(),
      },
    );
  }
}

// SplashPage widget to decide first screen after async loading
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _loadAndNavigate();
  }

  void _loadAndNavigate() async {
    // Load globals and key
    await loadGlobals();
    int item = await loadKey();

    // Print once for debugging
    print('globalToken: $globalToken, item: $item');

    // Decide first page
    if (item == 0) {
      Navigator.pushReplacementNamed(context, '/main');
    } 
    
    else if (globalToken.isEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }   
    
    else {
      Navigator.pushReplacementNamed(context, '/orders');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
