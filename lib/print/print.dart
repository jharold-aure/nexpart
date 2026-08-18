import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'dart:io';

import 'package:my_app/constants.dart'; // contains baseUrl
import 'package:my_app/globals.dart';
import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:my_app/helpers/database_helper.dart';
import 'dart:async';
import 'printer_service.dart' as printer_service2;

import 'package:my_app/helpers/printer_db.dart';
import 'package:my_app/helpers/pos_print_db.dart';
import 'package:my_app/widget/global_functions.dart';

class PrinterService {
  static final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;

  static Future<void> printReceipt(BuildContext context) async {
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

     
      final printerEnabled = await checkPrinter();
      if (!printerEnabled) return;




    
    bool isConnected = await bluetooth.isConnected ?? false;

     // Get saved printer address from DB
      final data = await Printer_db.getPrinter();
      String? savedAddress;
      if (data != null) {
        savedAddress = data['printer_address'] ?? "";
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠ Printer not configured — set up in app first')),
        );
        return;
      }


          if (!isConnected) {
        try {
          // Search for paired devices (max 5s)
          List<BluetoothDevice> devices = await bluetooth
              .getBondedDevices()
              .timeout(const Duration(seconds: 3));

          if (devices.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('⚠ No paired printers found')),
            );
            return;
          }

          // Find saved printer or fallback
          final device = devices.firstWhere(
            (d) => d.address == savedAddress,
            orElse: () => devices.first,
          );

          // Try connecting
          await bluetooth.connect(device);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ Connected to ${device.name}')),
          );
        } on TimeoutException {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('⏳ Bluetooth search timed out')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Already connected to printer')),
        );
      }



   dynamic? getwidth = 24;
  dynamic? getleftMargin = 1;
  dynamic? getrightMargin = 1;
  dynamic? getfontSize = "S";
  dynamic? getisBold = 0;

  dynamic? getsecondaryfontSize = "S";
  dynamic? getsecondaryisBold = 0;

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


      try {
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

      buffer.writeln(leftRight("Width:$getwidth", ""));
      buffer.writeln(formatLine("Margin Left: $getleftMargin", "", "right: $getrightMargin"));
      buffer.writeln(leftRight("Fontsize: $getfontSize", "Bold: $getisBold"));
      buffer.writeln(leftRight("Fontsize: $getsecondaryfontSize", "Bold: $getsecondaryisBold"));
      buffer.writeln(centerText('Company Name'));
      buffer.writeln(centerText("123456789"));
      buffer.writeln(centerText("abcABC!@#"));
 
      // buffer.writeln(centerText(settings['address']?.toString() ?? ''));
      //

      // buffer.writeln(centerText("------------------------------------------"));
      // buffer.writeln(centerText("------------------------------------------"));
      // buffer.writeln(formatLine("Cashier: ${cashier['name']?.toString() ?? '0'}", "", "${transactions['table_name']?.toString() ?? '0'}"));
      // buffer.writeln(formatLine("Trans #: ${settings['number']?.toString() ?? '0'}", "", "${transactions['created_at']?.toString() ?? '0'}"));
      // buffer.writeln(formatLine("Customer Name: ", "", "${transactions['payor_name']?.toString() ?? ''}"));
      // buffer.writeln(formatLine("Reference #:", "", "${transactions['payor_number']?.toString() ?? ''}"));
      // buffer.writeln(formatLine("Mde of Payment:", "", "${transactions['mode_of_payment']?.toString() ?? ''}"));
    

      // buffer.writeln(centerText("------------------------------------------"));
     
        
      buffer.writeln(formatLine( '1', 'Test Item', '100.00'));
      buffer.writeln(formatLine( '2', 'Test Item 2', '200.00'));  
    

      buffer.writeln(formatLine("Subtotal", "", "400.00"));
       buffer.writeln(centerText("-----------------------------"));

      buffer.writeln(boldOn + doubleHeightWidthOn);
      buffer.writeln(leftRight("TOTAL", "400,00"));
      buffer.writeln(boldOff + normalSize);



  
      buffer.writeln(formatLine("", "Test Print Success", ""));
      buffer.writeln(formatLine("", "******", ""));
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
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: Try To Reconnect your Bluetooth Printer')),
      );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: Try To Reconnect your Bluetooth Printer')),
      );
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
