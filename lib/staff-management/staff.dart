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



//pages
import 'package:my_app/globals.dart';
import 'package:my_app/orders.dart';
import 'package:my_app/app_drawer.dart'; 
import 'package:my_app/constants.dart';
import 'package:my_app/widget/modals.dart';
import 'package:my_app/print/print_transaction.dart'; 

//database
import 'package:my_app/helpers/department_db.dart';
import 'package:my_app/helpers/menucat_db.dart';
import 'package:my_app/helpers/menu_db.dart';
import 'package:my_app/helpers/position_db.dart';
import 'package:my_app/helpers/staff_db.dart';


//other
import 'package:my_app/widget/global_functions.dart';

class StaffList extends StatefulWidget {
    const StaffList({super.key});

  @override
  _StaffListState createState() => _StaffListState();


}

class _StaffListState extends State<StaffList>{




List<Map<String, dynamic>> stafflist = [];
List<Map<String, dynamic>> positionlist = [];


String? selectedCategory;
String? catname;


final ImagePicker picker = ImagePicker();
XFile? imageFile;




@override
void initState(){
super.initState();


  get_position();
  get_staff();
}


Future<void> get_staff() async {
    final data = await StaffDb.get_staff();
    if (data.isNotEmpty) {
      setState(() {
        stafflist = data;
      });
    }
  }
  

 Future<void> get_position() async {
    final data = await Position_DB.get_position();
    if (data.isNotEmpty) {
      setState(() {
        positionlist = data;
      });
    }
  }






  @override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: Colors.grey[300], 
     appBar: AppBar(
      title: const Text(
        'Staff Members',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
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
    ),
    drawer: const AppDrawer(), // keep your drawer here
    floatingActionButton: FloatingActionButton(
       onPressed: () => _addstaff(context),
        backgroundColor: Colors.pink[300], // 🎨 Pink color
        child: Text('+',style: TextStyle(fontSize: 24,color: Colors.white,fontWeight: FontWeight.bold,),
        ),
      ),
    body: Padding(
      padding: EdgeInsets.all(12),
      child: ListView.builder(
         padding: const EdgeInsets.only(bottom: 80),
        itemCount: stafflist.length,
        itemBuilder: (context, index) {
          final item = stafflist[index];
          final itemId = item['id'];
          final position_name = positionlist.firstWhere(
            (position) => position['id'].toString() == item['position_id'].toString(),
            orElse: () => {'name': 'No Name'},
          )['name'];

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
                        '${item['fname'].toString().toUpperCase()} ${item['mname'].toString().toUpperCase()} ${item['lname'].toString().toUpperCase()}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                        ),

                          ),
                          Text(
                            'Rate: ${item['salary'].toStringAsFixed(0)}',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      
                      // Second Row: catname | deptname | price
                      Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              'Position: ${position_name}',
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
                              'Code: ${item['sec_id']}',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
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
                      _actionButton('Edit', Icons.edit, Colors.blue, () => _editstaff(context, item, position_name)),
                       Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      _actionButton('Delete', Icons.delete, Colors.red, () => _deletemenus(context, itemId)),
                      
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
  );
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




void _addstaff(BuildContext context) {
  TextEditingController fname = TextEditingController();
  TextEditingController mname = TextEditingController();
  TextEditingController lname = TextEditingController();
  TextEditingController secid = TextEditingController();
  TextEditingController salary = TextEditingController();
  String? selectedPosition = positionlist.first['id'].toString();

  showDialog(
    context: context,
    builder: (context) {
      
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: EdgeInsets.all(20),
            title: Text(
              'Add New Staff',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  _formSectionTitle('Personal Info'),
                  _buildFormField(fname, 'First Name', Icons.person),
                  _buildFormField(mname, 'Middle Name', Icons.person_outline),
                  _buildFormField(lname, 'Last Name', Icons.person_2_outlined),

                  SizedBox(height: 20),
                  _formSectionTitle('Work Details'),

                  DropdownButtonFormField<String>(
                    value: selectedPosition,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Position',
                      prefixIcon: Icon(Icons.work_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: positionlist.map<DropdownMenuItem<String>>((position) {
                      return DropdownMenuItem<String>(
                        value: position['id'].toString(),
                        child: Text(position['name']),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedPosition = newValue;
                      });
                    },
                  ),

                  SizedBox(height: 12),
                  _buildFormField(secid, 'Security Code', Icons.lock_outline),

                  SizedBox(height: 12),
                  TextFormField(
                    controller: salary,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Salary',
                      prefixIcon: Icon(Icons.monetization_on_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                if (fname.text.trim().isEmpty || 
                    mname.text.trim().isEmpty || 
                    lname.text.trim().isEmpty || 
                    secid.text.trim().isEmpty || 
                (selectedPosition == null || selectedPosition!.isEmpty)) {
                 showError(context, 'Please fill in all required fields');
                  return;
                }
                  final firstname = fname.text.trim();
                  final middlename = mname.text.trim();
                  final lastname = lname.text.trim();
                  final position = selectedPosition ?? '0';
                  final secCode = secid.text.trim();
                  final getSalary = double.tryParse(salary.text.trim()) ?? 0.0;

                  final data = await StaffDb.save_staffinfo(
                    firstname,
                    middlename,
                    lastname,
                    position,
                    secCode,
                    getSalary,
                  );

                  if (data != null && data['message'] == 'success') {
                    await get_staff();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Staff info saved!")),
                    );
                    setState(() {});
                  }
                  else {
                      ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed to save staff info")),
                    );
                    setState(() {});
                  }

                  Navigator.pop(context);
                },
                icon: Icon(Icons.save),
                label: Text('Submit'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}


Widget _buildFormField(TextEditingController controller, String label, IconData icon) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    ),
  );
}


Widget _formSectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 12),
    child: Text(
      title,
      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey),
    ),
  );
}



       void _editstaff(BuildContext context, Map<String, dynamic> staffItem, String position_name) {
            TextEditingController fname = TextEditingController(text: staffItem['fname']);
            TextEditingController mname = TextEditingController(text: staffItem['mname']);
            TextEditingController lname = TextEditingController(text: staffItem['lname']);
            TextEditingController secid = TextEditingController(text: staffItem['sec_id']);
            TextEditingController salary = TextEditingController(text: staffItem['salary'].toString());
            

        
        String? selectedPositionOld = staffItem['position_id'].toString();
       int id =  staffItem['id'];


    String? selectedPosition = (positionlist.any((i) => i['id'].toString() == selectedPositionOld) 
          ? selectedPositionOld : positionlist.first['id'].toString());
    showDialog(
    context: context,
    builder: (context) {

      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: EdgeInsets.all(20),
            title: Text(
              'Add New Staff',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  _formSectionTitle('Personal Info'),
                  _buildFormField(fname, 'First Name', Icons.person),
                  _buildFormField(mname, 'Middle Name', Icons.person_outline),
                  _buildFormField(lname, 'Last Name', Icons.person_2_outlined),

                  SizedBox(height: 20),
                  _formSectionTitle('Work Details'),

                  DropdownButtonFormField<String>(
                    value: selectedPosition,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Position',
                      prefixIcon: Icon(Icons.work_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: positionlist.map<DropdownMenuItem<String>>((position) {
                      return DropdownMenuItem<String>(
                        value: position['id'].toString(),
                        child: Text(position['name']),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedPosition = newValue;
                      });
                    },
                  ),

                  SizedBox(height: 12),
                  _buildFormField(secid, 'Security Code', Icons.lock_outline),

                  SizedBox(height: 12),
                  TextFormField(
                    controller: salary,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Salary',
                      prefixIcon: Icon(Icons.monetization_on_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                if (fname.text.trim().isEmpty || 
                    mname.text.trim().isEmpty || 
                    lname.text.trim().isEmpty || 
                    secid.text.trim().isEmpty || 
                (selectedPosition == null || selectedPosition!.isEmpty)) {
                 showError(context, 'Please fill in all required fields');
                  return;
                }
                  final firstname = fname.text.trim();
                  final middlename = mname.text.trim();
                  final lastname = lname.text.trim();
                  final position = selectedPosition ?? '0';
                  final secCode = secid.text.trim();
                  final getSalary = double.tryParse(salary.text.trim()) ?? 0.0;

                  final data = await StaffDb.edit_staffinfo(
                    id,
                    firstname,
                    middlename,
                    lastname,
                    position,
                    secCode,
                    getSalary,
                  );

                  if (data != null && data['message'] == 'success') {
                    await get_staff();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Staff info saved!")),
                    );
                    setState(() {});
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed to save staff info")),
                    );
                    setState(() {});
                  }

                  Navigator.pop(context);
                },
                icon: Icon(Icons.save),
                label: Text('Submit'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          );
        },
      );
    },
  );


                }



  void _deletemenus(BuildContext context, int itemId) {

        showDialog(
        context: context,
        builder: (_) => AlertDialog(
          content: Text('Are you sure you want to delete this data?', style: TextStyle(color: Colors.red)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Cancel
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final thisid = itemId;
                final success = await StaffDb.delete_staff(thisid);
                Navigator.pop(context); // Close dialog
                if (success) {
                await get_staff(); // Refresh category list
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


} 