import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';


import 'package:path_provider/path_provider.dart';  // for getApplicationDocumentsDirectory()
import 'package:path/path.dart' as p;                  // for basename()

//pages
import 'package:my_app/globals.dart';
import 'package:my_app/orders.dart';
import 'package:my_app/app_drawer.dart'; 
import 'package:my_app/constants.dart';
import 'package:my_app/widget/modals.dart';
import 'package:my_app/print/print_transaction.dart'; 

//database
import 'package:my_app/helpers/expenses_db.dart';
import 'package:my_app/helpers/report_db.dart';


//other
import 'package:my_app/print/print_expenses_report.dart';
import 'package:my_app/widget/global_functions.dart';


class ExpensesReport extends StatefulWidget {
    const ExpensesReport({super.key});

  @override
  _ExpensesReportState createState() => _ExpensesReportState();
}

class _ExpensesReportState extends State<ExpensesReport>{
List<Map<String, dynamic>> expenses = [];
List<Map<String, dynamic>> filteredData = [];
List<Map<String, dynamic>> currentItems = [];
final userId = globalUserData['id'].toString();
bool isLoading = false;


DateTime? startDate;
DateTime? endDate;


String? startformat;
String? endformat;



@override
void initState(){
super.initState();
  get_expenses();

    final today = DateTime.now();
    startDate = today;
    endDate = today;

    final formattedToday = DateFormat('yyyy-MM-dd').format(today);
    get_expenses(startDate: formattedToday, endDate: formattedToday);
}




Future<void> get_expenses({String? startDate, String? endDate}) async {
    setState(() {isLoading = true;});
    final data = await ReportDb.get_expenses_report(startDate, endDate);
    if (data.isNotEmpty) {
      setState(() {
        expenses = data;
        isLoading = false;
      });
    }else{
      setState(() {
        expenses = [];
        isLoading = false;
      });
    }
     filteredData = List.from(expenses);
       setState(() {isLoading = false;});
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

    await get_expenses(startDate: formattedStart, endDate: formattedEnd);
     setState(() {
        startformat = formattedStart;
        endformat = formattedEnd;
    });
  }
}


int currentPage = 1;
final int itemsPerPage = 10;


      @override
      Widget build(BuildContext context) {
      currentItems = filteredData
      .skip((currentPage - 1) * itemsPerPage)
      .take(itemsPerPage)
      .toList();
    return WillPopScope(
    onWillPop: () async => false, 
    child: Scaffold(
    backgroundColor: Colors.grey[300], 
     appBar: AppBar(
      title: const Text('Expenses Report',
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
     actions: [
        IconButton(
        icon: const Icon(Icons.print, color: Colors.white),
        onPressed: () async {
            await Print.print_expenses_report(context, startformat, endformat);
        },
      ),
    ],
    
    ),


    drawer: AppDrawer(),
        floatingActionButton: FloatingActionButton(
        onPressed: _pickDateRange,
        backgroundColor: Colors.pink[300], // 🎨 Pink color
        child: const Icon(Icons.date_range, color: Colors.white,
        ),
      ),
      
      body: Padding(
      padding: EdgeInsets.all(12),
      child: Column(
      children:[ 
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
        :
       ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: currentItems.length,
        itemBuilder: (context, index) {
          final item = currentItems[index];
          final itemId = item['id'];
        
          final date = item['created_at'];
          final dateTime = DateTime.parse(date); 
          final onlyDate = DateFormat('yyyy-MM-dd').format(dateTime);

          return Card(
            elevation: 5,
            margin: EdgeInsets.symmetric(vertical: 6),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                
                    Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // First Row: name & quantity
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Text(
                              item['name'],
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                         Text(
                        'Total: ${NumberFormat("#,##0.00", "en_US").format(item['total_amount'])}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      
                      // Second Row: catname | deptname | price
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text('Qty: ${item['quantity'].toStringAsFixed(2)}',
                              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Center(
                              child: Text(
                                '',
                                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                               'Price: ${item['amount'].toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),

                       Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Text(
                              '${item['cashier_name'].toString()}',
                              style: TextStyle(fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),

                         Text(
                        item['created_at'],
                        style: TextStyle(fontSize: 13,),
                        overflow: TextOverflow.ellipsis,
                      ),
                        ],
                      ),
                    ],
                  ),



                  SizedBox(height: 2),
                
                  // Action buttons
                  Container(
                      padding: EdgeInsets.symmetric(vertical: 2),// Reduce top and bottom spacing
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // _actionButton('Add', Icons.add, Colors.green, () => _addquantity(context)),
                      //  Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      // _actionButton('Waste', Icons.delete_forever, Colors.orange, () => _waste(context)),
                      //  Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      _actionButton('Edit', Icons.edit, Colors.blue, () => _editdata(context, item)),
                       Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      _actionButton('Delete', Icons.delete, Colors.red, () => _deleteData(context, item)),
                    ],
                  ),
                  ),
                
                ],
              ),
            ),
          );
        },
      ),
      ),
        const SizedBox(height: 8),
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
              Text('Page $currentPage of ${(filteredData.length / itemsPerPage).ceil()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(width: 10),
              InkWell(
                onTap: (currentPage * itemsPerPage) < filteredData.length ? () => setState(() => currentPage++) : null,
                child: Container(
                  width: 80,
                  height: 30,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: (currentPage * itemsPerPage) < filteredData.length ? Colors.blue : Colors.grey,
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
  ); // scaf

}

// Reusable action button
Widget _actionButton(String label, IconData icon, Color color, VoidCallback onTap) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 2,),
    child: TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(fontSize: 12, color: color)),
      style: TextButton.styleFrom(minimumSize: Size(0, 36), padding: EdgeInsets.symmetric(horizontal: 8)),
    ),
  );
}




void _addData(BuildContext context) {
  TextEditingController name = TextEditingController();
  TextEditingController qty = TextEditingController();
  TextEditingController unitprice = TextEditingController();
  TextEditingController total_price = TextEditingController();
  TextEditingController dateController = TextEditingController(
  text: "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}",
);

 

  void _computeTotal() {
    final q = double.tryParse(qty.text) ?? 0;
    final p = double.tryParse(unitprice.text) ?? 0;
    final total = q * p;
    total_price.text = total.toStringAsFixed(2); 
  }



  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
              qty.addListener(() { setState(() => _computeTotal()); });
              unitprice.addListener(() { setState(() => _computeTotal());});
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _formField(
                    label: 'Item name*',
                    controller: name,
                  ),  
                  _numberformField(
                    label: 'Quantity*',
                    controller: qty,
                  ),      
                  _numberformField(
                    label: 'Unit Price*',
                    controller: unitprice,
                  ),      
                  _formFieldReadonly(
                    label: 'Total Amount',
                    controller: total_price,
                    readOnly: true,
                  ),   

                   TextField(
                    controller: dateController,
                    readOnly: true, // user cannot type, must pick date
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        dateController.text =
                            "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (name.text.trim().isEmpty ||
                  qty.text.trim().isEmpty ||
                  unitprice.text.trim().isEmpty) {
                 showError(context, 'Please fill in all required fields');
                  return;
                }
                  final get_name = name.text.trim();
                  final get_qty = qty.text.trim();
                  final get_unitprice = unitprice.text.trim();
                  final get_date = dateController.text;
                  print('aaaaaaaaaa getdate: $get_date');
                  final data = await ExpensesDb.save_expenses(
                    userId,
                    get_name,
                    get_qty,
                    get_unitprice,
                    get_date
                  );
                  if (data != null && data['message'] == 'success') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Saved!")),
                    );
                    await get_expenses();
                  } 

                  else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed")), );
                  }

                  Navigator.pop(context);
                },
                child: Text('Submit'),
              ),
            ],
          );
        },
      );
    },
  );
}


//=============================
// 🧩 Helper Widgets Below
//=============================

Widget _formField({
  required String label,
  required TextEditingController controller,
  TextInputType inputType = TextInputType.text,
  TextInputFormatter? formatter,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextField(
      controller: controller,
      keyboardType: inputType,
      inputFormatters: formatter != null ? [formatter] : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    ),
  );
}


Widget _numberformField({
  required String label,
  required TextEditingController controller,
  TextInputType inputType = const TextInputType.numberWithOptions(decimal: true),
  TextInputFormatter? formatter,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextField(
      controller: controller,
      keyboardType: inputType,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')), // ✅ only numbers + decimal
        if (formatter != null) formatter,
      ],
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    ),
  );
}

Widget _formFieldReadonly({
  required String label,
  required TextEditingController controller,
  TextInputType inputType = TextInputType.text,
   bool readOnly = false,
  TextInputFormatter? formatter,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: TextField(
      controller: controller,
      keyboardType: inputType,
      readOnly: readOnly,
      inputFormatters: formatter != null ? [formatter] : null,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    ),
  );
}




       void _editdata(BuildContext context,  Map<String, dynamic> item ) {
          TextEditingController name = TextEditingController(text: item['name']);
        TextEditingController qty = TextEditingController(
          text: (double.tryParse(item['quantity'].toString()) ?? 0.0).toString(),);
        TextEditingController unitprice = TextEditingController(
          text: (double.tryParse(item['amount'].toString()) ?? 0.0).toString(),);

          final date = item['created_at'];
          final dateTime = DateTime.parse(date); 
          final time_only = DateFormat('HH:mm:ss').format(dateTime);

          TextEditingController total_price = TextEditingController( text: (double.tryParse(item['total_amount'].toString()) ?? 0.0).toString(),);
          TextEditingController dateController = TextEditingController(
          text: date,
         );
        DateTime selectedDateTime = DateTime.now();
        DateTime selectedTime = DateTime.now();

  
        void _computeTotal() {
        final q = double.tryParse(qty.text) ?? 0;
        final p = double.tryParse(unitprice.text) ?? 0;
        final total = q * p;
        total_price.text = total.toStringAsFixed(2); 
      }


      showDialog(
      context: context,
      builder: (context) {
      dynamic? id = item['id'];
      return StatefulBuilder(
        builder: (context, setState) {
              qty.addListener(() { setState(() => _computeTotal()); });
              unitprice.addListener(() { setState(() => _computeTotal());});
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Edit Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _formField(
                    label: 'Item Name*',
                    controller: name,
                  ),  
                  _numberformField(
                    label: 'Quantity*',
                    controller: qty,
                  ),      
                  _numberformField(
                    label: 'Unit Price*',
                    controller: unitprice,
                  ),      
                  _formFieldReadonly(
                    label: 'Total Amount',
                    controller: total_price,
                    readOnly: true,
                  ),  
               TextField(
                  controller: dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Date & Time',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: dateTime,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );

                    if (pickedDate != null) {
                      selectedDateTime = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        dateTime.hour,
                        dateTime.minute,
                      );

                      dateController.text = selectedDateTime.toString().substring(0, 19);
                    }
                  },
                ),

                        ElevatedButton(
                          onPressed: () async {
                            final pickedTime = await showTimePicker(
                              context: context,
                              initialTime: TimeOfDay.fromDateTime(dateTime),
                            );

                            if (pickedTime != null) {
                              selectedDateTime = DateTime(
                                selectedDateTime.year,
                                selectedDateTime.month,
                                selectedDateTime.day,
                                pickedTime.hour,
                                pickedTime.minute,
                              );

                              dateController.text = selectedDateTime.toString().substring(0, 19);
                            }
                          },
                          child: const Text("Pick Time"),
                        ),

                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (name.text.trim().isEmpty ||
                  qty.text.trim().isEmpty ||
                  unitprice.text.trim().isEmpty) {
                  showError(context, 'Please fill in all required fields');
                  return;
                }
                  final get_id = id;
                  final get_name = name.text.trim();
                  final get_qty = qty.text.trim();
                  final get_unitprice = unitprice.text.trim();
                  final get_date = dateController.text;

                   final data = await ReportDb.update_expenses_report(
                    id,
                    get_name,
                    get_qty,
                    get_unitprice,
                    get_date
                  );

                    if (data != null && data['message'] == 'success') {
                        ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Saved!")), );
                          await get_expenses();
                    }else{
                        ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Failed")), );
                    }

                  Navigator.pop(context);
                },
                child: Text('Submit'),
              ),
            ],
          );
        },
      );
    },
  );


}



  void _deleteData(BuildContext contextm, Map<String,dynamic> item) {
    final id = item['id'];

        showDialog(
        context: context,
        builder: (_) => AlertDialog(
          content: Text('Are you sure you want to delete this Item?', style: TextStyle(color: Colors.red)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Cancel
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final success = await ExpensesDb.delete_expenses(id);
                Navigator.pop(context); 
                if (success) {
                await get_expenses(); // Refresh category list
                ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Delete Succesfully")),);
                 setState(() {  });
                }
              },
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
        );
    }


} // _TransactionState end