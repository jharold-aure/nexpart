import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';

import 'package:my_app/helpers/pos_computation_db.dart';


class PosPrnint_Db {
static Future<Map<String, dynamic>?> printbill_pay(String tableIDStr) async {

    try{
      final db = await AndroidDatabase.getDatabase();

      final gtable = await db.query('tables', where: 'id= ?', whereArgs:[tableIDStr]);
      final gat_table =  gtable.isNotEmpty ? gtable.first : {};
      final table_cloud_id = gat_table['cloud_id'];
     
      final transResult = await db.rawQuery('''
      SELECT transactions.*, tables.name AS table_names, users.name AS cashier_name
      FROM transactions
      JOIN tables ON transactions.table_id = tables.cloud_id || ''
      JOIN users ON transactions.cashier || '' = users.cloud_id 
      WHERE transactions.table_id = ? AND transactions.order_status != 'CANCELLED'
      ORDER BY transactions.id DESC
      LIMIT 1
    ''', [table_cloud_id]);

    if (transResult.isEmpty);
    final trans = transResult.first;

    // 2. Get cashier info
    final cashierID = int.tryParse(trans['cashier'].toString()) ?? 0;
    final cashierResult = await db.query('users', where: 'cloud_id = ?', whereArgs: [cashierID]);
    final cashier = cashierResult.isNotEmpty ? cashierResult.first : null;

    // 3. Get orders

    final transID = int.tryParse(trans['id'].toString()) ?? 0;
    final trans_uuid = trans['is_uuid'];
    final orders = await db.rawQuery('''
      SELECT ordered.*, menus.name AS menu_name
      FROM ordered
      JOIN menus ON ordered.cloud_id = menus.cloud_id
      WHERE ordered.tran_uuid = ? AND status != ?
    ''', [trans_uuid, 'CANCELLED']);

    // 4. Get settings
    final settingsResult = await db.query('settings');
    final settings = settingsResult.isNotEmpty ? settingsResult.first : null;

    print('trans: $trans');
    print('cashier: $cashier');
    print('orders count: ${orders.length}');
    print('settings: $settings');


    return {
      'message': 'success',
      'trans': trans,
      'cashier': cashier,
      'orders': orders,
      'settings': settings,
    };

   

      } catch (e){
        print('Error: $e');
        return {'message': 'failed'};
      }

    }



static Future<Map<String, dynamic>?> printbill(String tableIDStr) async {

    try{
      final db = await AndroidDatabase.getDatabase();
     
      final transResult = await db.rawQuery('''
      SELECT transactions.*, tables.name AS table_names, users.name AS cashier_name
      FROM transactions
      JOIN tables ON transactions.table_id = tables.cloud_id || ''
      JOIN users ON transactions.cashier || '' = users.cloud_id 
      WHERE transactions.table_id = ? AND transactions.order_status != 'CANCELLED'
      ORDER BY transactions.id DESC
      LIMIT 1
    ''', [tableIDStr]);

    if (transResult.isEmpty);
    final trans = transResult.first;

    // 2. Get cashier info
    final cashierID = int.tryParse(trans['cashier'].toString()) ?? 0;
    final cashierResult = await db.query('users', where: 'cloud_id = ?', whereArgs: [cashierID]);
    final cashier = cashierResult.isNotEmpty ? cashierResult.first : null;

    // 3. Get orders

    final transID = int.tryParse(trans['id'].toString()) ?? 0;
    final trans_uuid = trans['is_uuid'];
    final orders = await db.rawQuery('''
      SELECT ordered.*, menus.name AS menu_name
      FROM ordered
      JOIN menus ON ordered.cloud_id = menus.cloud_id
      WHERE ordered.tran_uuid = ? AND status != ?
    ''', [trans_uuid, 'CANCELLED']);

    // 4. Get settings
    final settingsResult = await db.query('settings');
    final settings = settingsResult.isNotEmpty ? settingsResult.first : null;

    print('trans: $trans');
    print('cashier: $cashier');
    print('orders count: ${orders.length}');
    print('settings: $settings');


    return {
      'message': 'success',
      'trans': trans,
      'cashier': cashier,
      'orders': orders,
      'settings': settings,
    };

   

      } catch (e){
        print('Error: $e');
        return {'message': 'failed'};
      }

    }





    static Future<Map<String, dynamic>?> printTrans(String tranid) async {

    try{
      final db = await AndroidDatabase.getDatabase();

      int getTrans = int.tryParse(tranid.toString()) ?? 0;
     
      final transResult = await db.rawQuery('''
      SELECT transactions.*, tables.name AS table_names, users.name AS cashier_name
      FROM transactions
      JOIN tables ON transactions.table_id = tables.cloud_id || ''
      JOIN users ON transactions.cashier || '' = users.cloud_id 
      WHERE transactions.id = ? AND transactions.order_status != 'CANCELLED'
      ORDER BY transactions.id DESC
      LIMIT 1
    ''', [getTrans]);

    if (transResult.isEmpty);
    final trans = transResult.first;

    // 2. Get cashier info
    final cashierID = int.tryParse(trans['cashier'].toString()) ?? 0;
    final cashierResult = await db.query('users', where: 'cloud_id = ?', whereArgs: [cashierID]);
    final cashier = cashierResult.isNotEmpty ? cashierResult.first : null;

    // 3. Get orders

    final transID = int.tryParse(trans['id'].toString()) ?? 0;
    final trans_uuid = trans['is_uuid'];
       final orders = await db.rawQuery('''
      SELECT ordered.*, menus.name AS menu_name
      FROM ordered
      JOIN menus ON ordered.cloud_id = menus.cloud_id
      WHERE ordered.tran_uuid = ? AND status != ?
    ''', [trans_uuid, 'CANCELLED']);

    // 4. Get settings
    final settingsResult = await db.query('settings');
    final settings = settingsResult.isNotEmpty ? settingsResult.first : null;

    print('trans: $trans');
    print('cashier: $cashier');
    print('orders count: ${orders.length}');
    print('settings: $settings');


    return {
      'message': 'success',
      'trans': trans,
      'cashier': cashier,
      'orders': orders,
      'settings': settings,
    };

   

      } catch (e){
        print('Error: $e');
        return {'message': 'failed'};
      }

    }


}












