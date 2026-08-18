import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart'; // for data
import 'package:my_app/constants.dart';




class System_settings {
  static Future<Map<String, dynamic>> get_settings() async {
    final db = await AndroidDatabase.getDatabase();
    final result = await db.query('settings');
    return result.firstOrNull ?? {}; 
  }
}


Future<void> loadServerUrl() async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.query('settings');
  if (result.isNotEmpty) {
    serverUrl = result.first['apilik'] as String?;
    print('server: $serverUrl');
  }
}






