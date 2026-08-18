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
import 'package:my_app/helpers/users_db.dart';

//other
import 'package:my_app/widget/global_functions.dart';



class UserList extends StatefulWidget {
    const UserList({super.key});

  @override
  _UserListState createState() => _UserListState();


}

class _UserListState extends State<UserList>{


List<Map<String, dynamic>> userlist = [];
List<Map<String, dynamic>> positionlist = [];
String? selectedCategory;
String? catname;

TextEditingController searchController = TextEditingController();
List<Map<String, dynamic>> localdata = [];
List<dynamic> filteredData = [];
List<dynamic> currentItems = [];


@override
void initState(){
super.initState();
  get_position();
  get_user();
}


Future<void> get_user() async {
    final data = await User_db.get_users();
    if (data.isNotEmpty) {
      setState(() {
        userlist = data;
        localdata = data.map((users) => Map<String, dynamic>.from(users)).toList();

      });
    }
    filteredData = List.from(userlist);
  }
  

  void filterMenus(String query) {
    final lowerQuery = query.toLowerCase();
      setState(() {
        filteredData = localdata.where((userlist) {
          final matchesSearch = userlist['name'].toString().toLowerCase().contains(lowerQuery);
          return matchesSearch;
        }).toList();
      });
    }



 Future<void> get_position() async {
    final data = await Position_DB.get_position();
    if (data.isNotEmpty) {
      setState(() {
        positionlist = data;
      });
    }
  }


String getRoleName(String roleId) {
switch (roleId) {
    case '1':
    return 'Admin';
    case '2':
    return 'Cashier';
    case '3':
    return 'Inventory';
    default:
    return 'Unknown';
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
      title: const Text(
        'User Account',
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
    //    onPressed: () => _adduser(context),
    //     backgroundColor: Colors.pink[300], // 🎨 Pink color
    //     child: Text('+',style: TextStyle(fontSize: 24,color: Colors.white,fontWeight: FontWeight.bold,),
    //     ),
    //   ),
    body: Padding(
      padding: EdgeInsets.all(12),
      child: Column( 
      children: [
          Card (
            elevation: 3,
            margin: EdgeInsets.symmetric(vertical: 6),
            // padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: TextField(
              controller: searchController,
              onChanged: filterMenus,
              decoration: InputDecoration(
                hintText: 'Search ...',
                prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ), 
      
      Expanded(
      child: ListView.builder(
         padding: const EdgeInsets.only(bottom: 20),
        itemCount: currentItems.length,
        itemBuilder: (context, index) {
          final item = currentItems[index];
          final itemId = item['id'];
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
                        '${item['name'].toString().toUpperCase()}',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                        ),

                          ),
                          Text(
                            '',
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
                              'Username: ${item['username']}',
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
                                'Role: ${getRoleName(item['role'].toString())}',
                                style: TextStyle(fontSize: 13),
                                ),
                            ),
                            ),
                
                        ],
                      ),
                    ],
                  ),



                  SizedBox(height: 2),
                
                //   Action buttons
                  Container(
                      padding: EdgeInsets.symmetric(vertical: 2),// Reduce top and bottom spacing
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _actionButton('Edit', Icons.edit, Colors.blue, () => _edituser(context, item)),
                      //  Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      // _actionButton('Delete', Icons.delete, Colors.red, () => _deleteuser(context, itemId)),
                      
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











void _adduser(BuildContext context)  {
            TextEditingController name = TextEditingController();
            TextEditingController username = TextEditingController();
            TextEditingController password = TextEditingController();
             TextEditingController confirmpassword = TextEditingController();
            

        Map<String, String> roleNames = {
        '1': 'Admin',
        '2': 'Cashier',
        '3': 'Inventory',
        };

        List<String> rolelist = ['1', '2', '3'];

            showDialog(
            context: context,
            builder: (context) {
            String? selectedRole;

      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: EdgeInsets.all(20),
            title: Text(
              'Add User',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  _formSectionTitle('Personal Info'),
                  _buildFormField(name, 'Name', Icons.person),
                  _buildFormField(username, 'User Name', Icons.person_outline),

                      DropdownButtonFormField<String>(
                    value: selectedRole,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Role',
                      prefixIcon: Icon(Icons.work_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: rolelist.map<DropdownMenuItem<String>>((role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(roleNames[role] ?? role),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedRole = newValue;
                      });
                    },
                  ),
           

                  SizedBox(height: 20),
                  _formSectionTitle('Security'),

                  SizedBox(height: 12),
                  _buildFormFieldpassword(password, 'Password', Icons.lock_outline),
                  _buildFormFieldpassword(confirmpassword, 'Confirm Password', Icons.lock_outline), 
            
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
                  if (name.text.trim().isEmpty || 
                      username.text.trim().isEmpty || 
                      password.text.trim().isEmpty || 
                      (selectedRole == null || selectedRole!.isEmpty)) {
                      showError(context, 'Please fill in all required fields');
                      return;
                    }
                    final getname = name.text.trim();
                    final getusername = username.text.trim();
                    final  getrole  = selectedRole ?? '0';
                    final getpassword = password.text.trim();
                    final getconfirmpassword = confirmpassword.text.trim();
                    if(getpassword != getconfirmpassword){
                   await showError(context, 'Password do not match!');
                    return;
                  }
                  else if(getpassword.length < 8 || getconfirmpassword.length < 8){
                     await showError(context, 'Password must be atleast 8 characters');
                      return;
                  }
                
                 else
                 { 
                    final data = await User_db.save_user(
                    getname.toString(),
                    getusername.toString(),
                    getrole.toString(),
                    getpassword.toString(),
                  );

                  if (data != null && data['message'] == 'success') {
                    await get_user();
                      ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("User info saved!")),
                    );
                    setState(() {});
                  } 
                   else if (data != null && data['message'] == 'exist') {
                    await showError(context, 'Username Already Exists');
                    return;
                  } 
                  else {
                      ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed to save User info")),
                    );
                    setState(() {});
                  }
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

Widget _buildFormFieldpassword(TextEditingController controller, String label, IconData icon) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      controller: controller,
       obscureText: true,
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



       void _edituser(BuildContext context, Map<String, dynamic> item) {
            TextEditingController name = TextEditingController(text: item['name']);
            TextEditingController username = TextEditingController(text: item['username']);
            TextEditingController password = TextEditingController();
             TextEditingController confirmpassword = TextEditingController();
            

            Map<String, String> roleNames = {
                    '1': 'Admin',
                    '2': 'Cashier',
                    '3': 'Inventory',
                    };
            
              List<String> rolelist = ['1', '2', '3'];

            showDialog(
            context: context,
            builder: (context) {
            String? selectedRole = item['role'].toString();
            int id =  item['id'];
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: EdgeInsets.all(20),
            title: Text(
              'Edit User',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                    _formSectionTitle('Personal Info'),
                  _buildFormField(name, 'Name', Icons.person),
                  _buildFormField(username, 'User Name', Icons.person_outline),


                  
                      DropdownButtonFormField<String>(
                    value: selectedRole,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Role',
                      prefixIcon: Icon(Icons.work_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: rolelist.map<DropdownMenuItem<String>>((role) {
                      return DropdownMenuItem<String>(
                        value: role,
                        child: Text(roleNames[role] ?? role),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedRole = newValue;
                      });
                    },
                  ),
           

                  SizedBox(height: 20),
                  _formSectionTitle('Security'),

            
                  SizedBox(height: 12),
                  _buildFormFieldpassword(password, 'Password', Icons.lock_outline),
                  _buildFormFieldpassword(confirmpassword, 'Confirm Password', Icons.lock_outline), 
              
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
                      if (name.text.trim().isEmpty || 
                      username.text.trim().isEmpty || 
                      (selectedRole == null || selectedRole!.isEmpty)) {
                      showError(context, 'Please fill in all required fields');
                      return;
                    }
                   final getname = name.text.trim();
                    final getusername = username.text.trim();
                    final  getrole  = selectedRole ?? '0';
                    final getpassword = password.text.trim();
                    final getconfirmpassword = confirmpassword.text.trim();

                    if(getpassword != getconfirmpassword){
                       Flushbar(
                        messageText: const Text(
                        'Password do not match!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 2),
                        margin: EdgeInsets.symmetric(horizontal: 80),
                        borderRadius: BorderRadius.circular(8),
                        flushbarPosition: FlushbarPosition.TOP,
                        ).show(context);
                      return;
                     }
                                    
               
                    final data = await User_db.edit_user(
                    id,
                    getname.toString(),
                    getusername.toString(),
                    getrole.toString(),
                    getpassword.toString(),
                  );

                  if (data != null && data['message'] == 'success') {
                    await get_user();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("User info saved!")),
                    );
                    setState(() {});
                  } 

                   else if (data != null && data['message'] == 'exist') {
                    await showError(context, 'Username Already Exists');
                    return;
                  } 
                  else if (data != null && data['message'] == 'admin') {
                    await showError(context, 'Admin username cannot be changed');
                    return;
                  } 
                  else if (data != null && data['message'] == 'role') {
                    await showError(context, 'Admin role cannot be changed');
                    return;
                  } 
                  
                  
                  
                  else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed to save User info")),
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



  void _deleteuser(BuildContext context, int itemId) {

        showDialog(
        context: context,
        builder: (_) => AlertDialog(
          content: Text('Are you sure you want to delete this User?', style: TextStyle(color: Colors.red)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Cancel
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final success = await User_db.delete_user(itemId);
                Navigator.pop(context); // Close dialog
                if (success) {
                await get_user();
                ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("User Deleted")),);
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