import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:another_flushbar/flushbar.dart';
import 'globals.dart';
import 'orders.dart';
import 'app_drawer.dart'; 
import 'constants.dart';
import 'widget/modals.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'print/print_transaction.dart'; 
import 'package:intl/intl.dart';


import 'package:my_app/widget/global_functions.dart';
// local database
import 'package:my_app/helpers/pos_transaction_db.dart';
import 'package:my_app/helpers/pos_paidorunpaid_db.dart';

class Transaction extends StatefulWidget {
    const Transaction({super.key});

  @override
  _TransactionState createState() => _TransactionState();

  

}

class _TransactionState extends State<Transaction>{

List<Map<String, dynamic>>transactionlist = [];
List<Map<String, dynamic>>ordered = [];
String? message;

DateTime? startDate;
DateTime? endDate;
bool isLoading = false;

dynamic? paidsales;
dynamic? unpaidsales;

 

@override
void initState(){
super.initState();
getpaid_unpaid();
final today = DateTime.now();
  startDate = today;
  endDate = today;

  final formattedToday = DateFormat('yyyy-MM-dd').format(today);
  _transactions(startDate: formattedToday, endDate: formattedToday);
}



  Future<void> getpaid_unpaid() async {

  final userId = globalUserData['id'].toString();
  final data = await PaidorUnpaid.paid_unpaid(userId);
  if (data != null && data['message'] == 'success'){
   setState(() {
        paidsales = data['paid'] ?? '0';
        unpaidsales = data['unpaid'] ?? '0';

   });
  }
  else {
    paidsales = '0';
    unpaidsales = '0';
   }
  }


Future<void> _transactions({String? startDate, String? endDate}) async {
    setState(() {isLoading = true;});
 final data = await POSTransaction_DB.transactions(startDate, endDate);
if (data is Map<String, dynamic> && data['message'] == 'success'){
    setState(() {
       transactionlist = List<Map<String, dynamic>>.from(data['transactions']);
        // paidsales = data['paid'] ?? '0';
        // unpaidsales = data['unpaid'] ?? '0';
        isLoading = false;
        print('$transactionlist');
    });
  } else {
    print('Failed to load transactions');
    setState(() {isLoading = false;});
  }
}



Future<Map<String, dynamic>> getordered(String tranid) async {
  // final response = await http.get(Uri.parse("$baseUrl/getordered").replace(queryParameters: {'tranid': tranid,
  // }));
  // if (response.statusCode == 200) 
  
  final data = await POSTransaction_DB.getordered(tranid);
  if (data != null && data['message'] == 'success'){
    return data;
  } else {
    throw Exception("Failed");
  }
}


 Future<int?> verifycode(BuildContext context) {
      TextEditingController securtycode = TextEditingController();
          return showDialog<int>(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Enter Security Code',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: TextField(
                controller: securtycode,
                decoration: InputDecoration(
                  labelText: 'Security Code',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.pop(context,3),
                ),
                ElevatedButton(
                  child: const Text('Submit'),
                  onPressed: () async {
                    final code = securtycode.text.trim();
                    if (code.isNotEmpty) {
                    final res =  await POSTransaction_DB.checkcode(code);
                      if (res == 1){
                        Navigator.pop(context, 1);
                      }
                      else{
                        Navigator.pop(context, 2); 
                      }                                     
                    }
                  },
                ),
              ],
            ),
          );
        }


Future<void> returntable(String tranid, String tableID, String tablename ) async {
  // final response = await http.get(Uri.parse("$baseUrl/returntable").replace(queryParameters:{
  //    'tranid': tranid,
  //    'tableID': tableID,
  // }));
  // if (response.statusCode == 200) {
  //   final data = jsonDecode(response.body);
  //     message = data['message'];

  //     if(message == 'returned')
  
        final data = await POSTransaction_DB.returntable(tranid, tableID);

         if (data != null && data['message']== 'success'){
         setState(() {      
         transactionlist.removeWhere((transaction) => transaction['id'].toString() == tranid.toString());  
          });
            Navigator.pop(context);
          Flushbar(
            messageText:  Text(
              'Oredered Returned to ${tablename}',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
            margin: EdgeInsets.symmetric(horizontal: 80),
            borderRadius: BorderRadius.circular(8),
            flushbarPosition: FlushbarPosition.TOP,
          ).show(context);

          }
          else {
            Navigator.pop(context);
            Flushbar(
            messageText:  Text(
              '${tablename} Occupied',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
            margin: EdgeInsets.symmetric(horizontal: 80),
            borderRadius: BorderRadius.circular(8),
            flushbarPosition: FlushbarPosition.TOP,
          ).show(context);
          }
    }


  Future<void> _pickDate(bool isStart) async {
    // FocusScope.of(context).unfocus();

    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
        } else {
          endDate = picked;
        }
      });
    }
  }

  void _pickDateRange() async {
  final picked = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2020),
    lastDate: DateTime.now(),
    builder: (context, child) {
      return Center(
        child: SizedBox(
          width: 350,
          height: 600,
          child: FocusScope(
            node: FocusScopeNode(),
            child: child!,
          ),
        ),
      );
    },
  );

  if (picked != null) {
    setState(() {
      startDate = picked.start;
      endDate = picked.end;
    });

    final formattedStart = DateFormat('yyyy-MM-dd').format(picked.start);
    final formattedEnd = DateFormat('yyyy-MM-dd').format(picked.end);

    await _transactions(startDate: formattedStart, endDate: formattedEnd);

    setState(() {
      currentPage = 1;
    });
  }
}


int currentPage = 1;
final int itemsPerPage = 10;


 @override
Widget build(BuildContext context) {
  double screenWidth = MediaQuery.of(context).size.width;

  final currentItems = transactionlist
      .skip((currentPage - 1) * itemsPerPage)
      .take(itemsPerPage)
      .toList();
 return WillPopScope(
   onWillPop: () async => false, 
   
    child: Scaffold(
    backgroundColor: Colors.grey[300], 
    appBar: AppBar(
      title: const Text('Transaction',
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), ),
      centerTitle: true,
      leading: Builder(
        builder: (context) => InkWell(
          onTap: () {
            Scaffold.of(context).openDrawer();
          },
          child: const Icon(Icons.menu),
        ),
      ),
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white, 
    ),
    drawer: const AppDrawer(),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: double.infinity,
        child: Stack(
          children: [       
            // Positioned(
            //   bottom: 60,
            //   left: 0,
            //   right: 0,
            //   child: Center(
            //     child: Container(
            //       padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            //       decoration: BoxDecoration(
            //         color: Colors.blue,
            //         borderRadius: BorderRadius.circular(20),
            //       ),
            //       child: Row(
            //         mainAxisSize: MainAxisSize.min,
            //         children: [
            //           const Text('Paid: ', style: TextStyle(fontSize: 12, color: Colors.white)),
            //           Text(
            //             '₱${paidsales?.toString() ?? "0.00"}',
            //             style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
            //           ),
            //           const SizedBox(width: 8),
            //           const Text(' | Unpaid: ', style: TextStyle(fontSize: 12, color: Colors.white)),
            //           Text(
            //             '₱${unpaidsales?.toString() ?? "0.00"}',
            //             style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),
                Positioned(
                  bottom: 15,
                  right: 16,
                  child: FloatingActionButton(
                    onPressed: _pickDateRange,
                    backgroundColor: Colors.pink[300],
                    child: const Icon(Icons.date_range, color: Colors.white),
                  ),
                ),
                ],
              ),
            ),

            body: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Align(
                    alignment: Alignment.centerRight, // aligns to the right
                    child: Text(
                      '${DateFormat('MM/dd/yy').format(startDate!)} - ${DateFormat('MM/dd/yy').format(endDate!)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ),


          Expanded(         
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: currentItems.length,
                    itemBuilder: (context, index) {
                      final transaction = currentItems[index];
                      final tranId = transaction['id'];
                      final ordered = transaction['ordered'] ?? [];
                      final status = transaction['status'] ?? 'UNPAID';
                      final is_sync = transaction['is_sync'];


                      // Color badge for Paid / Unpaid
                      Color statusColor = status == 'PAID' ? Colors.green : Colors.red;

                      return GestureDetector(
                        onTap: () async {
                          final data = await getordered(tranId.toString());
                          final orderedItems = List<Map<String, dynamic>>.from(data['ordered'] ?? []);
                          showTransactionDialog(context, transaction, orderedItems);
                        },
                        child: Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: transaction['is_sync'] == 1 ? Colors.green : Colors.red,
                            ),
                          ),
                          elevation: 4,
                          shadowColor: Colors.grey.shade300,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      transaction['number'] ?? '',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        status,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Client/Specialist: ${transaction['table_name'] ?? ''}", style: const TextStyle(fontSize: 14, color: Colors.grey), ),
                                    // Text("₱${transaction['amount'] ?? '0.00'}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                     Text('₱${NumberFormat('#,##0.00').format( double.tryParse(transaction['amount'].toString()) ?? 0,)}', style: TextStyle(fontSize: 14, color: Colors.grey)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Cashier: ${transaction['user_name'] ?? ''}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    Text(transaction['date'] ?? '', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
          // Pagination controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: currentPage > 1 ? () => setState(() => currentPage--) : null,
                child: Container(
                  width: 80,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: currentPage > 1 ? Colors.blue : Colors.grey,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Previous', style: TextStyle(fontSize: 10, color: Colors.white)),
                ),
              ),
              const SizedBox(width: 10),
              Text('Page $currentPage of ${(transactionlist.length / itemsPerPage).ceil()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(width: 10),
              InkWell(
                onTap: (currentPage * itemsPerPage) < transactionlist.length ? () => setState(() => currentPage++) : null,
                child: Container(
                  width: 80,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (currentPage * itemsPerPage) < transactionlist.length ? Colors.blue : Colors.grey,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('Next', style: TextStyle(fontSize: 10, color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    ),
  );
}

// Dialog function (same as before)
void showTransactionDialog(
    BuildContext context,
    Map<String, dynamic> transaction,
    List<Map<String, dynamic>> ordered,
  ) {
  final tableID = transaction['tableid'];
  final tableName = transaction['table_name'];
  final tranId = transaction['id'];

  showDialog(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 400,
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Transaction number + Return + Print
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(transaction['number'] ?? '',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    Row(
                      children: [
                        // if (globalUserData['role'] == 2 ||
                        //     globalUserData['role'] == 1)
                          IconButton(
                            icon: const Icon(Icons.keyboard_return,
                                color: Colors.red),
                            onPressed: () async{
                              final checkcode = await verifycode(context);
                                if(checkcode == 1){
                                      await returntable(tranId.toString(), tableID.toString(), tableName.toString());                                                        
                                }else if(checkcode == 3){       

                                }else{
                                    await showError(context, 'Invalid Code!'); 
                                }
                                


                              // showDialog(
                              //   context: context,
                              //   builder: (_) => AlertDialog(
                              //     title: Row(
                              //       children: const [
                              //         Icon(Icons.warning_amber_rounded,
                              //             color: Colors.red),
                              //             SizedBox(width: 8),
                              //             Text("Return Item",
                              //             style: TextStyle(color: Colors.red)),
                              //       ],
                              //     ),
                              //     content: Text(
                              //         'Are you sure you want to return this transaction to $tableName?'),
                              //     actions: [
                              //       TextButton(
                              //           onPressed: () =>
                              //               Navigator.pop(context),
                              //               child: const Text('Cancel')),
                              //       TextButton(
                              //         onPressed: () async {
                              //           await returntable(
                              //               tranId.toString(),
                              //               tableID.toString(),
                              //               tableName.toString());                                 
                              //         },
                              //         child: const Text('Yes',
                              //             style:
                              //                 TextStyle(color: Colors.red)),
                              //       ),
                              //     ],
                              //   ),
                              // );
                            },
                          ),
                        IconButton(
                          icon: const Icon(Icons.print, color: Colors.blueGrey),
                          onPressed: () async {
                            await PrinterTransaction.printtransaction(
                                context, tranId);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text("Client/Specialist: ${transaction['table_name'] ?? ''}",
                    style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 8),
                Text("Ordered Items:",
                    style:
                        const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: ordered.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child:Row(
                        children: [
    
                          Expanded(
                            child: Text(
                              "x${item['quantity']} ${item['name']}",
                              style: const TextStyle(fontSize: 14),
                              overflow: TextOverflow.ellipsis,
                      
                            ),
                          ),
                          const SizedBox(width: 12), // spacing
                          // 👇 Price always stays visible
                          // Text("₱${item['amount']}",  style: const TextStyle(fontWeight: FontWeight.bold,   fontSize: 14,),),
                       Text('₱${NumberFormat('#,##0.00').format( double.tryParse(item['amount'].toString()) ?? 0,)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14,)),

                        ],
                      )

                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close')),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}





} // _TransactionState end