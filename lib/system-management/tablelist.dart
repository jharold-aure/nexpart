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


// other 
import 'package:my_app/widget/global_functions.dart';


class TablesList extends StatefulWidget {
  const TablesList({super.key});

  @override
  _TablesListState createState() => _TablesListState();
}

class _TablesListState extends State<TablesList> {
  List<Map<String, dynamic>> tablelist = [];

  @override
  void initState() {
    super.initState();
    get_table();
  }

  Future<void> get_table() async {
    final data = await Tables_DB.get_table();
    if (data.isNotEmpty) {
      setState(() {
        tablelist = data;
      });
    }
  }

  void _showAddTableDialog() {
    TextEditingController tablename = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
         title: Text('Add Table', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: tablename,
          decoration: InputDecoration(
             labelText: 'Table Name',
            prefixIcon: Icon(Icons.table_rows),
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
              final name = tablename.text.trim();
              if (name.isNotEmpty) {
                final data = await Tables_DB.save_table(name);
                 if (data != null && data['message'] == 'success'){
                  Navigator.pop(context);
                  await get_table();
                  ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(content: Text("Table added!")),
                  );
                }
                  else if (data != null && data['message'] == 'exist')
                    {
                  await showError(context, 'Table Already Exist'); 
              }
              }
            },
          ),
        ],
      ),
    );
  }

  void _showEditDialog(int id, String currentName) {
    TextEditingController tablename = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
         title: Text('Edit Table', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: tablename,
          decoration: InputDecoration(
            labelText: 'Table Name',
            prefixIcon: Icon(Icons.table_rows),
             border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          ElevatedButton(
            child: Text('Update'),
            onPressed: () async {
              final newName = tablename.text.trim();
              if (newName.isNotEmpty) {
                final data = await Tables_DB.edit_table(newName, id);
                if (data != null && data['message'] == 'success') {
                  Navigator.pop(context);
                   await get_table();
                  ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Table updated!")),
                  );
                }

                 else if (data != null && data['message'] == 'exist'){
                  await showError(context, 'Table Already Exist'); 
                }
              }
            },
          ),
        ],
      ),
    );
  }

  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Delete Table',  style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete this table?'),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          TextButton(
            child: Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              final data = await Tables_DB.delete_table(id);
              if (data != null && data['message'] == 'success') {
                await get_table();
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



Future <void> _clientlist() async{
    final data = await Tables_DB.getclientlsit();
     if(data['message'] == 'success'){
      final message = 'Data Saved to Local';
      final color = Colors.green;
        _notification(message, color);
        await get_table();
      }else{
        final message = 'Something Went Wrong, Check internet and Try Again Later';
        final color = Colors.red;
        _notification(message, color);
    }
}


void _notification(String message, Color color){
    ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: color, // Make the snackbar green
      behavior: SnackBarBehavior.floating, // optional, nicer UI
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
        'Client/Specialist List',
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
     actions:[
          IconButton(
          icon: const Icon(Icons.download, color: Colors.white),
          onPressed:() async{
            await _clientlist();
          }
        ),
        ],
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
        child: tablelist.isEmpty
            ? Center(child: Text("No Client/Specialist available."))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: tablelist.length,
                itemBuilder: (context, index) {
                  final item = tablelist[index];

                  return Card(
                    elevation: 5,
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(
                        item['name'],
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Wrap(
                        spacing: 10,
                        children: [
                      

                      // _actionButton('Edit', Icons.edit, Colors.blue, () => _showEditDialog(item['id'], item['name'])),               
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
