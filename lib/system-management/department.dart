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

class Department extends StatefulWidget {
  const Department({super.key});

  @override
  _DepartmenttState createState() => _DepartmenttState();
}

class _DepartmenttState extends State<Department> {
  List<Map<String, dynamic>> department = [];

  @override
  void initState() {
    super.initState();
    getDep();
  }

  Future<void> getDep() async {
    final data = await Deptdb.getDepartment();
    if (data.isNotEmpty) {
      setState(() {
         department = data;
      });
    }
  }

  void _showAddTableDialog() {
    TextEditingController deptname = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Add Department', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: deptname,
          decoration: InputDecoration(
            labelText: 'Department Name',
            prefixIcon: Icon(Icons.apartment),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
               contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        actions: [
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text('Submit'),
            onPressed: () async {
              final name = deptname.text.trim();
              if (name.isNotEmpty) {
                final data = await Deptdb.save_department(name);
                 if (data != null && data['message'] == 'success'){
                  Navigator.pop(context);
                  await getDep();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Deparment added!")),
                  );
                }
                  else if (data != null && data['message'] == 'exist') {
                 await showError(context, 'Name Already Exist'); 
              }
              }
            },
          ),
        ],
      ),
    );
  }

  void _showEditDialog(String getdeptname, int deptID) {
    TextEditingController deptname = TextEditingController(text: getdeptname);
  String? errorText;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
     builder: (context, setState) {
      
      
      return AlertDialog(
         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Name', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: deptname,
          decoration: InputDecoration(
            labelText: 'Department Name',
            prefixIcon: Icon(Icons.apartment),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              errorText: errorText, 
          ),
        ),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          ElevatedButton(
            child: Text('Update'),
            onPressed: () async {
              final getname = deptname.text.trim();
               if (getname.isEmpty) {
               setState(() => errorText = 'Category name is required');
              return;
              }


              if (getname.isNotEmpty) {
                final data = await Deptdb.edit_department(getname, deptID);
                if (data != null && data['message'] == 'success') {
                  Navigator.pop(context);
                   await getDep();
                  ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Name updated!")),
                  );
                }

                 else if (data != null && data['message'] == 'exist'){
                     await showError(context, 'Name Already Exist'); 
                }
              }
            },
          ),
        ],
       );// end of AlertDialog
      }, // end of builder state
    ), // end of Statefulbuilder
      
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Delete Department',  style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete this Department?'),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          TextButton(
            child: Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              final data = await Deptdb.delete_department(id);
              if (data != null && data['message'] == 'success') {
                await getDep();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Table deleted.")),
                );
              }
            },
          ),
        ],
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
      title: const Text(
        'Department',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      leading: Builder(
        builder: (context) => InkWell(
          onTap: () {
            Scaffold.of(context).openDrawer(); // ✅ opens the drawer
          },
          child: const Icon(Icons.menu),
        ),
      ),
       backgroundColor: Colors.blue, // 👈 change this color
    foregroundColor: Colors.white, // text & icon color
    ),
    drawer: const AppDrawer(), // keep your drawer here
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTableDialog,
        backgroundColor: Colors.pink[300], // 🎨 Pink color
        child: Text('+',style: TextStyle(fontSize: 24,color: Colors.white,fontWeight: FontWeight.bold,),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: department.isEmpty
            ? Center(child: Text("No Menu Category available."))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: department.length,
                itemBuilder: (context, index) {
                  final item = department[index];
                    final getdeptname = item['name'];
                    final deptID = item['id'];

                  return Card(
                    elevation: 5,
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(
                        item['name'],
                        style: TextStyle(fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Wrap(
                        spacing: 10,
                        children: [
                      

                      _actionButton('Edit', Icons.edit, Colors.blue, () => _showEditDialog(getdeptname, deptID)),               
                      _actionButton('Delete', Icons.delete_forever, Colors.red, () => _confirmDelete(item['id'])),

                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    ),
    );
  }
}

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
