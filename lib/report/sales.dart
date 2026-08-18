import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';


import 'package:my_app/globals.dart';
import 'package:my_app/orders.dart';
import 'package:my_app/app_drawer.dart'; 
import 'package:my_app/constants.dart';
import 'package:my_app/widget/modals.dart';
import 'package:my_app/print/print_transaction.dart'; 



import 'package:my_app/helpers/department_db.dart';
import 'package:my_app/widget/global_functions.dart';
import 'package:my_app/helpers/report_db.dart';


import 'package:my_app/print/print_sales_report.dart';
import 'package:my_app/widget/notification_service.dart';

class SalesReport extends StatefulWidget {
  const SalesReport({super.key});

  @override
  _SalesReportState createState() => _SalesReportState();
}

class _SalesReportState extends State<SalesReport> {
  List<Map<String, dynamic>> transactions = [];
  double grossSales = 0.0;
  double discount = 0.0;
  double seniorPwd = 0.0;
  double lessVat = 0.0;
  double vatExempt = 0.0;
  double vatAmount = 0.0;
  double cash = 0.0;
  double card = 0.0;
  double eWallet = 0.0;
  double serviceCharge = 0.0;
  double totalCharge = 0.0;
  double totalexpenses = 0.0;
  double cashremit = 0.0;
  int noOfPax = 0;


    DateTime? startDate;
    DateTime? endDate;


    String? startformat;
    String? endformat;



    int completedCount = 0;
    int cancelledCount = 0; 


  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    startDate = today;
    endDate = today;


  final formattedToday = DateFormat('yyyy-MM-dd').format(today);
  _getdata(startDate: formattedToday, endDate: formattedToday);
  }





  void _pickDateRange() async {
  final now = DateTime.now();
  final sevenDaysAgo = now.subtract(const Duration(days: 7));


  final picked = await showDateRangePicker(
    context: context,
    firstDate: sevenDaysAgo,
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




    await _getdata(startDate: formattedStart, endDate: formattedEnd);

     setState(() {
        startformat = formattedStart;
        endformat = formattedEnd;
    });
  }
}





  Future<void> _getdata({String? startDate, String? endDate}) async {
    final report  = await ReportDb.sales_report(startDate, endDate);

    var data = report["transactions"];
    var expenses = report["expenses"];

    completedCount = data.where((row) => row['order_status'] == 'COMPLETED').length;
    cancelledCount = data.where((row) => row['order_status'] == 'CANCELLED').length;
    
    final data2 = data.where((row) => row['order_status'] == 'COMPLETED');
    double gross = 0, 
    getdiscount = 0, 
    getsenior = 0, 
    getlessvat = 0, 
    getvatexempt = 0, 
    getvatamount = 0, 
    getcash = 0, 
    getcard = 0, 
    getgcash = 0, 
    getsc = 0,
    getexpenses = 0;
     
    int getpax = 0;

    for (var row in data2) {
      gross += double.tryParse(row['total'].toString()) ?? 0;
      getdiscount += double.tryParse(row['owner_discount_value'].toString()) ?? 0;
      getsenior += double.tryParse(row['pwd_amount'].toString()) ?? 0;
      getlessvat += double.tryParse(row['lessVatDeduction'].toString()) ?? 0;
      getvatexempt += double.tryParse(row['vatExemptSales'].toString()) ?? 0;
      getvatamount += double.tryParse(row['vat'].toString()) ?? 0;
      getpax += int.tryParse(row['total_customer'].toString()) ?? 0;

        if(row['mode_of_payment'] == 'Cash'){
        getcash += double.tryParse(row['total'].toString()) ?? 0;
        }
        if(row['mode_of_payment'] == 'Debit / Credit Card'){
        getcard += double.tryParse(row['total'].toString()) ?? 0;
        }
        if(row['mode_of_payment'] == 'GCash / Maya'){
        getgcash += double.tryParse(row['total'].toString()) ?? 0;
        }

      getsc += double.tryParse(row['sc_amount'].toString()) ?? 0;
    }


    for(var row2 in expenses){
    getexpenses += double.tryParse(row2['total_amount'].toString()) ?? 0;
    }
    
    print('row2: $getexpenses');


    setState(() {
      grossSales = (gross) + getdiscount + getsenior -  getsc;
      discount = getdiscount;
      seniorPwd = getsenior;
      lessVat = getlessvat;
      vatExempt = getvatexempt;
      vatAmount = getvatamount;
      cash = getcash;
      card = getcard;
      eWallet = getgcash;
      serviceCharge = getsc;
      totalCharge = gross - getexpenses; 
      noOfPax = getpax;
      totalexpenses = getexpenses;
      cashremit = getcash - totalexpenses;
    });
     print('expenses: $expenses');
  }



  Widget _reportTile(IconData icon, String title, double value, {Color color = Colors.blue}) {
    return Card(
        elevation: 4,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: Text(
          "₱${NumberFormat('#,##0.00', 'en_PH').format(value)}",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

   Widget _trTile(IconData icon, String title, int value, {Color color = Colors.blue}) {
    return Card(
        elevation: 4,
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: Text(
          "${value}",
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }

Widget _buildSectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Align(
      alignment: Alignment.centerLeft, // 👈 Always left
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
          letterSpacing: 0.3,
        ),
      ),
    ),
  );
}

    @override
  Widget build(BuildContext context) {
  return WillPopScope(
   onWillPop: () async => false, 
   
    child: Scaffold(
    backgroundColor: Colors.grey[300], 
            appBar: AppBar(
            title: const Text('Sales Report',style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
            centerTitle: true,
            leading: Builder( builder: (context) => InkWell(
            onTap: () {
            Scaffold.of(context).openDrawer(); },
            child: const Icon(Icons.menu),),),
            backgroundColor: Colors.blue, 
            foregroundColor: Colors.white, 
              actions: [
                  IconButton(
                  icon: const Icon(Icons.print, color: Colors.white),
                  onPressed: () async {
                     await Print.print_sales_report(context, startformat, endformat);
                  },
                ),
              ],
            
            ),
            drawer: const AppDrawer(),

        floatingActionButton: FloatingActionButton(
        onPressed: _pickDateRange,
        backgroundColor: Colors.pink[300], // 🎨 Pink color
        child: const Icon(Icons.date_range, color: Colors.white,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(left: 12, right: 12, top: 12, bottom: 80),

        child: Column(
          children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                    child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, // keep left aligned
                    children: [
                      Row( 
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // 👈 pushes left & right
                        children: [ 
                        _buildSectionTitle('Transactions'),
                              Text( '${DateFormat('MM/dd/yy').format(startDate!)} - ${DateFormat('MM/dd/yy').format(endDate!)}',
                              style: TextStyle( fontSize: 12, fontWeight: FontWeight.bold,  color: Colors.grey[600], ),),
                            ],
                        ),
                    Row( 
                      children: [
                        Expanded(child: _trTile(Icons.check_circle, "Completed", completedCount, color: Colors.green),),
                    ], 
                    ),
                    Row( 
                      children: [
                        Expanded(child: _trTile(Icons.cancel, "Cancelled", cancelledCount, color: Colors.red),),
                    ], 
                    ),
                      Row( 
                      children: [
                        Expanded(child: _trTile(Icons.group, "No of Pax", noOfPax, color: Colors.purple),),
                    ], 
                    ),
                    ],
                    ),
                    ),
                    ),




               Card(
                elevation: 8,
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                    child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, // keep left aligned
                    children: [
                      Row( 
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // 👈 pushes left & right
                        children: [ 
                        _buildSectionTitle('Sales'),
                              // Text( '${DateFormat('MM/dd/yy').format(startDate!)} - ${DateFormat('MM/dd/yy').format(endDate!)}',
                              // style: TextStyle( fontSize: 12, fontWeight: FontWeight.bold,  color: Colors.grey[600], ),),
                            ],
                        ),

                    Row( 
                      children: [
                        Expanded(child: _reportTile( Icons.bar_chart, "Gross Sales", grossSales, color: Colors.green, ),),
                    ], 
                    ),
                    ],
                    ),
                    ),
                    ),
             


                Card(
                 elevation: 8,  
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                _buildSectionTitle('Additional and Deduction'),
                _reportTile(Icons.room_service, "Additional Charges", serviceCharge, color: Colors.orange),     
                _reportTile(Icons.local_offer, "Discount", discount, color: Colors.red),
                _reportTile(Icons.accessibility, "PWD / Senior", seniorPwd, color: Colors.purple),
                ],
                ),
                ),
                ),


                Card(
                 elevation: 8,  
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                _buildSectionTitle('VAT'),
                _reportTile(Icons.remove_circle, "Less VAT", lessVat, color: Colors.orange),
                _reportTile(Icons.receipt_long, "VAT Exempt Sales", vatExempt, color: Colors.teal),
                _reportTile(Icons.percent, "VAT Amount", vatAmount, color: Colors.deepPurple),
                ],
                ),
                ),
                ),

                 Card(
                 elevation: 8,  
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                _buildSectionTitle('Payments'),
                _reportTile(Icons.payments, "Cash", cash, color: Colors.green),
                _reportTile(Icons.credit_card, "Debit / Credit Card", card, color: Colors.blue),
                _reportTile(Icons.qr_code_scanner, "Gcash / Maya", eWallet, color: Colors.cyan),
                 ],
                ),
                ),
                ),

                Card(
                elevation: 8,  
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                _buildSectionTitle('Remit Summary'),
                _reportTile(Icons.account_balance_wallet, "Cash Remit", cash, color: Colors.green),
                _reportTile(Icons.receipt_long, "Expenses", totalexpenses, color: Colors.red),
                _reportTile(Icons.account_balance, "Total Cash Remit", cashremit, color: Colors.blue),
                ],
                ),
                ),
                ),     

                Card(
                 elevation: 8,  
                shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(12), ),
                child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, 
                children: [
                _buildSectionTitle('Summary'),
                _reportTile(Icons.summarize, "Total Net", totalCharge, color: Colors.black),
                /////
                  // ElevatedButton(
                  //       onPressed: () {
                  //         NotificationService.showNotification(
                  //           id: 0,
                  //           title: 'Hello!',
                  //           body: 'This is a test notification 📢',
                  //         );
                  //       },
                  //       child: const Text("Show Notification"),
                  //     )

                      //////

                ],
                ),
                ),
                ),            
                
          ],
        ),
      ),
    ),
    );
  }


}
