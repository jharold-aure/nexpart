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


import 'package:my_app/helpers/menucat_db.dart';
import 'package:my_app/helpers/department_db.dart';

class Department extends StatefulWidget {
    const Department({super.key});

  @override
  _DepartmenttState createState() => _DepartmenttState();


}

class _DepartmenttState extends State<Department>{

List<Map<String, dynamic>> department = [];


@override
void initState(){
super.initState();
  getDep();

}



Future<void> getDep() async {
  final data = await Deptdb.getDepartment();
  if (data.isNotEmpty) {
    setState(() {
      department = data; // save the full list
    });
  }
}


    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Row(
            mainAxisSize: MainAxisSize.min, 
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
            Expanded (child: Text('Department')),
        
        
           SizedBox( 
            child: ElevatedButton(
            onPressed: () { 
              _showSimpleModal(context);     
            },
            style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            minimumSize: Size(30, 35),  
            shape: RoundedRectangleBorder( borderRadius: BorderRadius.circular(8), )
            ),
            child: Text('+ ADD', style: TextStyle(fontSize: 12, color: Colors.white)),
            ),
            ),

           ],
        ),
        ),
      drawer: AppDrawer(),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Header Row
            Row(
            mainAxisSize: MainAxisSize.min, 
            mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Expanded(flex: 6, child: Text('Name', style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(flex: 5,  child: Center(child: Text('Action', style: TextStyle(fontWeight: FontWeight.bold)))),
              ],
            ),
            Divider(),

            // Menu Rows
            Expanded(
              child: ListView.builder(
                itemCount: department.length,
                itemBuilder: (context, index) {
                  final item = department[index];
                  return Column(
                    children: [
                      Row(
                     mainAxisSize: MainAxisSize.min, 
                     mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Menu Name
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item['name'], style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),                  
                              ],
                            ),
                          ),
                          // Action Buttons
                         Expanded(
                                flex: 5,
                                 child: Center(
                                child: Wrap(
                                    spacing: 8,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                        TextEditingController catname = TextEditingController(text: item['name']);

                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                          content: TextField(controller: catname,),
                                          actions: [
                                            TextButton(
                                            onPressed: () async {
                                              final getcatname = catname.text.trim();
                                              final catID = item['id'];
                                              if (catname.text.isNotEmpty) {
                                                 final success = await Deptdb.edit_department(getcatname, catID);
                                                  if (success){
                                                  await  getDep();
                                                   ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text("Department Name Edited!")),);
                                                   setState(() {  });
                                                  }                        
                                              }
                                               Navigator.pop(context);
                                              },
                                              child: Text('Ok')
                                            ), ], ),); },
                                        child: Text('Edit |', style: TextStyle(fontSize: 10, color: Colors.blue)),
                                       ),


                                      // DELETE BUTTON
                                      GestureDetector(
                                        onTap: () {
                                          showDialog(
                                            context: context,
                                            builder: (_) => AlertDialog(
                                              title: Text('Confirm Delete'),
                                              content: Text('Are you sure you want to delete this category?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context), // Cancel
                                                  child: Text('Cancel'),
                                                ),
                                                TextButton(
                                                  onPressed: () async {
                                                    final catID = item['id'];
                                                    final success = await Deptdb.delete_department(catID);
                                                    Navigator.pop(context); // Close dialog
                                                    if (success) {
                                                      await getDep(); // Refresh category list
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                    SnackBar(content: Text("Delete Succesfully")),);
                                                    }
                                                  },
                                                  child: Text('Delete', style: TextStyle(color: Colors.red)),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        child: Text('Delete', style: TextStyle(fontSize: 10, color: Colors.red)),
                                      ),

                                    ],
                                ),
                                ),
                         ),

                        ],
                      ),
                      Divider(),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

// _TransactionState end



void _showSimpleModal(BuildContext context) {
  TextEditingController getname = TextEditingController();

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('Enter Name'),
        content: TextField(
          controller: getname,
          decoration: InputDecoration(hintText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
             final name = getname.text.trim();
           if (name.isNotEmpty) {
            final success = await Deptdb.save_department(name);
            if (success) {
                await  getDep();

              ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Department Saved!")),);
             setState(() {  });
              } else {
                print('Failed to save Department.');
              }
            }
              // print('Name: ${name.text}');
              Navigator.pop(context);
            },
            child: Text('Submit'),
          ),
        ],
      );
    },
  );
}
} 