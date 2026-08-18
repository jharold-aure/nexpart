import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  
static Future<Database> _db() async {
 final path = join(await getDatabasesPath(), 'printer_settings.db');
    final db = await openDatabase(
    path,
    version: 1,
  );
        await db.execute('''
           CREATE TABLE IF NOT EXISTS settings (
            id INTEGER PRIMARY KEY,
            paperWidth TEXT,
            marginLeft TEXT,
            marginRight TEXT,
            fontSize TEXT,
            isBold INTEGER,
            secondaryfontSize TEXT,
            secondaryisBold INTEGER,
            isPrinterEnabled INTEGER
          )
        ''');

        return db;
 }
    
  
  static Future<Database> getDatabase() async {
    return await _db();
  }
  

  static Future<void> saveSettings(Map<String, dynamic> data) async {
       final db = await _db();
    await db.insert(
      'settings',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<Map<String, dynamic>?> getSettings() async {
     final db = await _db();
    final List<Map<String, dynamic>> maps = await db.query('settings', limit: 1);
    return maps.isNotEmpty ? maps.first : null;
  }
}
