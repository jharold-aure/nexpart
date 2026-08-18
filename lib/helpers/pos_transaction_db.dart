import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';





class POSTransaction_DB {
static Future<Map<String, dynamic>> transactions(requestStartDate, requestEndDate) async {
try{

    final db = await AndroidDatabase.getDatabase();



  String startDate = requestStartDate != null && requestStartDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestStartDate))
    : DateFormat('yyyy-MM-dd').format(DateTime.now());

String endDate = requestEndDate != null && requestEndDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestEndDate).add(Duration(days: 1)))
    : DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 1)));

            final transactions = await db.rawQuery('''
            SELECT 
                transactions.sc_amount,
                transactions.id,
                transactions.table_id AS tableid,
                transactions.number AS nn,
                transactions.total AS amount,
                transactions.mode_of_payment,
                transactions.slug,
                transactions.type,
                transactions.created_at AS date,
                tables.name AS table_name,
                users.name AS user_name,
                transactions.is_vat,
                transactions.cashier,
                transactions.number,
                transactions.is_sync,  
                transactions.status         
            FROM transactions
            JOIN tables ON transactions.table_id = tables.cloud_id
            JOIN users ON transactions.cashier = users.cloud_id
            WHERE transactions.created_at BETWEEN ? AND ?
                AND transactions.status = 'PAID'
                AND transactions.order_status != 'CANCELLED'
            ORDER BY transactions.id DESC
            ''', [startDate, endDate]);


        // final now = DateTime.now();
        // final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

       
       

            return {
                'transactions': transactions,
                'message': 'success',
            };

     } catch (e){
    print('Error: $e');
    return{'message': 'failed'};
}

}

static Future <Map<String, dynamic>?> getordered(String tranid) async{
try{
    final db = await AndroidDatabase.getDatabase();
    final tr = await db.query('transactions', where: 'id = ?', whereArgs:[tranid]);
    final get_tr = tr.isNotEmpty ? tr.first : {};
    final tr_uuid = get_tr['is_uuid'];
    final ordered = await db.rawQuery('''
        SELECT ordered.*, menus.name as name
        FROM ordered
        JOIN menus ON ordered.menu_id = menus.id
        WHERE ordered.tran_uuid = ? AND ordered.status != 'CANCELLED'
        ''', [tr_uuid]);
        
        return {
            'ordered': ordered,
            'message': 'success', 
        };

    }catch (e){
    print('Error: $e');
    return{'message': 'failed'};
    }



}

static Future<int?> checkcode(String code) async {
 final db = await AndroidDatabase.getDatabase();

 final check = (await db.query('settings', where: 'code = ?', whereArgs:[code])).firstOrNull;
  if (check != null){
    return 1;
  }
  else {
    return 2;
  }
}




static Future <Map<String, dynamic>?> returntable(String tranid, String tableID ) async {
try {

      final db = await AndroidDatabase.getDatabase();
    final checktable = (await db.query('tables', 
                        where: 'cloud_id = ?',
                        whereArgs: [tableID],)).firstOrNull ?? {};
    print('$checktable');

    final table_id = int.tryParse(tableID.toString());
    if (checktable['status'] == '0'){
        await db.update('transactions',
                 {'mode_of_payment': null,
                 'amount':null,
                 'status' : 'UNPAID',
                 'order_status' : 'PREPARING',
                 'is_sync': 0,},
                    where: 'id = ?',
                    whereArgs: [tranid],);

        await db.update('tables',
                {'status': '1',
                'is_sync': 0,},
                where: 'cloud_id = ?',
                whereArgs: [tableID]);

        return {'message': 'success'};          
     
    }
    else{
         return {'message': 'occupied'};   
       
    }




}catch (e){
    print('Error: $e');
    return{'message': 'failed'};
}

}



}










