import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:my_app/constants.dart'; 

import 'package:my_app/globals.dart';
import 'dart:typed_data';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

import 'package:my_app/helpers/database_helper.dart';


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:my_app/constants.dart';

import 'package:my_app/helpers/printer_db.dart';



class PrinterService {
  static final BlueThermalPrinter _bluetooth = BlueThermalPrinter.instance;

  static Future<void> connectPrinter(BuildContext context) async {
    try {
      // Already connected?
      if (await _bluetooth.isConnected ?? false) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Printer Connected')),
        );
        return;
      }

      // Load saved printer
      final data = await Printer_db.getPrinter();
      if (data == null || data['printer_address'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠ Printer not configured — set up in app first')),
        );
        return;
      }
      String savedAddress = data['printer_address'];

      // Always disconnect first (safety)
      try {
        await _bluetooth.disconnect();
      } catch (_) {}

      // Try to connect using saved printer
      await _bluetooth.connect(BluetoothDevice("", savedAddress));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Connected to saved printer')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Connection failed')),
      );
    }
  }
}
