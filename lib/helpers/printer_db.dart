import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Printer_db {


    static Future<Database> _db() async {
    final path = join(await getDatabasesPath(), 'printer_settings.db');
        final db = await openDatabase(
        path,
        version: 1,
      );
            await db.execute('''
              CREATE TABLE IF NOT EXISTS printer (
                id INTEGER PRIMARY KEY,
                printer_name TEXT,
                printer_address TEXT
              )
            ''');
          return db;
    }



  static Future<Map<String, dynamic>?> getPrinter() async {
    final db = await _db();
    final data = await db.query('printer');
    if (data.isNotEmpty) {
      return data.first;
    }
    return null;
  }


static Future<Map<String, dynamic>?>  savePrinter(String name, String address) async {
   final db = await _db();

  // Check if any printer settings exist
  final existing = await db.query('printer');

  if (existing.isEmpty) {
    // Insert new
    await db.insert(
      'printer',
      {
        'printer_name': name,
        'printer_address': address,
      },
    );
  } else {
    // Update existing (assuming only 1 row)
    await db.update(
      'printer',
      {
        'printer_name': name,
        'printer_address': address,
      },
    );
  }

  return {'message': 'success'};
}





}
