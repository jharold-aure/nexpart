import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';

import 'package:my_app/helpers/pos_computation_db.dart';


class PrintOther_Db {
  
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





static Future<Map<String, dynamic>?> get_current_stocks() async {
  try{
      final db = await AndroidDatabase.getDatabase();
   
    
      final stocks = await db.query('menus', where: 'is_deleted != ? AND is_combo != ?', 
      whereArgs:[1, 1], orderBy: 'quantity ASC',);
                    
      return {
        'message': 'success',
        'stocks': stocks,
      };

    }catch (e){
        print('Error: $e');
        return {'message': 'failed'};
      }
    }



  static Future<List<Map<String, dynamic>>> expenses_report(requestStartDate,  requestEndDate) async {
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




}












