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

// local db
import 'package:my_app/helpers/menucat_db.dart';
import 'package:my_app/helpers/position_db.dart';

//other
import 'package:my_app/widget/global_functions.dart';

class PositionList extends StatefulWidget {
  const PositionList({super.key});

  @override
  _PositionListState createState() => _PositionListState();
}

class _PositionListState extends State<PositionList> {
  List<Map<String, dynamic>> positionlist = [];

  @override
  void initState() {
    super.initState();
    get_position();
  }

  Future<void> get_position() async {
    final data = await Position_DB.get_position();
    if (data.isNotEmpty) {
      setState(() {
        positionlist = data;
      });
    }
  }

  void _showAddTableDialog() {
    TextEditingController name = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(20),
        title: Text('Add Position', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
        content: TextField(
          controller: name,
          decoration: InputDecoration(
           labelText: 'Enter Position',
             prefixIcon: Icon(Icons.work_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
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
              final getname = name.text.trim();
              if (getname.isNotEmpty) {
                final data = await Position_DB.save_position(getname);
                 if (data != null && data['message'] == 'success'){
                  Navigator.pop(context);
                  await get_position();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Position added!")),
                  );
                }
                  else if (data != null && data['message'] == 'exist')
                    {
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Position Name Already Exist")),
                  );
              }
              }
            },
          ),
        ],
      ),
    );
  }

  void _showEditDialog(int id, String currentName) {
    TextEditingController name = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.all(20),
        title: Text('Edit Position', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
        content: TextField(
          controller: name,
          decoration: InputDecoration(
            labelText: 'Enter Position',
            prefixIcon: Icon(Icons.work_outline),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          ),
        ),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          ElevatedButton(
            child: Text('Update'),
            onPressed: () async {
              final newName = name.text.trim();
              if (newName.isNotEmpty) {
                final data = await Position_DB.edit_table(newName, id);
                if (data != null && data['message'] == 'success') {
                  Navigator.pop(context);
                   await get_position();
                  ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Position Name updated!")),
                  );
                }
                 else if (data != null && data['message'] == 'exist'){
                   await showError(context, 'Position Already Exist');
                }

                else{
                  ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Failed to Save!")),
                  );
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
        title: Text('Delete Table'),
        content: Text('Are you sure you want to delete this data?'),
        actions: [
          TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
          TextButton(
            child: Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () async {
              Navigator.pop(context);
              final data = await Position_DB.delete_table(id);
              if (data != null && data['message'] == 'success') {
                await get_position();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Data deleted.")),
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
    return Scaffold(
      backgroundColor: Colors.grey[300], 
      appBar: AppBar(
      title: const Text(
        'Staff Position',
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
        child: positionlist.isEmpty
            ? Center(child: Text("No Data available."))
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 80),
                itemCount: positionlist.length,
                itemBuilder: (context, index) {
                  final item = positionlist[index];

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
                      

                      _actionButton('Edit', Icons.edit, Colors.blue, () => _showEditDialog(item['id'], item['name'])),               
                      _actionButton('Delete', Icons.delete_forever, Colors.red, () => _confirmDelete(item['id'])),

                        ],
                      ),
                    ),
                  );
                },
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
