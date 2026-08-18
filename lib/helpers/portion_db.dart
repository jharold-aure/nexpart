import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';  // for date
import 'dart:convert';



class PortionDB {



    static Future<Map<String, dynamic>> data(int page, {int limit = 20}) async {
      final db = await AndroidDatabase.getDatabase();
      // final data = await db.query('portions');

      final data = await db.rawQuery(''' 
      SELECT portions.*, menus.name as menu_name, raw_materials.name as raw_name, raw_materials.unit as raw_unit, users.name as user_name
      FROM portions
      LEFT JOIN menus
            ON portions.menu_id = menus.id
      LEFT JOIN raw_materials
            ON portions.raw_id = raw_materials.id
      LEFT JOIN users
            ON portions.user_id = users.id
      ORDER BY created_at DESC
      ''');


        final countResult = await db.rawQuery('''
          SELECT COUNT(*) as total
          FROM menus
          WHERE is_deleted != 1 AND is_combo != 1
        ''');

        final total = Sqflite.firstIntValue(countResult) ?? 0;
        final settings = (await db.query('settings')).first;
          return {'data': data,
                  'total': total,
                  'settings': settings,};
        }




static Future<Map<String, dynamic>> getMenusSearch(String? query) async {
  final db = await AndroidDatabase.getDatabase();

  final getmenus = await db.query(
    'menus',
    where: 'is_deleted = 0 AND is_combo = 0 AND name LIKE ?',
    whereArgs: ['%$query%'],
    orderBy: 'name ASC',
  );

  final menus = getmenus.isNotEmpty ? getmenus : [];

  final totalCount = Sqflite.firstIntValue(await db.rawQuery(
  'SELECT COUNT(*) FROM menus WHERE is_deleted != 1 AND is_combo = 0 AND name LIKE ?',
  ['%$query%'], 
  )) ?? 0;

return {'menus': menus,
  'total': totalCount,};
}


}








