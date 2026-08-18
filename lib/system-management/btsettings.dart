import 'package:flutter/material.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/constants.dart';
import 'package:my_app/app_drawer.dart';
import 'package:my_app/print/print.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:my_app/helpers/database_helper.dart';
import 'package:permission_handler/permission_handler.dart';


import 'package:my_app/helpers/printer_db.dart';

class BluetoothPrinterSettingsPage extends StatefulWidget {
  @override
  State<BluetoothPrinterSettingsPage> createState() => _BluetoothPrinterSettingsPageState();
}

class _BluetoothPrinterSettingsPageState extends State<BluetoothPrinterSettingsPage> {
  final BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> devices = [];
  bool isLoading = true;
  String? savedDeviceAddress;




 @override
void initState() {
  super.initState();
    loadBluetoothDevices();
        checkAndRequestBluetoothPermissions().then((_) {
      // do something if needed
    });


}

Future<void> checkAndRequestBluetoothPermissions() async {
    await [
      Permission.bluetooth,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.locationWhenInUse,
    ].request();
  }

  Future<void> loadBluetoothDevices() async {
    try {
      await fetchSavedPrinter(); // fetch saved printer before showing list

      bool? isOn = await bluetooth.isOn;
      if (isOn == true) {
        List<BluetoothDevice> bondedDevices = await bluetooth.getBondedDevices();
        setState(() {
          devices = bondedDevices;
          isLoading = false;
        });
      } else {
        showError("Bluetooth is OFF. Please enable it.");
        setState(() => isLoading = false);
      }
    } catch (e) {
      showError("Failed to load Bluetooth devices.");
      setState(() => isLoading = false);
    }
  }

  // 🔹 NEW: Fetch saved printer from server
  Future<void> fetchSavedPrinter() async {
    try {
      // final uri = Uri.parse('$baseUrl/get-printer');
      // final response = await http.get(uri);

      // if (response.statusCode == 200)       {
      // final data = json.decode(response.body);

      final data = await Printer_db.getPrinter();
      if (data != null)
      {
        setState(() {
          savedDeviceAddress = data['printer_address'];
        });
      } else {
        print("Failed to fetch saved printer");
      }
    } catch (e) {
      print("Error fetching saved printer: $e");
    }
  }

  Future<void> savePrinterToMySQL(String name, String address) async {
    try {
   
    final data = await Printer_db.savePrinter(name, address);
     if (data != null && data['message'] == 'success'){
        setState(() => savedDeviceAddress = address);
        showMessage("✅ Saved printer: $name");
      } else {
        showError("❌ Failed to save printer to server.");
      }
    } catch (e) {
      showError("❌ Network error while saving printer.");
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.green),
    );
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
  return WillPopScope(
   onWillPop: () async => false, 
   
    child: Scaffold(
      backgroundColor: Colors.grey[300], 
     appBar: AppBar(
  title: const Text(
    "Bluetooth Printer Settings",
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  ),
  centerTitle: false, // left-align the title
  elevation: 3,
  backgroundColor: Colors.blue,
  foregroundColor: Colors.white,
  leading: Builder(
    builder: (context) => InkWell(
      onTap: () {
        Scaffold.of(context).openDrawer();
      },
      child: const Icon(Icons.menu),
    ),
  ),
  actions: [
    Padding(
      padding: const EdgeInsets.only(right: 12.0),
      child: TextButton(
        onPressed: () async {
          await PrinterService.printReceipt(context);
        },
        style: TextButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Colors.black),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        child: const Text(
          'Test Print',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    ),
  ],
),
drawer: const AppDrawer(),

       floatingActionButton: FloatingActionButton(
        onPressed: (){
           showDialog(
            context: context,
            builder: (context) => PrinterSettingsModal(),
          );
        },
        backgroundColor: Colors.pink[300], // 🎨 Pink color
        child: Icon(Icons.settings, color: Colors.white),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : devices.isEmpty
              ? Center(child: Text("No paired Bluetooth printers found."))
              : ListView.builder(
                  itemCount: devices.length,
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    return ListTile(
                      title: Text(device.name ?? "Unknown"),
                      subtitle: Text(device.address ?? ""),
                      trailing: savedDeviceAddress == device.address
                          ? Icon(Icons.check_circle, color: Colors.green)
                          : null,
                       onTap: () => savePrinterToMySQL(
                        device.name ?? "Unknown",
                        device.address ?? "",
                      ),
                    );
                  },
                ),
    ),
    );
  }
}





 // <-- Add this import

class PrinterSettingsModal extends StatefulWidget {
  @override
  _PrinterSettingsModalState createState() => _PrinterSettingsModalState();
}

class _PrinterSettingsModalState extends State<PrinterSettingsModal> {
  final paperWidthController = TextEditingController();
  final marginLeftController = TextEditingController();
  final marginRightController = TextEditingController();
  String fontSize = 'M';
  bool isBold = false;

  final sizeLabels = {'S': 'x1', 'M': 'x2', 'L': 'x4'};

  

  String secondaryfontSize = 'M';
  bool secondaryisBold = false;
  int? isPrinter;
  bool isPrinterEnabled = false; 

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final data = await DBHelper.getSettings();
    if (data != null) {
      setState(() {
        paperWidthController.text = data['paperWidth'] ?? '';
        marginLeftController.text = data['marginLeft'] ?? '';
        marginRightController.text = data['marginRight'] ?? '';
        fontSize = data['fontSize'] ?? 'M';
        isBold = data['isBold'] == 1;

        secondaryfontSize = data['secondaryfontSize'] ?? 'M';
        secondaryisBold = data['secondaryisBold'] == 1;
        isPrinter = data['isPrinterEnabled'];
        isPrinterEnabled = (isPrinter == 1);
       
      });
    }
  }





  @override
Widget build(BuildContext context) {
  return AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    title: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Printer Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        Switch(
          value: isPrinterEnabled,
          onChanged: (value) => setState(() => isPrinterEnabled = value),
        ),
      ],
    ),
    content: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // === PAPER SETTINGS ===
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Paper Settings",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: paperWidthController,
                    enabled: isPrinterEnabled, // ✅ disable when toggle OFF
                    decoration: const InputDecoration(
                      labelText: 'Paper Width (mm)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: marginLeftController,
                          enabled: isPrinterEnabled, // ✅
                          decoration: const InputDecoration(
                            labelText: 'Margin Left',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: marginRightController,
                          enabled: isPrinterEnabled, // ✅
                          decoration: const InputDecoration(
                            labelText: 'Margin Right',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // === FONT SETTINGS ===
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IgnorePointer( // ✅ disables children if OFF
                ignoring: !isPrinterEnabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Primary Font",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    DropdownButton<String>(
                      value: fontSize,
                      isExpanded: true,
                      items: ['S', 'M', 'L'].map((size) {
                        return DropdownMenuItem(
                          value: size,
                          child: Text(sizeLabels[size]!),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => fontSize = value!),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("Bold"),
                      value: isBold,
                      onChanged: (value) => setState(() => isBold = value),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // === SECONDARY FONT SETTINGS ===
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IgnorePointer( // ✅ disables children if OFF
                ignoring: !isPrinterEnabled,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Secondary Font",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    DropdownButton<String>(
                      value: secondaryfontSize,
                      isExpanded: true,
                      items: ['S', 'M', 'L'].map((size) {
                        return DropdownMenuItem(
                          value: size,
                          child: Text(sizeLabels[size]!),
                        );
                      }).toList(),
                      onChanged: (value) =>
                          setState(() => secondaryfontSize = value!),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text("Bold"),
                      value: secondaryisBold,
                      onChanged: (value) =>
                          setState(() => secondaryisBold = value),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        child: const Text('Cancel'),
        onPressed: () => Navigator.of(context).pop(),
      ),
      ElevatedButton.icon(
        icon: const Icon(Icons.save),
        label: const Text('Save'),
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () async {
          final settings = {
            'id': 1,
            'paperWidth': paperWidthController.text.trim().isEmpty
                ? '0'
                : paperWidthController.text.trim(),
            'marginLeft': marginLeftController.text.trim().isEmpty
                ? '0'
                : marginLeftController.text.trim(),
            'marginRight': marginRightController.text.trim().isEmpty
                ? '0'
                : marginRightController.text.trim(),
            'fontSize': fontSize,
            'isBold': isBold ? 1 : 0,
            'secondaryfontSize': secondaryfontSize,
            'secondaryisBold': secondaryisBold ? 1 : 0,
            'isPrinterEnabled': isPrinterEnabled ? 1 : 0,
          };

          await DBHelper.saveSettings(settings);
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Printer settings saved locally.")),
          );
        },
      ),
    ],
  );
}



}

