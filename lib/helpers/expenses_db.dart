import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';  // for date
import 'package:my_app/helpers/database.dart';
import 'package:uuid/uuid.dart';
import 'dart:math'; 


class ExpensesDb {

  static Future<List<Map<String, dynamic>>> get_expenses() async {
    final db = await AndroidDatabase.getDatabase();

    final now = DateTime.now();
    final end = DateTime.now().add(Duration(days: 1));
    final startDate = DateFormat('yyyy-MM-dd').format(now);
    final endDate = DateFormat('yyyy-MM-dd').format(end);
      
     return db.query('expenses', where: 'is_deleted = ? AND created_at BETWEEN ? AND ?',whereArgs: [0,startDate, endDate], orderBy: 'created_at DESC');
  }


   static Future<Map<String, dynamic>> save_expenses(
   dynamic userId,
   String get_name,
   String get_qty,
   String get_unitprice,
   String get_date,
   ) async {
  
  try{
    final db = await AndroidDatabase.getDatabase();

    final uuid = Uuid();
    final now = DateTime.now();

    final fullDate = DateTime.parse(get_date); 
    final formattedDateCurrent = DateFormat('yyyy-MM-dd').format(fullDate);

    final timeformat = DateFormat('HH:mm:ss').format(now);

    final dateTime = "$formattedDateCurrent $timeformat";

    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    double total_amount = (double.tryParse(get_qty.toString() ?? '0') ?? 0.0) * (double.tryParse(get_unitprice.toString() ?? '0') ?? 0.0);
    await db.insert('expenses',{
    'name': get_name,
    'inv_id': 0,
    'type': 1,
    'category_id': 1 ,
    'quantity_before': 1 ,
    'quantity': get_qty,
    'quantity_after': 1 ,
    'amount': get_unitprice,
    'total_amount': total_amount,
    'remarks': 'N/A' ,
    'user_id': userId,
    'is_paid': 1,
    'created_at': dateTime,
    'updated_at': formattedDate,
    'is_deleted': 0,
    'is_uuid': uuid.v4(),
    'is_sync': 0,
    },
    conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return {'message': 'success',}; 
   }catch (e){
    print('Error: $e');
    return {'message': 'failed',}; 
   }
}


static Future<Map<String, dynamic>> update_expenses(
  dynamic id,
   String get_name,
   String get_qty,
   String get_unitprice,
   String get_date,
   ) async {
  
  try{
    final db = await AndroidDatabase.getDatabase();

    final getdata = (await db.query('expenses', where: 'id = ?', whereArgs:[id])).firstOrNull ?? {};
    final current_date = getdata['created_at'].toString() ?? '';
    final current_dateParse = DateTime.parse(current_date); 
    final get_current_time = DateFormat('HH:mm:ss').format(current_dateParse);

    final now = DateTime.now();


    final fullDate = DateTime.parse(get_date); 
    final formattedDateCurrent = DateFormat('yyyy-MM-dd').format(fullDate);

    final timeformat = DateFormat('HH:mm:ss').format(now);
    final dateTime = "$formattedDateCurrent $get_current_time";

    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    double total_amount = (double.tryParse(get_qty.toString() ?? '0') ?? 0.0) * (double.tryParse(get_unitprice.toString() ?? '0') ?? 0.0);
    await db.update('expenses',{
    'name': get_name,
    'quantity': get_qty,
    'amount': get_unitprice,
    'total_amount': total_amount,
    'created_at': dateTime,
    'updated_at': formattedDate,
    'is_sync': 0,
    },
    where: 'id = ?',
    whereArgs:[id],
    );

    return {'message': 'success',}; 
   }catch (e){
    print('Error: $e');
    return {'message': 'failed',}; 
   }
}




static Future<bool> delete_expenses(int id) async {
    final db = await AndroidDatabase.getDatabase();
    final result = await db.update(
    'expenses',
    {'is_deleted': 1,
    'is_sync': 0},
    where: 'id = ?',
    whereArgs: [id],
  );
  return result > 0;
}


}
