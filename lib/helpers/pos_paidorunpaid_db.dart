import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';


class PaidorUnpaid {


static Future<Map<String, dynamic>?> paid_unpaid(String userId)async{
try {
final db = await AndroidDatabase.getDatabase();



 final thisday = DateFormat('yyyy-MM-dd').format(DateTime.now());

        final paidval = await db.rawQuery('''
        SELECT SUM(total) as total_sum
        FROM transactions
        WHERE order_status != 'CANCELLED'
            AND status = 'PAID'
            AND DATE(created_at) = ?
            AND cashier = ? 
        ''', [thisday, userId]);

        final paidsales = paidval[0]['total_sum'] ?? 0;


         final unpaidval = await db.rawQuery('''
        SELECT SUM(total) as total_sum
        FROM transactions
        WHERE order_status != 'CANCELLED'
            AND status = 'UNPAID'
            AND DATE(created_at) = ?
            AND cashier = ? 
        ''', [thisday, userId]);

        final unpaidsales = unpaidval[0]['total_sum'] ?? 0;

            return {
                'message': 'success',
                'paid': paidsales,
                'unpaid': unpaidsales
            };

    }catch (e){
        print('Error" $e');
        return{'message': 'failed'};
    }

}

}