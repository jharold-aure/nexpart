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
import 'package:my_app/helpers/department_db.dart';
import 'package:my_app/helpers/rawcat_db.dart';
import 'package:my_app/helpers/raw_db.dart';
import 'package:my_app/helpers/system_settings_db.dart';

//other
import 'package:my_app/widget/global_functions.dart';


class RawList extends StatefulWidget {
    const RawList({super.key});

  @override
  _RawListState createState() => _RawListState();


}

class _RawListState extends State<RawList>{

List<Map<String, dynamic>> menucat = [];
List<Map<String, dynamic>> department = [];
List<Map<String, dynamic>> menu = [];
List<Map<String, dynamic>> localmenus = [];
String? selectedCategory;
String? catname;
bool isLoading = true;


TextEditingController searchController = TextEditingController();
  List<dynamic> filteredData = [];
  List<dynamic> currentItems = [];


final ImagePicker picker = ImagePicker();
XFile? imageFile;


File? imageFiles;           // temporary picked file
String? savedImagePath;    // saved file path after copy
bool isMenuActive = false; 
int? inv_check;



int currentPage = 1;
int itemsPerPage = 20;
int totalItems = 0;






@override
void initState(){
super.initState();
  getMenu();
  getMenuCat();
  // getMenuCatall();
  getDep();
  // getDepall();
  getSettings();
}



Future<void> pickPhoto(ImageSource source) async {
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: source);
  if (pickedFile == null) return;

  final appDir = await getApplicationDocumentsDirectory();
  final fileName = p.basename(pickedFile.path);
  final savedFile = await File(pickedFile.path).copy('${appDir.path}/$fileName');

  setState(() {
    imageFiles = File(pickedFile.path);      // original picked file (optional)
    savedImagePath = savedFile.path;        // saved path to use later or save in SQLite
  });
}


Future<void> getMenu() async {
   setState(() => isLoading = true);
  final result = await MenuDb.getMenus(currentPage, limit: itemsPerPage);
  final data = result['data'] as List<Map<String, dynamic>>;
// print('menu: $data');
    setState(() {
     totalItems = result['total'] as int;
      menu = data; // save the full list
      localmenus = menu.map((menus) => Map<String, dynamic>.from(menus)).toList();
      filteredData = List.from(localmenus);
    });

    print('count: $totalItems');
    setState(() => isLoading = false);
  //  localfilteredData = data.map((filteredData) => Map<String, dynamic>.from(filteredData)).toList();
}


  // void filterMenus(String query) {
  //   final lowerQuery = query.toLowerCase();
  //     setState(() {
  //       filteredData = localmenus.where((menu) {
  //         final matchesSearch = menu['name'].toString().toLowerCase().contains(lowerQuery);
  //         return matchesSearch;
  //       }).toList();
  //     });
  //   }



Future<void> getfilterMenusSearch(String? query) async {

  final data = await MenuDb.getMenusSearch(query);
  final menusList = List<Map<String, dynamic>>.from(data['menus'] ?? []);
  final totalCount = data['total'] ?? 0;




    setState(() {
      totalItems = int.tryParse(totalCount.toString()) ?? 0; // safe conversion
      menu = menusList;
      localmenus = List<Map<String, dynamic>>.from(menu);
      filteredData = List.from(localmenus) ?? [];
      currentPage = 1;

      if(menusList.isEmpty){
      itemsPerPage =  20;
      }else{
        itemsPerPage =  int.tryParse(totalCount.toString()) ?? 0;
      }
     
    });
  
}






Future<void> getMenuCat() async {
  final data = await MenuCatDb.getCategories();
  if (data.isNotEmpty) {
    setState(() {
      menucat = data; // save the full list
    });
  }
}

// Future<void> getMenuCatall() async {
//   final data = await MenuCatDb.getCategoriesall();
//   if (data.isNotEmpty) {
//     setState(() {
//       menucatall = data; // save the full list
//     });
//   }
// }





Future<void> getDep() async {
  final data = await Deptdb.getDepartment();
  if (data.isNotEmpty) {
    setState(() {
      department = data;
    });
  }
}
// Future<void> getDepall() async {
//   final data = await Deptdb.getDepartmentall();
//   if (data.isNotEmpty) {
//     setState(() {
//       departmentall = data;
//     });
//   }
// }

Future<void> getSettings() async {
  final data = await System_settings.get_settings();
  if (data.isNotEmpty) {
    setState(() {
      inv_check = int.tryParse(data['is_inv'].toString()) ?? 0;
      isMenuActive = inv_check == 1; // ✅ true if 1, false if 0
    });
    print('is_inv: $inv_check, isMenuActive: $isMenuActive');
  }
}


// Future<void> pickPhoto(ImageSource source) async {
//   final XFile? pickedFile = await picker.pickImage(source: source);
//   if (pickedFile != null) {
//     setState(() {
//       imageFile = pickedFile;
//     });
//   }
// }

Future<void> updatequantity(itemId, double getquantity) async {
    final index = currentItems.indexWhere((item) => item['id'] == itemId);
    double currentQty = double.tryParse(currentItems[index]['quantity'].toString()) ?? 0;
    setState(() {
        currentItems[index]['quantity'] = currentQty + getquantity;
    });
    print('$itemId, $getquantity, $currentQty');
      print('Updated Quantity: ${currentItems[index]['quantity']}');

  }


Future<void> updatewastequantity(itemId, double getquantity) async {
    final index = localmenus.indexWhere((item) => item['id'] == itemId);
    double currentQty = double.tryParse(localmenus[index]['quantity'].toString()) ?? 0;
    setState(() {
        localmenus[index]['quantity'] = currentQty - getquantity;
    });
    print('$itemId, $getquantity, $currentQty');
      print('Updated Quantity: ${localmenus[index]['quantity']}');

  }

void _showSnack(String msg, Color color) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(msg),
      backgroundColor: color,
    ),
  );
}

  // Future<void> updateMenuStatus(bool isActive) async {
  //      final db = await DBHelper.database(); 
  //       await db.update(
  //         'menu_settings', // Your table name
  //         {'is_active': isActive ? 1 : 0}, // Column and value
  //         where: 'id = ?', // Optional if you have a specific row
  //         whereArgs: [1], // ID of the row to update
  //       );
  //       print('Menu status updated: ${isActive ? "ON" : "OFF"}');
  //     }

// int currentPage = 1;
// final int itemsPerPage = 10;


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
    title: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      const Text(
        'Raw Materials',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),

      // if(globalUserData['role'].toString() == '1')
      Row(
        children: [
          const Text(
            'Off/On',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 4),
            Transform.scale(
              scale: 0.7,
              child: Switch(
                value: isMenuActive,
                onChanged: (value) async {
                  setState(() {
                    isMenuActive = value;
                  });
                  final data = await MenuDb.ismenu(isMenuActive);
                  if (data != null && data['message'] == 'success') {
                    await getMenu();
                    print('$isMenuActive');
                  }
                },
              ),
            ),
          ],
        ),
      ],
    ),
    elevation: 3,
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
  ),



    drawer: AppDrawer(),
    floatingActionButton: FloatingActionButton(
       onPressed: () => _addmenu(context),
        backgroundColor: Colors.pink[300], // 🎨 Pink color
        child: Text('+',style: TextStyle(fontSize: 24,color: Colors.white,fontWeight: FontWeight.bold,),
        ),
      ),
      
      body: LoadingOverlay(
      isLoading: isLoading,
      child:Padding(
      padding: EdgeInsets.all(12),
      child: isMenuActive
      ? Column(
      children:[ 
        //  Card (
        //     elevation: 3,
        //     margin: EdgeInsets.symmetric(vertical: 6),
        //     // padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        //     child: TextField(
        //       controller: searchController,
        //       onChanged: filterMenus,
        //       decoration: InputDecoration(
        //         hintText: 'Search menu...',
        //         prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
        //         filled: true,
        //         fillColor: Colors.grey[100],
        //         contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        //         border: OutlineInputBorder(
        //           borderRadius: BorderRadius.circular(8),
        //           borderSide: BorderSide.none,
        //         ),
        //       ),
        //     ),
        //   ),     

          Card(
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: TextField(
            controller: searchController,
            onSubmitted: getfilterMenusSearch,
            decoration: InputDecoration(
              hintText: 'Search....',
              // prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  color: Colors.grey[600],
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                     if (searchController.text.isEmpty) {

                      setState (() {               
                        currentPage = 1;
                        itemsPerPage = 20;
                        totalItems = 0;
                      });
                      await getMenu(); 
                    } else {
                      getfilterMenusSearch(searchController.text);
                    }               
                  },
                ),
            ),
          ),
        ),


        
      Expanded(
       child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: filteredData.length,
        itemBuilder: (context, index) {
          final item = filteredData[index];
          final itemId = item['id'];
          final catname = menucat.firstWhere(
            (cat) => cat['id'].toString() == item['category_id'].toString(),
            orElse: () => {'name': 'NO Name'},
          )['name'];

          final deptname = department.firstWhere(
            (dep) => dep['id'].toString() == item['department_id'].toString(),
            orElse: () => {'name': 'NO Name'},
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
                              "RW - ${item['name']}",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                           if (isMenuActive)
                          Text(
                            'Qty: ${item['quantity'].toStringAsFixed(2)} ${item['unit']}',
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
                              'Category: ${catname}',
                              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Center(
                              // child: Text(
                              //   '${deptname}',
                              //   style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                              //   overflow: TextOverflow.ellipsis,
                              // ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                // '₱${item['price'].toStringAsFixed(2)}',
                                 '${deptname}',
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
                  // Container(
                  //     padding: EdgeInsets.symmetric(vertical: 2),// Reduce top and bottom spacing
                  // child: Row(
                  //   mainAxisAlignment: MainAxisAlignment.end,
                  //   children: [
                  //       if (isMenuActive)
                  //     _actionButton('Add', Icons.add, Colors.green, () => _addquantity(context, itemId)),
                  //       if (isMenuActive)
                  //     _actionButton('Portion', Icons.call_split, Colors.grey, () => _addquantity(context, itemId)),
                  //      if (isMenuActive)
                  //      Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                  //       if (isMenuActive)
                  //     _actionButton('Waste', Icons.delete_forever, Colors.orange, () => _waste(context, itemId)),
                  //      if (isMenuActive)
                  //      Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                  //     _actionButton('Edit', Icons.edit, Colors.blue, () => _editmenus(context, item, catname)),
                  //      Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                  //     _actionButton('Delete', Icons.delete, Colors.red, () => _deletemenus(context, itemId)),
                      
                  //   ],
                  // ),
                  // ),

                  Padding(
                  padding: EdgeInsets.zero,// Reduce top and bottom spacing
                  child: Column(
                      children: [

                         Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                            if (isMenuActive)
                          _actionButton('Add', Icons.add, Colors.green, () => _addquantity(context, itemId)),
                            if (isMenuActive)
                          Text('|', style: TextStyle(fontWeight: FontWeight.bold)),    
                          _actionButton('Portion', Icons.call_split, Colors.grey, () => _portionqty(context, item)),
                          if (isMenuActive)
                          Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                            if (isMenuActive)
                          _actionButton('Waste', Icons.delete_forever, Colors.orange, () => _waste(context, itemId)),
                          
                        ],
                      ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [           
                            if (isMenuActive)
                            _actionButton('Edit', Icons.edit, Colors.blue, () => _editmenus(context, item, catname)),
                            Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                            _actionButton('Delete', Icons.delete, Colors.red, () => _deletemenus(context, itemId)),
                            
                          ],
                        ),
                        
                      ]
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
        // Row(
        //     mainAxisAlignment: MainAxisAlignment.center,
        //     children: [
        //       InkWell(
        //         onTap: currentPage > 1 ? () => setState(() => currentPage--) : null,
        //         child: Container(
        //           width: 80,
        //           height: 30,
        //           alignment: Alignment.center,
        //           decoration: BoxDecoration(
        //             color: currentPage > 1 ? Colors.blue : Colors.grey,
        //             borderRadius: BorderRadius.circular(6),
        //           ),
        //           child: const Text('Previous', style: TextStyle(fontSize: 10, color: Colors.white)),
        //         ),
        //       ),
        //       const SizedBox(width: 10),
        //       Text('Page $currentPage of ${(filteredData.length / itemsPerPage).ceil()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        //       const SizedBox(width: 10),
        //       InkWell(
        //         onTap: (currentPage * itemsPerPage) < filteredData.length ? () => setState(() => currentPage++) : null,
        //         child: Container(
        //           width: 80,
        //           height: 30,
        //           alignment: Alignment.center,
        //           decoration: BoxDecoration(
        //             color: (currentPage * itemsPerPage) < filteredData.length ? Colors.blue : Colors.grey,
        //             borderRadius: BorderRadius.circular(6),
        //           ),
        //           child: const Text('Next', style: TextStyle(fontSize: 10, color: Colors.white)),
        //         ),
        //       ),
        //     ],
        //   ),

           Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: currentPage > 1
                  ? () async {
                      setState(() => isLoading = true);
                      currentPage--;
                      await getMenu();
                      setState(() => isLoading = false);
                    }
                  : null,
              child: Container(
                width: 80,
                height: 35,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: currentPage > 1 ? Colors.blue : Colors.grey,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    if (currentPage > 1)
                      const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(1, 2)),
                  ],
                ),
                child: const Text('Previous',
                    style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Page $currentPage of ${(totalItems / itemsPerPage).ceil()}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(width: 12),
            InkWell(
              onTap: (currentPage * itemsPerPage) < totalItems
                  ? () async {
                      setState(() => isLoading = true);
                      currentPage++;
                      await getMenu();
                      setState(() => isLoading = false);
                    }
                  : null,
              child: Container(
                width: 80,
                height: 35,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (currentPage * itemsPerPage) < totalItems ? Colors.blue : Colors.grey,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    if ((currentPage * itemsPerPage) < totalItems)
                      const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(1, 2)),
                  ],
                ),
                child: const Text('Next',
                    style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),






        ],
      ) 
      : Center(
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.inventory_2_outlined,
                              size: 60, color: Colors.redAccent),
                          const SizedBox(height: 16),
                          const Text(
                            "Inventory is OFF",
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Please turn ON inventory to check current stocks.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    ),
  ),





  ),
  ); // scaf

}

// Reusable action button
// Widget _actionButton(String label, IconData icon, Color color, VoidCallback onTap) {
//   return Padding(
//     padding: EdgeInsets.symmetric(horizontal: 2,),
//     child: TextButton.icon(
//       onPressed: onTap,
//       icon: Icon(icon, size: 16, color: color),
//       label: Text(label, style: TextStyle(fontSize: 12, color: color)),
//       style: TextButton.styleFrom(minimumSize: Size(0, 36), padding: EdgeInsets.symmetric(horizontal: 8)),
//     ),
//   );
// }

Widget _actionButton(
  String label,
  IconData icon,
  Color color,
  VoidCallback onTap,
) {
  return Padding(
    padding: EdgeInsets.symmetric(horizontal: 2),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            SizedBox(width: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color,
              ),
            ),
          ],
        ),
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



void _addquantity(BuildContext context, itemId ) {
TextEditingController quantity = TextEditingController();
TextEditingController unitprice = TextEditingController();
TextEditingController total_price = TextEditingController();



  void _computeTotal() {
    final q = double.tryParse(quantity.text) ?? 0;
    final p = double.tryParse(unitprice.text) ?? 0;
    final total = q * p;
    total_price.text = total.toStringAsFixed(2); 
  }


showDialog(
  context: context,
  builder: (context) {

    return StatefulBuilder(
      builder: (context, setState) {
         quantity.addListener(() { setState(() => _computeTotal()); });
        unitprice.addListener(() { setState(() => _computeTotal());});

        return AlertDialog(
          actionsPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 3), 
          title: Text('Add Quantity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [     
            //   Text('Add Quantity',style: TextStyle(fontSize: 14,fontWeight:FontWeight.bold, color: Colors.blue)),
            //     TextField(
            //   keyboardType: TextInputType.numberWithOptions(decimal: true),
            //   controller: quantity,
            //   decoration: InputDecoration(hintText: 'Enter Quantity'),
            //    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$'),),],
            // ),    

           _numberformField(
            label: 'Quantity *',
            controller: quantity,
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

            // SizedBox(height: 10, width: 8),
          

          ],
          ),
          ),
          actions: [
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
            children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async{
              final double getquantity = double.tryParse(quantity.text.trim()) ?? 0.0;
              final double get_unitprice = double.tryParse(unitprice.text.trim()) ?? 0.0;
              final double get_totalprice= double.tryParse(total_price.text.trim()) ?? 0.0;
              final success = await MenuDb.addquantity(itemId, getquantity, get_unitprice,get_totalprice );
                 if (success){
                   ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(content: Text("Quantity Added Succesfully!"),
                   backgroundColor: Colors.green,),);
                    await updatequantity(itemId, getquantity);               
                 }

                 else{
                  ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Quantity Added Failed!"),
                  backgroundColor: Colors.red,),);
                  
                  setState(() {  });
                 }

                Navigator.pop(context);
              },
              child: Text('Submit'),
            ),
            ],
            ),
          ],
        );
      },
    );
  },
);

}



Future<void> _portionqty(BuildContext context, Map<String, dynamic>item) async{
  TextEditingController rawQty = TextEditingController();
  TextEditingController portionQty = TextEditingController();
  List<Map<String, dynamic>> datalist = [];
  String menu_name; 
  Color textcolor;
  Map<String, dynamic> datalist_get;
  int? menu_id;
  bool is_enable;
  final raw_name = item['name'];
  final itemId = item['id'];
  
  final data = await MenuDb.getItem(itemId);
    if(data['message'] == 'success'){
          datalist = data['data'];
          print('datalist: $datalist');
    }else{
      print('error');
    }

 if(datalist.isNotEmpty){
    if(datalist.length > 1){
      menu_name = '- This Raw Material is using by Multiple Item -';
      textcolor = Colors.red;
      is_enable = false;
    }else{
        datalist_get = datalist.first;
        menu_name = datalist_get['menu_name'];
        textcolor = Colors.grey;
        menu_id = datalist_get['menu_id'];
        is_enable = true;
    }
 }else{
      menu_name = '- Please add this Raw materials in your Inventory ingredient -';
      textcolor = Colors.red;
      is_enable = false;
 }
  


 

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            titlePadding: EdgeInsets.fromLTRB(20, 18, 20, 0),
            contentPadding: EdgeInsets.all(20),
            title: Row(
              children: [
                Icon(Icons.call_split, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'RW - ${raw_name}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),

            content: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  /// RAW QTY
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Raw Quantity',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  SizedBox(height: 6),

                  TextField(
                    controller: rawQty,
                    enabled: is_enable,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    decoration: InputDecoration(
                      hintText: 'Enter raw quantity',
                      prefixIcon: Icon(Icons.inventory_2_outlined),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  SizedBox(height: 16),


                   Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '$menu_name',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: textcolor
                      ),
                    ),
                  ),
                     SizedBox(height: 6),
                  /// PORTION QTY
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Portion Quantity',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  SizedBox(height: 6),

                  TextField(
                    controller: portionQty,
                    enabled: is_enable,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    decoration: InputDecoration(
                      hintText: 'Enter portion quantity',
                      prefixIcon: Icon(Icons.call_split),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),

              ElevatedButton.icon(
                onPressed: () async {
                      final get_rawQty = rawQty.text.trim();
                      final grt_portionQty = portionQty.text.trim();

                      double current_qty = double.tryParse(item['quantity'].toString() ?? '0') ?? 0.0;            
                      double num_rawQt = double.tryParse(get_rawQty) ?? 0.0;
                      double num_portionQty = double.tryParse(grt_portionQty) ?? 0.0;

                      double getquantity = current_qty - num_rawQt;


                      if(num_rawQt > current_qty){
                            Flushbar(
                            messageText: const Text(
                            'NOT ENOUGH STOCK', 
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                            margin: EdgeInsets.symmetric(horizontal: 80),
                            borderRadius: BorderRadius.circular(8),
                            flushbarPosition: FlushbarPosition.TOP,
                          ).show(context);
                      }else{

                        //  print('$menu_id, $num_rawQt, $num_portionQty, $current_qty,$getquantity');
                        //  return;
                             final data = await MenuDb.portionQty(itemId, menu_id, num_rawQt, num_portionQty, current_qty);
                             if (data['message'] == 'success'){
                                 ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Portion Success"),
                                  backgroundColor: Colors.green,),);
                                  await updatewastequantity(itemId, num_rawQt);      
                                  Navigator.pop(context);
                             }else{
                                Flushbar(
                                    messageText: const Text(
                                    'Portion Faled!', 
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white),
                                    ),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 2),
                                    margin: EdgeInsets.symmetric(horizontal: 80),
                                    borderRadius: BorderRadius.circular(8),
                                    flushbarPosition: FlushbarPosition.TOP,
                                  ).show(context);
                             }

                      }

                     
                },
                icon: Icon(Icons.check),
                label: Text('Done'),
              ),
            ],
          );
        },
      );
    },
  );
}


void _waste(BuildContext context, itemId ) {
TextEditingController quantity = TextEditingController();


showDialog(
  context: context,
  builder: (context) {

    return StatefulBuilder(
      builder: (context, setState) {
        return AlertDialog(
          actionsPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 3), 
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [     
              Text('Waste Stocks',style: TextStyle(fontSize: 14,fontWeight:FontWeight.bold, color: Colors.red)),
                TextField(
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              controller: quantity,
              decoration: InputDecoration(hintText: 'Enter Quantity'),
               inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$'),),],
            ),        
            // SizedBox(height: 10, width: 8),
          

          ],
          ),
          ),
          actions: [
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
            children: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async{
              final double getquantity = double.tryParse(quantity.text.trim()) ?? 0.0;
              final data = await MenuDb.wasteQuantity(itemId, getquantity);
                 if (data['message'] != null && data['message'] == 'success'){
                   ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(content: Text("Succesfully Waste Stocks!"),
                   backgroundColor: Colors.green,),);
                  await updatewastequantity(itemId, getquantity);               
                 }else if(data['message'] != null && data['message'] == 'error') {
                    ScaffoldMessenger.of(context).showSnackBar(
                   SnackBar(content: Text("Please Enter Valid Quantity"),
                   backgroundColor: Colors.red,),);
                 }

                 else{
                  ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Stock Waste Failed!"),
                  backgroundColor: Colors.red,),);
                  
                  setState(() {  });
                 }

                Navigator.pop(context);
              },
              child: Text('Submit'),
            ),
            ],
            ),
          ],
        );
      },
    );
  },
);

}

void _addmenu(BuildContext context) {
  TextEditingController menuname = TextEditingController();
  TextEditingController sellingprice = TextEditingController();
  TextEditingController acquicost = TextEditingController();
  TextEditingController reorderpoint = TextEditingController();
  TextEditingController servings = TextEditingController();

  String? selectedCategory = menucat.first['id'].toString();
  String? selectedDepartment = department.first['id'].toString();
  List<Map<String, String>> units = [
  {'code': 'pc', 'name': 'Piece'},
  {'code': 'kg', 'name': 'Kilogram'},
  {'code': 'g', 'name': 'Gram'},
  {'code': 'mg', 'name': 'Milligram'},
  {'code': 'l', 'name': 'Liter'},
  {'code': 'ml', 'name': 'Milliliter'},
  {'code': 'm', 'name': 'Meter'},
  {'code': 'cm', 'name': 'Centimeter'},
  {'code': 'mm', 'name': 'Millimeter'},
  {'code': 'in', 'name': 'Inch'},
  {'code': 'ft', 'name': 'Foot'},
  {'code': 'yd', 'name': 'Yard'},
  {'code': 'km', 'name': 'Kilometer'},
  {'code': 'box', 'name': 'Box'},
  {'code': 'pack', 'name': 'Pack'},
  {'code': 'set', 'name': 'Set'},
  {'code': 'doz', 'name': 'Dozen'},
  {'code': 'btl', 'name': 'Bottle'},
  {'code': 'can', 'name': 'Can'},
  {'code': 'bag', 'name': 'Bag'},
];

String? selectedUnit = units.first['code'].toString();

  File? imageFile;  // <-- Declare here, OUTSIDE StatefulBuilder, but INSIDE showDialog builder
  String? savedImagePath;  
  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> pickPhoto() async {
            final picker = ImagePicker();
            final pickedFile = await picker.pickImage(source: ImageSource.gallery);
            if (pickedFile == null) return;

            final previewFile = File(pickedFile.path);

        
            final appDir = await getApplicationDocumentsDirectory();
            final fileName = p.basename(pickedFile.path);
            final savedFile = await previewFile.copy('${appDir.path}/$fileName');
            // You can store savedFile.path if needed

              setState(() {
              imageFile = previewFile;  
              savedImagePath = savedFile.path;     // This will now persist and preview correctly
            });

          }

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Add Menu Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _formField(
                    label: 'Menu Name*',
                    controller: menuname,
                  ),
                  _dropdownField(
                    label: 'Category*',
                    value: selectedCategory,
                    items: menucat,
                    onChanged: (value) => setState(() => selectedCategory = value),
                  ),
                  _dropdownField(
                    label: 'Department*',
                    value: selectedDepartment,
                    items: department,
                    onChanged: (value) => setState(() => selectedDepartment = value),
                  ),
                   _dropdownFieldUnit(
                    label: 'Unit*',
                    value: selectedUnit,
                    items: units,
                    onChanged: (value) => setState(() => selectedUnit = value),
                  ),

                  // _formField(
                  //   label: 'Selling Price',
                  //   controller: sellingprice,
                  //   inputType: TextInputType.numberWithOptions(decimal: true),
                  //   formatter: FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                  // ),
                  // _formField(
                  //   label: 'Acquisition Cost',
                  //   controller: acquicost,
                  //   inputType: TextInputType.numberWithOptions(decimal: true),
                  //   formatter: FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                  // ),
                  // _formField(
                  //   label: 'Reorder Point',
                  //   controller: reorderpoint,
                  //   inputType: TextInputType.number,
                  //   formatter: FilteringTextInputFormatter.digitsOnly,
                  // ),
                  // _formField(
                  //   label: 'Servings',
                  //   controller: servings,
                  //   inputType: TextInputType.number,
                  //   formatter: FilteringTextInputFormatter.digitsOnly,
                  // ),
                  // SizedBox(height: 16),
                  // Align(
                  //   alignment: Alignment.centerLeft,
                  //   child: Text('Item Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                  // ),
                  // const SizedBox(height: 8),
                  // ElevatedButton.icon(
                  //   icon: Icon(Icons.photo_library_outlined),
                  //   label: Text('Choose Image'),
                  //   onPressed: pickPhoto,
                  //   style: ElevatedButton.styleFrom(
                  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  //   ),
                  // ),
                  // if (imageFile != null)
                  //   Padding(
                  //     padding: const EdgeInsets.only(top: 10),
                  //     child: ClipRRect(
                  //       borderRadius: BorderRadius.circular(10),
                  //       child: Image.file(
                  //         imageFile!,
                  //         width: 100,
                  //         height: 100,
                  //         fit: BoxFit.cover,
                  //       ),
                  //     ),
                  //   )
                  // else
                  //   Padding(
                  //     padding: const EdgeInsets.only(top: 8),
                  //     child: Text('No photo selected', style: TextStyle(color: Colors.grey)),
                  //   ),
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
                  if (menuname.text.trim().isEmpty || 
                (selectedCategory == null || selectedCategory!.isEmpty) || 
                (selectedDepartment == null || selectedDepartment!.isEmpty)) {
                 showError(context, 'Please fill in all required fields');
                  return;
                }
                  final name = menuname.text.trim();
                  final category = selectedCategory ?? '0';
                  final department = selectedDepartment ?? '0';
                  final price = double.tryParse(sellingprice.text.trim()) ?? 0.0;
                  final cost = double.tryParse(acquicost.text.trim()) ?? 0.0;
                  final reorder = int.tryParse(reorderpoint.text.trim()) ?? 1;
                  final serve = int.tryParse(servings.text.trim()) ?? 1;
                

                  final data = await MenuDb.savemenu(
                    name,
                    category,
                    department,
                    price,
                    cost,
                    reorder,
                    serve,
                    savedImagePath,
                    selectedUnit,
                  );

                  if (data != null && data['message'] == 'success') {
                    await getMenu();
                    await getMenuCat();
                 
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Item Saved!")),
                    );
                  } 
                  
                  else if(data != null && data['message'] == 'exist'){
                     showError(context, 'Item Exist');
                    return;
                  }
                  else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Item Save Failed")), );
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

      Widget _dropdownField({
        required String label,
        required String? value,
        required List<dynamic> items,
        required Function(String?) onChanged,
      }) {
        final safeValue = (items.any((i) => i['id'].toString() == value) 
       ? value : items.first['id'].toString());

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: DropdownButtonFormField<String>(
            value: safeValue,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
            ),
            items: items.map<DropdownMenuItem<String>>((item) {
              return DropdownMenuItem<String>(
                value: item['id'].toString(),
                child: Text(item['name'] ?? "No Name",overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        );
      }


      Widget _dropdownFieldUnit({
        required String label,
        required String? value,
        required List<dynamic> items,
        required Function(String?) onChanged,
      }) {
        final safeValue = (items.any((i) => i['code'].toString() == value) 
       ? value : items.first['code'].toString());

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: DropdownButtonFormField<String>(
            value: safeValue,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: label,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
            ),
            items: items.map<DropdownMenuItem<String>>((item) {
              return DropdownMenuItem<String>(
                value: item['code'].toString(),
                child: Text(item['name'] ?? "No Name",overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        );
      }



       void _editmenus(BuildContext context, Map<String, dynamic> menuItem, String catname) {
          TextEditingController menuname = TextEditingController(text: menuItem['name']);
          TextEditingController sellingprice = TextEditingController(text: menuItem['price'].toString());
          TextEditingController acquicost = TextEditingController(text: menuItem['food_cost'].toString());
          TextEditingController reorderpoint = TextEditingController(text: menuItem['reorder_point'].toString());
          TextEditingController servings = TextEditingController(text: menuItem['servings'].toString());
          
           List<Map<String, String>> units = [
            {'code': 'pc', 'name': 'Piece'},
            {'code': 'kg', 'name': 'Kilogram'},
            {'code': 'g', 'name': 'Gram'},
            {'code': 'mg', 'name': 'Milligram'},
            {'code': 'l', 'name': 'Liter'},
            {'code': 'ml', 'name': 'Milliliter'},
            {'code': 'm', 'name': 'Meter'},
            {'code': 'cm', 'name': 'Centimeter'},
            {'code': 'mm', 'name': 'Millimeter'},
            {'code': 'in', 'name': 'Inch'},
            {'code': 'ft', 'name': 'Foot'},
            {'code': 'yd', 'name': 'Yard'},
            {'code': 'km', 'name': 'Kilometer'},
            {'code': 'box', 'name': 'Box'},
            {'code': 'pack', 'name': 'Pack'},
            {'code': 'set', 'name': 'Set'},
            {'code': 'doz', 'name': 'Dozen'},
            {'code': 'btl', 'name': 'Bottle'},
            {'code': 'can', 'name': 'Can'},
            {'code': 'bag', 'name': 'Bag'},
          ];

    




      showDialog(
      context: context,
      builder: (context) {
      String? selectedCategoryOld =  menuItem['category_id'];
      String? selectedCategory = (menucat.any((i) => i['id'].toString() == selectedCategoryOld) 
      ? selectedCategoryOld : menucat.first['id'].toString());

       
      String? selectedDepartmentOld  = menuItem['department_id'];
      String? selectedDepartment = (department.any((i) => i['id'].toString() == selectedDepartmentOld) 
      ? selectedDepartmentOld : department.first['id'].toString());

      String? selectedUnitOld =  menuItem['unit'];
      String? selectedUnit = (units.any((i) => i['code'].toString() == selectedUnitOld) 
      ? selectedUnitOld : units.first['code'].toString());



        dynamic? id = menuItem['id'];

        File? imageFile;  // <-- Declare here, OUTSIDE StatefulBuilder, but INSIDE showDialog builder
        String? savedImagePath;  

      return StatefulBuilder(
        builder: (context, setState) {
            Future<void> pickPhoto() async {
            final picker = ImagePicker();
            final pickedFile = await picker.pickImage(source: ImageSource.gallery);
            if (pickedFile == null) return;

            final previewFile = File(pickedFile.path);

          
            final appDir = await getApplicationDocumentsDirectory();
            final fileName = p.basename(pickedFile.path);
            final savedFile = await previewFile.copy('${appDir.path}/$fileName');
            // You can store savedFile.path if needed

              setState(() {
              imageFile = previewFile;  
              savedImagePath = savedFile.path;     // This will now persist and preview correctly
            });

          }
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Edit Menu Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Menu Name
                  _formField(
                    label: 'Menu Name*',
                    controller: menuname,
                  ),

                  // Category Dropdown
                  _dropdownField(
                    label: 'Category*',
                    value: selectedCategory,
                    items: menucat,
                    onChanged: (value) => setState(() => selectedCategory = value),
                  ),

                  // Department Dropdown
                  _dropdownField(
                    label: 'Department*',
                    value: selectedDepartment,
                    items: department,
                    onChanged: (value) => setState(() => selectedDepartment = value),
                  ),

                   _dropdownFieldUnit(
                    label: 'Unit*',
                    value: selectedUnit,
                    items: units,
                    onChanged: (value) => setState(() => selectedUnit = value),
                  ),


                  // Selling Price
                  // _formField(
                  //   label: 'Selling Price',
                  //   controller: sellingprice,
                  //   inputType: TextInputType.numberWithOptions(decimal: true),
                  //   formatter: FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                  // ),

                  // Acquisition Cost
                  // _formField(
                  //   label: 'Acquisition Cost',
                  //   controller: acquicost,
                  //   inputType: TextInputType.numberWithOptions(decimal: true),
                  //   formatter: FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$')),
                  // ),

                  // Reorder Point
                  // _formField(
                  //   label: 'Reorder Point',
                  //   controller: reorderpoint,
                  //   inputType: TextInputType.number,
                  //   formatter: FilteringTextInputFormatter.digitsOnly,
                  // ),

                  // Servings
                  // _formField(
                  //   label: 'Servings',
                  //   controller: servings,
                  //   inputType: TextInputType.number,
                  //   formatter: FilteringTextInputFormatter.digitsOnly,
                  // ),

                  // Photo Picker
                  // SizedBox(height: 16),
                  // Align(
                  //   alignment: Alignment.centerLeft,
                  //   child: Text('Item Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                  // ),
                  // const SizedBox(height: 8),
                  // ElevatedButton.icon(
                  //   icon: Icon(Icons.photo_library_outlined),
                  //   label: Text('Choose Image'),
                  //   onPressed: () => pickPhoto(),
                  //   style: ElevatedButton.styleFrom(
                  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  //   ),
                  // ),
                  // if (imageFile != null)
                  //   Padding(
                  //     padding: const EdgeInsets.only(top: 10),
                  //     child: ClipRRect(
                  //       borderRadius: BorderRadius.circular(10),
                  //       child: Image.file(
                  //         File(imageFile!.path),
                  //         width: 100,
                  //         height: 100,
                  //         fit: BoxFit.cover,
                  //       ),
                  //     ),
                  //   )
                  // else
                  //   Padding(
                  //     padding: const EdgeInsets.only(top: 8),
                  //     child: Text('No photo selected', style: TextStyle(color: Colors.grey)),
                  //   ),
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
                   if (menuname.text.trim().isEmpty || 
                  (selectedCategory == null || selectedCategory!.isEmpty) || 
                  (selectedDepartment == null || selectedDepartment!.isEmpty)) {
                    showError(context, 'Please fill in all required fields');
                    return;
                  }
                  final name = menuname.text.trim();
                  final category = selectedCategory ?? '0';
                  final department = selectedDepartment ?? '0';
                  final price = double.tryParse(sellingprice.text.trim()) ?? 0.0;
                  final cost = double.tryParse(acquicost.text.trim()) ?? 0.0;
                  final reorder = int.tryParse(reorderpoint.text.trim()) ?? 1;
                  final serve = int.tryParse(servings.text.trim()) ?? 1;
                  final imageBytes = imageFile != null ? await imageFile!.readAsBytes() : null;

                  final data = await MenuDb.editmenu(
                    id,
                    name,
                    category,
                    department,
                    price,
                    cost,
                    reorder,
                    serve,
                    savedImagePath,
                    selectedUnit,
                  );

                  if (data != null && data['message'] == 'success') {
                    await getMenu();
                    await getMenuCat();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Menu Saved!")),
                    );
                  } 
                   else if(data != null && data['message'] == 'exist') {
                    showError(context, 'Menu name Already Exist'); 
                    return;
                    }
            
                  else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Menu Save Failed")),
                    );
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



  void _deletemenus(BuildContext context, int itemId) {

        showDialog(
        context: context,
        builder: (_) => AlertDialog(
          content: Text('Are you sure you want to delete this Menu?', style: TextStyle(color: Colors.red)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), // Cancel
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final menusId = itemId;
                final success = await MenuDb.delete_menus(menusId);
                Navigator.pop(context); // Close dialog
                if (success) {
                await getMenu(); // Refresh category list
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