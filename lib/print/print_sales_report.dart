import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'dart:io';
import 'package:intl/intl.dart';

import 'package:my_app/constants.dart'; // contains baseUrl
import 'package:my_app/globals.dart';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:my_app/helpers/database_helper.dart';


import 'printer_service.dart'; 
import 'package:my_app/helpers/print_other_db.dart';
import 'package:my_app/widget/global_functions.dart';

class Print{
  static final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

  static Future<void> print_sales_report(BuildContext context, requestStartDate, requestEndDate) async {

    String startDate = requestStartDate != null && requestStartDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestStartDate))
    : DateFormat('yyyy-MM-dd').format(DateTime.now());

String endDate = requestEndDate != null && requestEndDate.isNotEmpty
    ? DateFormat('yyyy-MM-dd').format(DateTime.parse(requestEndDate).add(Duration(days: 1)))
    : DateFormat('yyyy-MM-dd').format(DateTime.now().add(Duration(days: 1)));



    try {  
      Future<bool> checkPrinter() async {
        final data = await DBHelper.getSettings();
        final isPrinter = data?['isPrinterEnabled'] ?? 0;
        print("Printer: $isPrinter");

        if (isPrinter != 1) {
          showError(context, 'Printer is Disabled');
          return false;
        }
        return true;
      }

      // Usage
      final printerEnabled = await checkPrinter();
      if (!printerEnabled) return;



  await PrinterService.connectPrinter(context);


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
  double net = 0.0;

  double totalexpenses = 0.0;
  double cashremit = 0.0;
  int noOfPax = 0;


  dynamic? getwidth = 24;
  dynamic? getleftMargin = 1;
  dynamic? getrightMargin = 1;
  dynamic? getfontSize = "S";
  dynamic? getisBold = 0;

  dynamic? getsecondaryfontSize = "S";
  dynamic? getsecondaryisBold = 0;

  int completedCount = 0;
  int cancelledCount = 0; 




  Future<void> fetchData() async {
    final report = await PrintOther_Db.sales_report(requestStartDate, requestEndDate);  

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
      net = gross - getexpenses; 
      noOfPax = getpax;
      totalexpenses = getexpenses;
      cashremit = getcash - totalexpenses;  
 }



Future<void> getloadSettings() async  {
    final data = await DBHelper.getSettings();
    if (data != null) {
        print("🔍 DBHelper.getSettings() result: $data");
           getwidth = int.tryParse(data['paperWidth'].toString()) ?? 0;
           getleftMargin = int.tryParse(data['marginLeft'].toString()) ?? 0;
           getrightMargin = int.tryParse(data['marginRight'].toString()) ?? 0;
       
          getfontSize = data['fontSize']?.toString() ?? 'M';
          getisBold = int.tryParse(data['isBold'].toString()) ?? 0;

          getsecondaryfontSize = data['secondaryfontSize']?.toString() ?? 'M';
          getsecondaryisBold = int.tryParse(data['secondaryisBold'].toString()) ?? 0;
    }

  }





await getloadSettings();


String formatLine(String left, String middle, String right, {
   int width = 0,
   int leftMargin = 0,
   int rightMargin = 0,
}) 
{
    width = getwidth ?? width;
    leftMargin = getleftMargin  ?? leftMargin;
    rightMargin = getrightMargin ?? rightMargin;

  int usableWidth = width - leftMargin - rightMargin;
  int totalContentLength = left.length + middle.length + right.length;
  String result;

  if (totalContentLength >= usableWidth) {
    // Content too long, just concat with margins
    result = ' ' * leftMargin + '$left $middle $right' + ' ' * rightMargin;
  } else {
    // Space to distribute between left-middle and middle-right
    int space = usableWidth - totalContentLength;
    int leftSpacing = (space / 2).floor();
    int rightSpacing = space - leftSpacing;

    result = ' ' * leftMargin + left + ' ' * leftSpacing + middle + ' ' * rightSpacing + right + ' ' * rightMargin;
  }

  return result;
}

String centerText(String text, [int width = 0]) {
  width = getwidth ?? width;
  final lines = <String>[];


  for (int i = 0; i < text.length; i += width) {
    String line = text.substring(i, (i + width > text.length) ? text.length : i + width);
    int leftPadding = ((width - line.length) / 2).floor();
    lines.add(' ' * leftPadding + line);
  }

  return lines.join('\n');
}



String leftRight(String left, String right, {
  int width = 0, 
  int leftMargin = 0, 
  int rightMargin = 0
  })   {
    width = ((getwidth ?? width) / 2).toInt();
    leftMargin = getleftMargin  ?? leftMargin;
    rightMargin = getrightMargin ?? rightMargin;

  int usableWidth = width - leftMargin - rightMargin;
  int totalLength = left.length + right.length;

  if (totalLength >= usableWidth) {
    return ' ' * leftMargin + left + ' ' + right + ' ' * rightMargin;
  }

  // Otherwise, add space between left and right
  int space = usableWidth - totalLength;
  return ' ' * leftMargin + left + ' ' * space + right + ' ' * rightMargin;
}



      // 🔹 Step 5: Send print commands`
      try {
      await fetchData(); 
      final buffer = StringBuffer();    
      String valuebold = '\x1B\x45\x00'; // Bold OFF
      String valuesize = '\x1D\x21\x00';   // Normal size
      if (getsecondaryisBold == 1)  // Bold ON
      {
      valuebold = '\x1B\x45\x01';
      }

      if (getsecondaryfontSize == 'M')
      {
        valuesize = '\x1D\x21\x11'; // Double width + height
      }

      else if (getsecondaryfontSize == 'L')
      {
        valuesize = '\x1D\x21\x33'; // Double width + height
      }
     


      String boldOn = valuebold; 
      String boldOff = '\x1B\x45\x00'; // Bold OFF
      String doubleHeightWidthOn = valuesize ; 
      String normalSize = '\x1D\x21\x00';          // Normal size

      final currencyFormat = NumberFormat('#,##0.00');
      buffer.writeln(centerText('Sales Report'));
      buffer.writeln(formatLine('Date:', '', '${startDate.toString()} - ${endDate.toString()}'));
      buffer.writeln(centerText('________________'));
      buffer.writeln(centerText(''));

      buffer.writeln(formatLine('Gross Sales:', '', currencyFormat.format(grossSales)));

      buffer.writeln(centerText(''));
      buffer.writeln(formatLine('Additional Charges:', '', currencyFormat.format(serviceCharge)));
      buffer.writeln(formatLine('Discount:', '', currencyFormat.format(discount)));
      buffer.writeln(formatLine('Senior/Pwd:', '', currencyFormat.format(seniorPwd)));
      buffer.writeln(formatLine('Less Vat:', '', currencyFormat.format(lessVat)));
      buffer.writeln(formatLine('Vat Exempt:', '', currencyFormat.format(vatExempt)));
      buffer.writeln(formatLine('Vat Amount:', '', currencyFormat.format(vatAmount)));

      buffer.writeln(centerText(''));
      buffer.writeln(formatLine('Cash:', '', currencyFormat.format(cash)));
      buffer.writeln(formatLine('Debit/Credit Card:', '', currencyFormat.format(card)));
      buffer.writeln(formatLine('Gcash/Maya:', '', currencyFormat.format(eWallet)));

      buffer.writeln(centerText(''));
      buffer.writeln(formatLine('Summarry Remit:', '', ''));
      buffer.writeln(formatLine('Cash:', '', currencyFormat.format(cash)));
      buffer.writeln(formatLine('Expenses', '', currencyFormat.format(totalexpenses)));
      buffer.writeln(formatLine('Total Cash Remit', '', currencyFormat.format(cashremit)));

      buffer.writeln(centerText(''));
      buffer.writeln(formatLine('Total Net:', '', currencyFormat.format(net)));

      buffer.writeln(centerText(''));
      buffer.writeln(centerText('Transactions'));
      buffer.writeln(formatLine('Completed:', '', '$completedCount'));
      buffer.writeln(formatLine('Cancelled:', '', '$cancelledCount'));
      buffer.writeln(formatLine('No of Pax:', '', '$noOfPax'));

      buffer.writeln('');
      buffer.writeln('');
      buffer.writeln('');
      buffer.writeln('');



    
    

  
 
       
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x40]));
        if (getfontSize == 'S') {
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x4D, 0x01]));// Font A (default) Font b 01 (smaller)
        }
        else if (getfontSize == 'M'){
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x4D, 0x00]));// Font A (default) Font b 01 (smaller)
        }
        else
        await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x21, 0x11])); // No scaling (normal)


        if (getisBold == 1) {
        await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x45, 0x01]));  // Bold ON
        }
        else
        {
           await bluetooth.writeBytes(Uint8List.fromList([0x1B, 0x45, 0x00])); 
        }
  
        await bluetooth.writeBytes(Uint8List.fromList(utf8.encode(buffer.toString()))); //auto cut
        await bluetooth.writeBytes(Uint8List.fromList([0x0A, 0x0A, 0x0A]));
        await Future.delayed(Duration(milliseconds: 200));
        await bluetooth.writeBytes(Uint8List.fromList([0x1D, 0x56, 0x00]));


       
        await Future.delayed(Duration(seconds: 1));
        await bluetooth.disconnect();
      } catch (e) {
        return _showDialog(context, "Print Failed", "❌ Printer error print: ${e.toString()}");
      }
    } catch (e) {
      return _showDialog(context, "Unexpected Error", "❌ ${e.toString()}");
    }
  }
  

  static Future<void> _showDialog(BuildContext context, String title, String message,
      {bool showBluetoothOption = false}) async {
    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (showBluetoothOption)
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                if (Platform.isAndroid) {
                  final intent = AndroidIntent(
                    action: 'android.settings.BLUETOOTH_SETTINGS',
                  );
                  await intent.launch();
                }
              },
              child: const Text('Open Bluetooth'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
