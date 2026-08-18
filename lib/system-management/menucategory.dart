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
import 'package:my_app/helpers/menucat_db.dart';
import 'package:my_app/helpers/tables_db.dart';


//other
import 'package:my_app/widget/global_functions.dart';



class MenuCategory extends StatefulWidget {
  const MenuCategory({super.key});

  @override
  _MenuCategorytState createState() => _MenuCategorytState();
}

class _MenuCategorytState extends State<MenuCategory> {
  List<Map<String, dynamic>> menucat = [];
 

  @override
  void initState() {
    super.initState();
    getMenuCat();
  }

  Future<void> getMenuCat() async {
    final data = await MenuCatDb.getCategories();
    if (data.isNotEmpty) {
      setState(() {
         menucat = data;
      });
    }
  }

void _showAddTableDialog() {
  TextEditingController catnameController = TextEditingController();

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Add Menu Category', style: TextStyle(fontWeight: FontWeight.bold)),
      content: TextField(
        controller: catnameController,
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
            final name = catnameController.text.trim();
            if (name.isNotEmpty) {
              final data = await MenuCatDb.savemenu_category(name);
              if (data != null && data['message'] == 'success') {
                Navigator.of(context).pop();
                await getMenuCat();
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

void _showEditDialog(String currentName, int catID) {
  TextEditingController catnameController = TextEditingController(text: currentName);
   String? errorText;
  showDialog(
    context: context,
    builder: (_) => StatefulBuilder(
     builder: (context, setState) {
  
    
    
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Edit Category Name', style: TextStyle(fontWeight: FontWeight.bold)),
      content: TextField(
        controller: catnameController,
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
            final newName = catnameController.text.trim();
             if (newName.isEmpty) {
               setState(() => errorText = 'Department name is required');
              return;
              }
            final data = await MenuCatDb.editmenu_category(newName, catID);
            if (data != null && data['message'] == 'success') {
              Navigator.of(context).pop();
              await getMenuCat();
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
              final data = await MenuCatDb.delete_category(id);
              if (data != null && data['message'] == 'success') {
                await getMenuCat();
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
        'Menu Category',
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
      // floatingActionButton: FloatingActionButton(
      //   onPressed: _showAddTableDialog,
      //   backgroundColor: Colors.pink[300], // 🎨 Pink color
      //   child: Text('+',style: TextStyle(fontSize: 24,color: Colors.white,fontWeight: FontWeight.bold,),
      //   ),
      // ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: menucat.isEmpty
            ? Center(child: Text("No Menu Category available."))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: menucat.length,
                itemBuilder: (context, index) {
                  final item = menucat[index];
                    final getcatname = item['name'];
                    final catID = item['id'];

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
                      

                      // _actionButton('Edit', Icons.edit, Colors.blue, () => _showEditDialog(getcatname, catID)),               
                      // _actionButton('Delete', Icons.delete_forever, Colors.red, () => _confirmDelete(item['id'])),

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
