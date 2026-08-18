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

// local database
import 'package:my_app/helpers/expenses_cat_db.dart';
import 'package:my_app/helpers/tables_db.dart';


//other
import 'package:my_app/widget/global_functions.dart';



class ExpensesCategory extends StatefulWidget {
  const ExpensesCategory({super.key});

  @override
  _ExpensesCategoryState createState() => _ExpensesCategoryState();
}

class _ExpensesCategoryState extends State<ExpensesCategory> {
  List<Map<String, dynamic>> isdata = [];
 

  @override
  void initState() {
    super.initState();
    getExpCat();
  }

  Future<void> getExpCat() async {
    final data = await ExpensesCatDb.getCateogries();
    if (data.isNotEmpty) {
      setState(() {
         isdata = data;
      });
    }
  }

void _showAddTableDialog() {
  TextEditingController nameController = TextEditingController();

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Add Expenses Category', style: TextStyle(fontWeight: FontWeight.bold)),
      content: TextField(
        controller: nameController,
        decoration: InputDecoration(
          labelText: 'Category Name',
          prefixIcon: Icon(Icons.category),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: Text('Submit'),
          onPressed: () async {
            final name = nameController.text.trim();
            if (name.isNotEmpty) {
              final data = await ExpensesCatDb.save_category(name);
              if (data != null && data['message'] == 'success') {
                Navigator.of(context).pop();
                await getExpCat();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Category added!")),
                );
              } else if (data != null && data['message'] == 'exist') {
                await showError(context, 'Category already exists');
              }
            }
            
          },
        ),
      ],
    ), // end of alertdialog



  );
}

void _showEditDialog(String currentName, int id) {
  TextEditingController nameController = TextEditingController(text: currentName);
   String? errorText;
  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
     builder: (context, setState) {
  
    
    
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Edit Category Name', style: TextStyle(fontWeight: FontWeight.bold)),
      content: TextField(
        controller: nameController,
        decoration: InputDecoration(
          labelText: 'Category Name',
          prefixIcon: Icon(Icons.category),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          errorText: errorText, 
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final newName = nameController.text.trim();
             if (newName.isEmpty) {
               setState(() => errorText = 'name is required');
              return;
              }
            final data = await ExpensesCatDb.edit_category(newName, id);
            if (data != null && data['message'] == 'success') {
              Navigator.of(context).pop();
              await getExpCat();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Category updated!")),
              );
            } else if (data != null && data['message'] == 'exist') {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Name already exists!")),
              );
            }
          },
          child: Text('Update'),
        ),
      ],
    );   // end of AlertDialog
    }, // end of builder state
  ), // end of Statefulbuilder

  );
}




  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Delete Category', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete this data?'),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          TextButton(
            child: Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              final data = await ExpensesCatDb.delete_category(id);
              if (data != null && data['message'] == 'success') {
                await getExpCat();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Category deleted.")),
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
        'Expenses Category',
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
        child: isdata.isEmpty
            ? Center(child: Text("No Menu Category available."))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: isdata.length,
                itemBuilder: (context, index) {
                  final item = isdata[index];
                    final getname = item['name'];
                    final id = item['id'];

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
                      

                      _actionButton('Edit', Icons.edit, Colors.blue, () => _showEditDialog(getname, id)),               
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
