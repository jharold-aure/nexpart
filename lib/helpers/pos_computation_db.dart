import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
    

class AndroidPOS_Computation {
  static Future<void> computation(int transId) async {
     final db = await AndroidDatabase.getDatabase();
    // Initialize all variables
        double subTotal = 0;
        double net = 0,
        vatExempt = 0,
        seniorDiscount = 0,
        lessVat = 0,
        subtotalWithoutDiscount = 0,
        vatSales = 0,
        vat = 0,
        deduction = 0,
        scTotal = 0,
        total = 0;


        double roundUp2(double value) => (value * 100).ceil() / 100;


    // Get transaction
    final transactionList = await db.query('transactions', where: 'id = ?', whereArgs: [transId]);
    if (transactionList.isEmpty) return;
    final transaction = transactionList.first;

    // Parse values safely
    int noOfPax = int.tryParse(transaction['total_customer']?.toString() ?? '0') ?? 0;
    int seniorCount = int.tryParse(transaction['customer_with_discount']?.toString() ?? '0') ?? 0;
    double discountRate = (double.tryParse(transaction['owner_discount_percent']?.toString() ?? '0') ?? 0) / 100;
    int vatCheck = int.tryParse(transaction['is_vat']?.toString() ?? '0') ?? 0;
    String tableId = transaction['table_id']?.toString() ?? '1';
    double scRate = 0;
    if (tableId != '1') {
    scRate = (double.tryParse(transaction['sc_percent']?.toString() ?? '0') ?? 0) / 100;
    }

    // Get orders
    final orders = await db.query('ordered', where: 'tran_id = ? AND status != ?', whereArgs: [transId, 'CANCELLED']);

    for (final order in orders) {
      if ((order['type']?.toString() ?? '1') != '1') {
        subTotal += double.tryParse(order['amount']?.toString() ?? '0') ?? 0;
      }
    }



    double totalDiscount = (discountRate * subTotal);

    if (vatCheck == 1) {
      net = ((subTotal - totalDiscount) / 1.12);
      vatExempt = noOfPax > 0 ? ((net / noOfPax) * seniorCount) : 0;
      seniorDiscount = (0.2 * vatExempt);
      lessVat = (vatExempt * 0.12);
      subtotalWithoutDiscount = (subTotal - (seniorDiscount + lessVat));

      if (discountRate > 0 && seniorCount == 0) {
        scTotal = (net * scRate);
      } else {
        scTotal = (subtotalWithoutDiscount * scRate);
      }

      vatSales = (net - vatExempt);
      vat = (vatSales * 0.12);
      deduction = (lessVat + totalDiscount + seniorDiscount);
      total = (subTotal + scTotal - deduction);
    } else {
      net = (subTotal - totalDiscount);
      seniorDiscount = noOfPax > 0 ? ((0.2 * seniorCount) * (net / noOfPax)) : 0;
      scTotal = (subTotal * scRate);
      total = (net - seniorDiscount + scTotal);

      vatExempt = 0;
      lessVat = 0;
      vatSales = 0;
      vat = 0;
    }

    // Update transaction
    // await db.update(
    //   'transactions',
    //   {
    //     'sc_amount': scTotal.toDouble(),
    //     'pwd_amount': seniorDiscount.toString(),
    //     'owner_discount_value': totalDiscount.toDouble(),
    //     'lessVatDeduction': lessVat.toDouble(),
    //     'vat': vat.toDouble(),
    //     'vatSales': vatSales.toDouble(),
    //     'vatExemptSales': vatExempt.toDouble(),
    //     'total': total.toDouble(),
    //     'is_sync': 0,
    //   },
    //   where: 'id = ?',
    //   whereArgs: [transId],
    // );
      await db.update(
      'transactions',
      {
        'sc_amount': roundUp2(scTotal),
        'pwd_amount': roundUp2(seniorDiscount),
        'owner_discount_value': roundUp2(totalDiscount),
        'lessVatDeduction': roundUp2(lessVat),
        'vat': roundUp2(vat),
        'vatSales': roundUp2(vatSales),
        'vatExemptSales': roundUp2(vatExempt),
        'total': roundUp2(total),
        'is_sync': 0,
      },
      where: 'id = ?',
      whereArgs: [transId],
    );
  }
}
