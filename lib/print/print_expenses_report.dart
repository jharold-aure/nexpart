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

  static Future<void> print_expenses_report(BuildContext context, requestStartDate, requestEndDate) async {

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


List<Map<String, dynamic>> expenses = [];


  dynamic? getwidth = 24;
  dynamic? getleftMargin = 1;
  dynamic? getrightMargin = 1;
  dynamic? getfontSize = "S";
  dynamic? getisBold = 0;

  dynamic? getsecondaryfontSize = "S";
  dynamic? getsecondaryisBold = 0;

  final dateFormat = DateFormat('yyyy-MM-dd');
  String? lastDate;



Future<void> fetchData() async {
    final data = await PrintOther_Db.expenses_report(requestStartDate, requestEndDate);
    if (data.isNotEmpty) {
        expenses = data;
    }else{
        expenses = [];
    }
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


      buffer.writeln(centerText('Expenses Report'));
      buffer.writeln(formatLine('Date:','', '${startDate.toString()} - ${endDate.toString()}',));
      buffer.writeln(centerText('________________'));
      buffer.writeln(centerText(''));
  

       for (var item in expenses) {
          final createdAt = item['created_at'];
          if (createdAt == null) continue;

          final date = DateTime.tryParse(createdAt.toString());
          if (date == null) continue;

          final dateStr = dateFormat.format(date);

          if (lastDate != dateStr) {
             buffer.writeln(formatLine('$dateStr','', '',));
            lastDate = dateStr;
          }

           buffer.writeln(formatLine('${item['name']}','x${item['quantity']}', '${item['total_amount']}',));
   
          print("${item['name']}  x${item['quantity']}  = ${item['total_amount']}");
        }
          

 
       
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
