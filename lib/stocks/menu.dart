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
import 'package:dropdown_search/dropdown_search.dart';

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
import 'package:my_app/helpers/menucat_db.dart';
import 'package:my_app/helpers/menu_db.dart';
import 'package:my_app/helpers/system_settings_db.dart';

//other
import 'package:my_app/widget/global_functions.dart';


class MenuList extends StatefulWidget {
    const MenuList({super.key});

  @override
  _MenuListState createState() => _MenuListState();


}

class _MenuListState extends State<MenuList>{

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


List<Map<String, dynamic>> ismenu = [];
String? selectedIngredient;
final TextEditingController qtyController = TextEditingController(text: "0");
List<Map<String, dynamic>> ingredients = [];
List<Map<String, dynamic>> rows = [];   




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
  final dataraw = result['raw'] as List<Map<String, dynamic>>;
// print('menu: $data');
    setState(() {
     totalItems = result['total'] as int;
      menu = data; // save the full list
      ismenu = dataraw;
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


Future <void> _menulist() async{
  setState(() => isLoading = true);
    final data = await MenuDb.get_api_function();
     if(data['message'] == 'success'){
      setState(() => isLoading = false);
      final message = 'Data Saved to Local';
      final color = Colors.green;
        _notification(message, color);
        await getMenu();
      }else{
         setState(() => isLoading = false);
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
        'Item',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),

      if(globalUserData['role'].toString() == '1')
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
      actions:[
              IconButton(
              icon: const Icon(Icons.download, color: Colors.white),
              onPressed:() async{
                await _menulist();
              }
            ),
        ],
  ),



    drawer: AppDrawer(),
    // floatingActionButton: FloatingActionButton(
    //    onPressed: () => _addmenu(context),
    //     backgroundColor: Colors.pink[300], // 🎨 Pink color
    //     child: Text('+',style: TextStyle(fontSize: 24,color: Colors.white,fontWeight: FontWeight.bold,),
    //     ),
    //   ),
      
      body: LoadingOverlay(
      isLoading: isLoading,
      child:Padding(
      padding: EdgeInsets.all(12),
      child: Column(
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
          final is_sync = item['is_sync'];
          final catname = menucat.firstWhere(
            (cat) => cat['cloud_id'].toString() == item['category_id'].toString(),
            orElse: () => {'name': 'NO Name'},
          )['name'];

          final deptname = department.firstWhere(
            (dep) => dep['id'].toString() == item['department_id'].toString(),
            orElse: () => {'name': 'NO Name'},
          )['name'];

          return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: is_sync == 1 ? Colors.green : Colors.red,
                ),
              ),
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
                           if (isMenuActive)
                          Text(
                            // 'Qty: ${item['quantity'].toStringAsFixed(2)}',
                             'Qty: ${NumberFormat('#,##0.00').format(double.tryParse(item['quantity'].toStringAsFixed(2)))}',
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
                                '₱${NumberFormat('#,##0.00').format(double.tryParse(item['price'].toStringAsFixed(2)))}',
                                //  '${deptname}',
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
                        if (isMenuActive)
                      _actionButton('Add', Icons.add, Colors.green, () => _addquantity(context, itemId, item['name'])),
                       if (isMenuActive)
                       Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                        if (isMenuActive)
                      _actionButton('Waste', Icons.delete_forever, Colors.orange, () => _waste(context, itemId)),
                      //  if (isMenuActive)
                       Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      _actionButton('Upload Photo', Icons.edit, Colors.blue, () => _editmenus(context, item, catname)),
                      //  Text('|', style: TextStyle(fontWeight: FontWeight.bold)),
                      // _actionButton('Delete', Icons.delete, Colors.red, () => _deletemenus(context, itemId)),
                      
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
      // : Center(
      //             child: Card(
      //               shape: RoundedRectangleBorder(
      //                 borderRadius: BorderRadius.circular(16),
      //               ),
      //               elevation: 4,
      //               margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      //               child: Padding(
      //                 padding: const EdgeInsets.all(24.0),
      //                 child: Column(
      //                   mainAxisSize: MainAxisSize.min,
      //                   children: [
      //                     const Icon(Icons.inventory_2_outlined,
      //                         size: 60, color: Colors.redAccent),
      //                     const SizedBox(height: 16),
      //                     const Text(
      //                       "Inventory is OFF",
      //                       style: TextStyle(
      //                           fontSize: 20,
      //                           fontWeight: FontWeight.bold,
      //                           color: Colors.black87),
      //                     ),
      //                     const SizedBox(height: 8),
      //                     const Text(
      //                       "Please turn ON inventory to check current stocks.",
      //                       textAlign: TextAlign.center,
      //                       style: TextStyle(fontSize: 16, color: Colors.black54),
      //                     ),
      //                   ],
      //                 ),
      //               ),
      //             ),
      //           ),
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



void _addquantity(BuildContext context, itemId, String menu_name) async {
  final data = await MenuDb.getIngredients_stocks(itemId);

  Map<int, TextEditingController> controllers = {};
  TextEditingController orderQtyController = TextEditingController();
  double orderQty = 0;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),

            /// 🔥 HEADER (SMALLER)
            titlePadding: EdgeInsets.zero,
            title: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.pink.shade50,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Text(
                menu_name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            /// 🔥 CONTENT
            content: SizedBox(
              width: 320, // 👈 smaller dialog
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// ORDER QTY (COMPACT)
                    Text("Qty",
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4),

                    TextField(
                      controller: orderQtyController,
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                           inputFormatters: [
                              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                            ],
                      style: TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true, // 👈 important
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        filled: true,
                        fillColor: Colors.grey[100],
                        prefixIcon: Icon(Icons.shopping_cart_outlined, size: 18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        hintText: "Qty",
                      ),
                      onChanged: (val) {
                        setState(() {
                          orderQty = double.tryParse(val) ?? 0;

                          for (var item in data) {
                            final id = item['inventory_id'];
                            controllers.putIfAbsent(
                                id, () => TextEditingController());

                            double required =
                                (item['quantity'] ?? 0).toDouble();
                            double autoValue = orderQty * required;

                            controllers[id]!.text =
                                autoValue.toStringAsFixed(2);
                          }
                        });
                      },
                    ),

                    SizedBox(height: 12),

                    /// HEADER ROW (SMALLER TEXT)
                    // Row(
                    //   children: [
                    //     Expanded(
                    //         child: Text("Deduct",
                    //             style: TextStyle(
                    //                 fontSize: 12,
                    //                 fontWeight: FontWeight.bold))),
                    //     Expanded(
                    //         child: Text("Stock",
                    //             style: TextStyle(
                    //                 fontSize: 12,
                    //                 fontWeight: FontWeight.bold))),
                    //     Expanded(
                    //         child: Text("Ingredient",
                    //             style: TextStyle(
                    //                 fontSize: 12,
                    //                 fontWeight: FontWeight.bold))),
                    //   ],
                    // ),

                    SizedBox(height: 4),

                    /// INGREDIENT LIST (TIGHT)
                    ...data.map((item) {
                      final id = item['inventory_id'];
                      double current =
                          (item['current_quantity'] ?? 0).toDouble();

                      controllers.putIfAbsent(
                          id, () => TextEditingController());

                      return Container(
                        margin: EdgeInsets.symmetric(vertical: 3), // 👈 tighter
                        padding: EdgeInsets.symmetric(
                            horizontal: 6, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [

                            /// DEDUCT FIELD (SMALL)
                            Expanded(
                              child: TextField(
                                controller: controllers[id],
                                keyboardType:
                                    TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                                    ],
                                style: TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 6),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  hintText: "0.00",
                                ),
                              ),
                            ),

                            SizedBox(width: 6),

                            /// STOCK
                            Expanded(
                              child: Text(
                                current.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ),

                            SizedBox(width: 6),

                            /// NAME
                            Expanded(
                              child: Text(
                                item['raw_name'] ?? '',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis, // 👈 prevent overflow
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),

            /// ACTIONS (COMPACT)
            actionsPadding:
                EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel", style: TextStyle(fontSize: 12)),
              ),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  padding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () async {
                  bool hasError = false;

                  for (var item in data) {
                    final id = item['inventory_id'];
                    double current =
                        (item['current_quantity'] ?? 0).toDouble();
                    double deduct =
                        double.tryParse(controllers[id]!.text) ?? 0;

                    if ((current - deduct) < 0) {
                      hasError = true;
                      break;
                    }
                  }

                  if (hasError) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text("Not enough stock"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  List<Map<String, dynamic>> results = [];

                  for (var item in data) {
                    final id = item['inventory_id'];
                    double current =
                        (item['current_quantity'] ?? 0).toDouble();
                    double deduct =
                        double.tryParse(controllers[id]!.text) ?? 0;

                    results.add({
                      'id': id,
                      'current': current,
                      'deduct': deduct,
                      'newStock': current - deduct,
                    });
                  }

                  final res =
                      await MenuDb.updateStock(itemId, orderQty, results);

                  if (res['message'] == 'success') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Updated"),
                        backgroundColor: Colors.green,
                      ),
                    );
                    Navigator.pop(context);
                    await getMenu();
                  }
                },
                child: Text("Submit", style: TextStyle(fontSize: 12)),
              ),
            ],
          );
        },
      );
    },
  );
}

// void _addquantity(BuildContext context, itemId ) async {
// TextEditingController quantity = TextEditingController();
// final data = await MenuDb.getIngredients_stocks(menuItem['id']);

// showDialog(
//   context: context,
//   builder: (context) {

//     return StatefulBuilder(
//       builder: (context, setState) {
//         return AlertDialog(
//           actionsPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 3), 
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [     
//               Text('Add Quantity',style: TextStyle(fontSize: 14,fontWeight:FontWeight.bold, color: Colors.blue)),
//                 TextField(
//               keyboardType: TextInputType.numberWithOptions(decimal: true),
//               controller: quantity,
//               decoration: InputDecoration(hintText: 'Enter Quantity'),
//                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}$'),),],
//             ),        
//             // SizedBox(height: 10, width: 8),
          

//           ],
//           ),
//           ),
//           actions: [
//             Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.end,
//               mainAxisSize: MainAxisSize.min,
//             children: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Cancel'),
//             ),
//             TextButton(
//               onPressed: () async{
//               final double getquantity = double.tryParse(quantity.text.trim()) ?? 0.0;
//               final success = await MenuDb.addquantity(itemId, getquantity);
//                  if (success){
//                    ScaffoldMessenger.of(context).showSnackBar(
//                    SnackBar(content: Text("Quantity Added Succesfully!"),
//                    backgroundColor: Colors.green,),);
//                   await updatequantity(itemId, getquantity);               
//                  }

//                  else{
//                   ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text("Quantity Added Failed!"),
//                   backgroundColor: Colors.red,),);
                  
//                   setState(() {  });
//                  }

//                 Navigator.pop(context);
//               },
//               child: Text('Submit'),
//             ),
//             ],
//             ),
//           ],
//         );
//       },
//     );
//   },
// );

// }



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

  String? selectedCategory = menucat.first['cloud_id'].toString();
  String? selectedDepartment = department.first['id'].toString();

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
            title: Text('Add Item', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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



                      // Ingredient dropdown

        //   Row(
        //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //   children: [
        //     const Text(
        //       "Ingredients",
        //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        //     ),
        //     IconButton(
        //       icon: const Icon(Icons.add_circle, color: Colors.green),
        //       onPressed: () {
        //         setState(() {
        //           rows.add({
        //             'selectedId': null,
        //             'controller': TextEditingController(text: "1"),
        //           });
        //         });
        //       },
        //     ),
        //   ],
        // ),

        // const SizedBox(height: 8),

        // ...rows.asMap().entries.map((entry) {
        //   final index = entry.key;
        //   final row = entry.value;

        //   return Padding(
        //     padding: const EdgeInsets.symmetric(vertical: 4),
        //     child: Row(
        //       children: [
              
        //       Expanded(
        //           child: DropdownSearch<String>(
        //             selectedItem: row['selectedName'], // store name instead of id

        //             items: (String filter, LoadProps? props) {
        //               if (filter.isNotEmpty) {
        //                 return ismenu
        //                     .where((item) =>
        //                         item['name'].toLowerCase().contains(filter.toLowerCase()))
        //                     .map((item) => item['name'].toString())
        //                     .toList();
        //               }
        //               return ismenu.map((item) => item['name'].toString()).toList();
        //             },

        //             popupProps: PopupProps.menu(
        //               showSearchBox: true,
        //               itemBuilder: (context, item, isSelected, isDisabled) {
        //                 return ListTile(
        //                   title: Text(
        //                     item,
        //                     overflow: TextOverflow.ellipsis,
        //                     maxLines: 1,
        //                   ),
        //                 );
        //               },
        //             ),

        //             dropdownBuilder: (context, selectedItem) {
        //               if (selectedItem == null) {
        //                 return const Text("Select Item");
        //               }
        //               return Text(
        //                 selectedItem,
        //                 overflow: TextOverflow.ellipsis,
        //                 maxLines: 1,
        //               );
        //             },

        //             onChanged: (value) {
        //               setState(() {
        //                 row['selectedName'] = value;
        //                 // also update id manually for saving in DB
        //                 row['selectedId'] = ismenu
        //                     .firstWhere((m) => m['name'] == value)['id']
        //                     .toString();
        //               });
        //             },
        //           ),
        //         ),


        //         const SizedBox(width: 8),

        //         // Qty field
        //       SizedBox(
        //           width: 40,
        //           child: TextField(
        //             controller: row['controller'],
        //             keyboardType: TextInputType.number,
        //             textAlign: TextAlign.center,
        //             decoration: const InputDecoration(
        //               border: UnderlineInputBorder(),
        //             ),
        //           ),
        //         ),
        //         const SizedBox(width: 8),

        //         // Inline remove button
        //       InkWell(
        //               onTap: rows.length > 1
        //                   ? () {
        //                       setState(() {
        //                         final removed = rows.removeAt(index);
        //                         final controller = removed['controller'];
        //                         if (controller != null &&
        //                             controller is TextEditingController) {
        //                           controller.dispose();
        //                         }
        //                       });
        //                     }
        //                   : null,
        //               child: const Padding(
        //                 padding: EdgeInsets.all(6.0), // makes tap area bigger
        //                 child: Icon(
        //                   Icons.remove_circle,
        //                   color: Colors.red,
        //                 ),
        //               ),
        //             ),
        //       ],
        //     ),
        //   );
        // }).toList(),


        // Ingredient dropdown end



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


                  List<Map<String, dynamic>> selectedRows = rows
                  .where((row) => row['selectedId'] != null) // only rows with selection
                  .map((row) => {
                        'id': row['selectedId'],
                        'quantity': double.tryParse(row['controller']?.text ?? '0') ?? 0,
                      })
                  .toList();


                

                  final data = await MenuDb.savemenu(
                    name,
                    category,
                    department,
                    price,
                    cost,
                    reorder,
                    serve,
                    savedImagePath,
                    selectedRows,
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



       void _editmenus(BuildContext context, Map<String, dynamic> menuItem, String catname) async {
          TextEditingController menuname = TextEditingController(text: menuItem['name']);
          TextEditingController sellingprice = TextEditingController(text: menuItem['price'].toString());
          TextEditingController acquicost = TextEditingController(text: menuItem['food_cost'].toString());
          TextEditingController reorderpoint = TextEditingController(text: menuItem['reorder_point'].toString());
          TextEditingController servings = TextEditingController(text: menuItem['servings'].toString());
         
          final uniqueMenu = ismenu.toSet().toList(); // optional if duplicates exist
          List<Map<String, dynamic>> rowsedit = [];
          final data = await MenuDb.getIngredients(menuItem['id']);

          for (var ingredient in data) {
          rowsedit.add({
            'selectedId': ingredient['inventory_id'].toString(), // selected menu id
            'controller': TextEditingController(text: ingredient['quantity'].toString()), // quantity
          });
        }

          if (rowsedit.isEmpty) {
            rowsedit.add({
              'selectedId': null,
              'controller': TextEditingController(text: "1"),
            });
          }



      showDialog(
      context: context,
      builder: (context) {
      String? selectedCategoryOld =  menuItem['category_id'];
      String? selectedCategory = (menucat.any((i) => i['id'].toString() == selectedCategoryOld) 
      ? selectedCategoryOld : menucat.first['id'].toString());

       
      String? selectedDepartmentOld  = menuItem['department_id'];
      String? selectedDepartment = (department.any((i) => i['id'].toString() == selectedDepartmentOld) 
      ? selectedDepartmentOld : department.first['id'].toString());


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
            title: Text('Upload Photo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // // Menu Name
                  // _formField(
                  //   label: 'Menu Name*',
                  //   controller: menuname,
                  // ),

                  // // Category Dropdown
                  // _dropdownField(
                  //   label: 'Category*',
                  //   value: selectedCategory,
                  //   items: menucat,
                  //   onChanged: (value) => setState(() => selectedCategory = value),
                  // ),

                  // // Department Dropdown
                  // _dropdownField(
                  //   label: 'Department*',
                  //   value: selectedDepartment,
                  //   items: department,
                  //   onChanged: (value) => setState(() => selectedDepartment = value),
                  // ),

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
                  SizedBox(height: 16),
                  // Align(
                  //   alignment: Alignment.centerLeft,
                  //   child: Text('Item Photo', style: TextStyle(fontWeight: FontWeight.w600)),
                  // ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    icon: Icon(Icons.photo_library_outlined),
                    label: Text('Choose Image'),
                    onPressed: () => pickPhoto(),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  if (imageFile != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          File(imageFile!.path),
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                        ),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('No photo selected', style: TextStyle(color: Colors.grey)),
                    ),



                  // Ingredient dropdown
              // Row(
              //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
              //     children: [
              //       const Text(
              //         "Item",
              //         style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              //       ),
              //       IconButton(
              //         icon: const Icon(Icons.add_circle, color: Colors.green),
              //         onPressed: () {
              //           setState(() {
              //             rowsedit.add({
              //               'selectedId': null,
              //               'controller': TextEditingController(text: "1"),
              //             });
              //           });
              //         },
              //       ),
              //     ],
              //   ),


              // ...rowsedit.asMap().entries.map((entry) {
              //     final index = entry.key;
              //     final row = entry.value;

              //     // Ensure selectedId exists in ismenu
              //     String? dropdownValue = row['selectedId'];
              //    if (!ismenu.any((item) => item['id'].toString() == dropdownValue)) {
              //     dropdownValue = null;
              //   }

              //     return Padding(
              //       padding: const EdgeInsets.symmetric(vertical: 4),
              //       child: Row(
              //         children: [
              //           // Dropdown
              //     Expanded(
              //         child: DropdownSearch<String>(
              //           // Display the current name from the saved ID
              //           selectedItem: (() {
              //             final savedId = row['selectedId'];
              //             if (savedId == null) return null;

              //             // Find the menu item by ID safely
              //             final matchedItem = ismenu.firstWhere(
              //               (e) => e['id'].toString() == savedId.toString(),
              //               orElse: () => {}, // empty map instead of null
              //             );

              //             return matchedItem.isNotEmpty ? matchedItem['name'] : null;
              //           })(),

              //           // Searchable items
              //           items: (String filter, LoadProps? props) {
              //             var filtered = ismenu;
              //             if (filter.isNotEmpty) {
              //               filtered = ismenu
              //                   .where((e) => e['name'].toLowerCase().contains(filter.toLowerCase()))
              //                   .toList();
              //             }
              //             return filtered.map((e) => e['name'].toString()).toList();
              //           },

              //           onChanged: (selectedName) {
              //             setState(() {
              //               row['selectedName'] = selectedName;

              //               // Update ID based on selected name
              //               final matchedItem = ismenu.firstWhere(
              //                 (e) => e['name'] == selectedName,
              //                 orElse: () => {},
              //               );
              //               if (matchedItem.isNotEmpty) {
              //                 row['selectedId'] = matchedItem['id'].toString();
              //               }
              //             });
              //           },

              //           popupProps: PopupProps.menu(
              //             showSearchBox: true,
              //           ),

              //           dropdownBuilder: (context, selectedName) {
              //             if (selectedName == null) return const Text("Select menu");
              //             return Text(
              //               selectedName,
              //               overflow: TextOverflow.ellipsis,
              //               maxLines: 1,
              //             );
              //           },
              //         ),
              //       ),

              //           const SizedBox(width: 8),
              //           // Quantity field
              //           SizedBox(
              //             width: 40,
              //             child: TextField(
              //               controller: row['controller'],
              //               keyboardType: TextInputType.number,
              //               textAlign: TextAlign.center,
              //               decoration: const InputDecoration(
              //                 border: UnderlineInputBorder(),
              //               ),
              //             ),
              //           ),
              //           const SizedBox(width: 8),
              //           // Remove button
              //           InkWell(
              //             onTap: rowsedit.length > 1
              //                 ? () {
              //                     setState(() {
              //                       final removed = rowsedit.removeAt(index);
              //                       final controller = removed['controller'];
              //                       controller?.dispose();
              //                     });
              //                   }
              //                 : null,
              //             child: const Padding(
              //               padding: EdgeInsets.all(6.0),
              //               child: Icon(Icons.remove_circle, color: Colors.red),
              //             ),
              //           ),
              //         ],
              //       ),
              //     );
              //   }).toList(),

  // Ingredient dropdown end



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


                List<Map<String, dynamic>> selectedRows = rowsedit
                .where((row) => row['selectedId'] != null) // only rows with selection
                .map((row) => {
                      'id': row['selectedId'],
                      'quantity': double.tryParse(row['controller']?.text ?? '0') ?? 0,
                    })
                .toList();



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
                      selectedRows,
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