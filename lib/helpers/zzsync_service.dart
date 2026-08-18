import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sqflite/sqflite.dart';
import '../db/database_helper.dart';


class SyncService {
  static Future<void> syncAll() async {
    final db = await DatabaseHelper.instance.database;

    // Sync each table in order (customers before orders, etc.)
    await _syncTable(db, 'customers', 'https://yourserver.com/api/customers/sync');
    await _syncTable(db, 'users', 'https://yourserver.com/api/orders/sync');
  }

  static Future<void> _syncTable(Database db, String table, String url) async {
    final unsynced = await db.query(
      table,
      where: 'is_synced = ?',
      whereArgs: [0],
    );

    if (unsynced.isEmpty) return;

    final response = await http.post(
      Uri.parse(url),
      body: jsonEncode(unsynced),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      for (var row in unsynced) {
        await db.update(
          table,
          {'is_synced': 1},
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }
    }
  }
}
