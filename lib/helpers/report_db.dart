import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';  // for date
import 'dart:convert';



class ReportDb {
  static Future<Map<String, dynamic>> sales_report(requestStartDate,  requestEndDate) async {
    final db = await AndroidDatabase.getDatabase();


    String startDate = requestStartDate != null && requestStartDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestStartDate))
    : DateFormat('yyyy-MM-dd').format(DateTime.now());

String endDate = requestEndDate != null && requestEndDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestEndDate).add(Duration(days: 1)))
    : DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 1)));
    
    
  final transactions = await db.query('transactions',where: 'created_at BETWEEN ? AND ?',whereArgs: [startDate, endDate],);   

    final expenses = await db.query(
      'expenses',
      where: 'is_deleted != ? AND created_at BETWEEN ? AND ?',
      whereArgs: [1, startDate, endDate],
    );



  return {
    "transactions": transactions,
    "expenses": expenses,
  };  
}



    static Future<Map<String, dynamic>> menu_currentstocks(int page, {int limit = 20}) async {
      final db = await AndroidDatabase.getDatabase();
      final menus = await db.query('menus', where: 'is_deleted != ? AND is_combo != ?', 
                    whereArgs:[1, 1], orderBy: 'quantity ASC',);


        final countResult = await db.rawQuery('''
          SELECT COUNT(*) as total
          FROM menus
          WHERE is_deleted != 1 AND is_combo != 1
        ''');
        final total = Sqflite.firstIntValue(countResult) ?? 0;
        final settings = (await db.query('settings')).first;
          return {'menus': menus,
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




    //for expenses Report

  static Future<List<Map<String, dynamic>>> get_expenses_report(requestStartDate,  requestEndDate) async {
    final db = await AndroidDatabase.getDatabase();

   String startDate = requestStartDate != null && requestStartDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestStartDate))
    : DateFormat('yyyy-MM-dd').format(DateTime.now());

    String endDate = requestEndDate != null && requestEndDate.isNotEmpty
        ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestEndDate).add(Duration(days: 1)))
        : DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 1)));
        
     return db.rawQuery('''
        SELECT expenses.*, users.name AS cashier_name
        FROM expenses
        INNER JOIN users ON expenses.user_id = users.id
        WHERE expenses.is_deleted = ? 
          AND expenses.created_at BETWEEN ? AND ?
        ORDER BY expenses.created_at ASC
      ''', [0, startDate, endDate]);

  }



static Future<Map<String, dynamic>> update_expenses_report(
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
    'created_at': get_date,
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

   //for expenses Report end
}








