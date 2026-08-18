import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:another_flushbar/flushbar.dart';
import 'globals.dart';
import 'orders.dart';
import 'app_drawer.dart'; 
import 'constants.dart';
import 'widget/modals.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'dart:io';


//local database
import 'package:my_app/helpers/androidPOS_db.dart';
import 'package:my_app/helpers/billing_modifiers_db.dart';
import 'package:my_app/helpers/tables_db.dart';
import 'package:my_app/helpers/staff_db.dart';
import 'package:my_app/helpers/billing_method_db.dart';
import 'package:my_app/helpers/pos_paidorunpaid_db.dart';

import 'package:my_app/widget/notification_service.dart';
import 'package:intl/intl.dart';

class Orders extends StatefulWidget {
    const Orders({super.key});
  @override
  _OrdersState createState() => _OrdersState();
}



class _OrdersState extends State<Orders> {

  List<dynamic> storedIds = [];

  
  List<dynamic> menus = [];
  List<dynamic> orders = [];
  List<dynamic> tables = [];
  List<dynamic> category = [];

  dynamic sc = [];
  dynamic discount = [];
  dynamic seniordiscount = [];
  dynamic userId = globalUserData['cloud_id'].toString();
  
  


  bool isLoading = true;
  List<dynamic> filteredMenus = [];
  TextEditingController searchController = TextEditingController();
  String? selectedTableName;
  int? selectedCategory;
  dynamic message;

  
  dynamic? paidsales;
  dynamic? unpaidsales;


  @override
  void initState() {
    super.initState();
    fetchMenus();
    getpaid_unpaid();
  }

  void _handleFetchError() {
  setState(() {
    menus = [];
    orders = [];
    tables = [];
    category = [];

    sc = '';
    discount = '';
    seniordiscount = '';



    isLoading = false;
  });
}


  Future<void> getpaid_unpaid() async {
  final userId = globalUserData['id'].toString();
  final data = await PaidorUnpaid.paid_unpaid(userId);
  if (data != null && data['message'] == 'success'){
   setState(() {
        paidsales = data['paid'] ?? '0';
        unpaidsales = data['unpaid'] ?? '0';

   });
  }
  else {
    paidsales = '0';
    unpaidsales = '0';
   }
  }




Future<void> fetchMenus() async {
  
  final data = await AndroidPOStDb.getPOS(userId);
  if (data.isNotEmpty) {
    setState(() {
        menus = (data['menus'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
        orders = (data['orders'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
        tables = (data['tables'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
        category = (data['category'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];

          // paidsales = data['paid'] ?? '0';
          // unpaidsales = data['unpaid'] ?? '0';
          storedIds = orders.map((order) => order['menu_id']).toList() ?? [];
          isLoading = false;
     

    });

      if (category.isNotEmpty) {
      setState(() {
        selectedCategory = category.first['cloud_id']; // Default to first category
      });
       filterMenus(searchController.text); 
    }
    
  } 
  else{
      setState(() {
      _handleFetchError();
      });

    filteredMenus = List.from(menus);
    setState(() {}); 

  }
   
}



  // Future<void> fetchMenus() async {
  //   try {
  //     final uri = Uri.parse('$baseUrl/pos').replace(queryParameters: {
  //     'userid': globalUserData['id'].toString(),
  // });

  //      final res = await http.get(uri);
//         if (res.statusCode == 200) {
  //       final data = json.decode(res.body);
  //       setState(() {
  //         menus = data['menus'] ?? [];
  //         orders = data['orders'] ?? [];
  //         tables = data['tables'] ?? [];
  //         category = data['category'] ?? [];
  //         paidsales = data['paid'] ?? '0';
  //         unpaidsales = data['unpaid'] ?? '0';


  //         storedIds = orders.map((order) => order['menu_id']).toList();
         
  //         isLoading = false;
  //       });
  //     } else {
  //       _handleFetchError();
  //     }
  //   } catch (e) {
  //     setState(() {
  //     _handleFetchError();
  //     });
  //   }
  //    filteredMenus = List.from(menus);
  //      setState(() {}); 
  // }
void _showSnack(String msg, Color color) {
  final messenger = ScaffoldMessenger.of(context);

  messenger.hideCurrentSnackBar(); // 👈 disappears immediately

  messenger.showSnackBar(
    SnackBar(
      content: Text(msg, textAlign: TextAlign.center),
      backgroundColor: color,
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
  );
}



    
Future<void> handleMenuTap(int index, int id, double current_quantity, double serving) async {


  if (current_quantity < serving) {
            //   Flushbar(
            //   messageText: const Text(
            //   'OUT OF STOCK', 
            //   textAlign: TextAlign.center,
            //   style: TextStyle(color: Colors.white),
            //   ),
            //   backgroundColor: Colors.red,
            //   duration: Duration(seconds: 2),
            //   margin: EdgeInsets.symmetric(horizontal: 80),
            //   borderRadius: BorderRadius.circular(8),
            //   flushbarPosition: FlushbarPosition.TOP,
            // ).show(context);

            _showSnack("OUT OF STOCK", Colors.red);

    return; 
  }
  setState(() => isLoading = true);
  
  final menuId = id.toString();
  final userId = globalUserData['cloud_id'].toString();
  final data = await AndroidPOStDb.orderitem(menuId, userId);


  // final uri = Uri.parse('$baseUrl/orderitem').replace(queryParameters: {
  //   'id': id.toString(),
  //   'userid': globalUserData['id'].toString(),
  // });

  // final response = await http.get(uri);
  dynamic valueToStore;

 if (data != null && data['message'] == 'success'){   
     setState(() {
      menus[index]['current_quantity'] =
         current_quantity - serving;
          
          if (storedIds.contains(id.toString())) {
              valueToStore = 'exist:$id';         
            } else {
              valueToStore = id.toString();
              orders.add({'id': id});  
            }

        storedIds.add(valueToStore);

        print('Stored: $valueToStore');
        print('All stored values: $storedIds');
        print('Orders list length: ${orders.length}');
        
    });
      //   Flushbar(
      //   messageText: const Text(
      //   'Order added Successfully!',
      //   textAlign: TextAlign.center,
      //   style: TextStyle(color: Colors.white),
      //   ),
      //   backgroundColor: Colors.green,
      //   duration: Duration(seconds: 1),
      //   margin: EdgeInsets.symmetric(horizontal: 80),
      //   borderRadius: BorderRadius.circular(8),
      //   flushbarPosition: FlushbarPosition.TOP,
      // ).show(context);
      _showSnack("Item Added", Colors.green);

      
    // if(current_quantity <= reorderPoint){
    //   NotificationService.showNotification(
    //     id: 0,
    //     title: '$name',
    //     body: 'Your Item Currently Running in LowStocks',
    //   );
    // }
      
  }
  setState(() => isLoading = false);
}


// void orderNotification(BuildContext context) {
//   Flushbar(
//     margin: const EdgeInsets.symmetric(horizontal: 120, vertical: 5),
//     padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
//     borderRadius: BorderRadius.circular(6),
//     backgroundColor: Colors.green.shade600,
//     flushbarPosition: FlushbarPosition.TOP,
//     flushbarStyle: FlushbarStyle.FLOATING,
//     messageText: Center(
//       child: Row(
//         mainAxisSize: MainAxisSize.min, // Makes row as small as its content
//         mainAxisAlignment: MainAxisAlignment.center,
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Icon(Icons.check_circle, color: Colors.white, size: 20),
//           const SizedBox(width: 5),
//           Text(
//             "Order added Successfully",
//             style: const TextStyle(
//               fontSize: 12,
//               color: Colors.white,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     ),
//     duration: const Duration(seconds: 1),
//     animationDuration: const Duration(milliseconds: 300),
//     isDismissible: true,
//   ).show(context);
// }


  


 Future<String?> updateQuantity(int id, String action, String new_quantity ) async {
  // final uri = Uri.parse('$baseUrl/updateQuantity')
  //     .replace(queryParameters: {'id': id.toString(), 'action': action});   
  //   final response = await http.get(uri); 
  //   if (response.statusCode == 200) 
  
    final data = await AndroidPOStDb.updateQuantity(id, action, new_quantity);
    if (data != null && (data['message'] == 'success' || data['message'] == 'decrease' || data['message'] == 'update'))
    {
      //  final data = json.decode(response.body);
        final message = data['message'] ?? '';
        print("Quantity updated successfully for item $id");
        // await fetchMenus(); 
        return message;
        setState(() {
      orders = (data['orders'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
      });
    } else {
      print("Failed to update quantity1111");
        return null;
    }
 
}



  Future<void> deleteItem(String id) async {
  final data = await AndroidPOStDb.deleteItem(id);
  print(data); // check this always

  if (data != null && data['message'] == 'success') {
    print("✅ Item $id deleted successfully");
    // await fetchMenus(); 
  } else {
    print("❌ Failed to delete item. Message: ${data?['message'] ?? 'null'}");
  }
}





//Open Cart
 Future<void> showCart() async {
  try {
     setState(() {isLoading = true;});
    // final response = await http.get(Uri.parse('$baseUrl/cart')
    // .replace(queryParameters: {
    // 'userid': globalUserData['id'].toString(), 
    // })
    // );



    final data = await AndroidPOStDb.cart(userId);

   if (data != null && data['message'] == 'success') {
      // final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> updatedOrdersDynamic = data['cart']; 
      final List<Map<String, dynamic>> updatedOrders = updatedOrdersDynamic
          .map((item) => Map<String, dynamic>.from(item))
          .toList();

      final Map<String, dynamic> sc = Map<String, dynamic>.from(data['sc'] ?? {});
      final Map<String, dynamic> discount = Map<String, dynamic>.from(data['discount'] ?? {});
      final Map<String, dynamic> seniordiscount = Map<String, dynamic>.from(data['seniordiscount'] ?? {});
      final Map<String, dynamic> settings = Map<String, dynamic>.from(data['settings'] ?? {});

 setState(() {isLoading = false;});
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierLabel: "Cart",
        transitionDuration: Duration(milliseconds: 300),
        pageBuilder: (context, anim1, anim2) {
          return Align(
            alignment: Alignment.centerRight,
            child: Material(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                bottomLeft: Radius.circular(20),
              ),
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.90,
                height: MediaQuery.of(context).size.height * 0.80,
                child: CartModal(
                  orders: updatedOrders,
                  tables: tables.map((e) => Map<String, dynamic>.from(e)).toList(),
                  updateQuantity: updateQuantity,
                  deleteItem: deleteItem,
                  selectedTableName: selectedTableName,
                    sc: sc,
                    discount: discount,
                    seniordiscount: seniordiscount,
                    settings: settings,
                    fetchMenus: fetchMenus,
                ),
              ),
            ),
          );
        },
        transitionBuilder: (context, anim1, anim2, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: Offset(1, 0), end: Offset(0, 0)).animate(anim1),
            child: child,
          );
        },
      );
    } else {
      print("Failed to fetch cart:");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load cart")),
      );
    }
  } catch (e) {
    print("Error fetching cart: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("An error occurred while loading cart")),
    );
  }
}

//Open Cart end


   void filterMenus(String query) {
    final lowerQuery = query.toLowerCase();
      setState(() {
        filteredMenus = menus.where((menu) {
          final matchesSearch = menu['name'].toString().toLowerCase().contains(lowerQuery);
          final matchesCategory = selectedCategory == null || menu['category_id'] == selectedCategory.toString();
          return matchesSearch && matchesCategory;
        }).toList();
      });
    }


  Future<void>  getfilterMenus(int? selectedCategory) async{
      final data = await AndroidPOStDb.getPOSother(selectedCategory);
      if (data.isNotEmpty)
      setState(() {
      menus = (data['menus'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
    });

    filteredMenus = List.from(menus);
  }


 Future<void>  getfilterMenusSearch(String? query) async{
      final data = await AndroidPOStDb.getPOSotherSearch(query);
      if (data.isNotEmpty)
      setState(() {
      menus = (data['menus'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
      selectedCategory = null;
    });

    filteredMenus = List.from(menus);
  }



  // Future<void> cartcount(String id) async {
  //   final url = Uri.parse('$baseUrl/deleteItem')
  //   .replace(queryParameters: {'id': id.toString()});; 
  //     try {
  //       final response = await http.get(url);
  //       if (response.statusCode == 200) {
  //         print("Item $id deleted successfully");
  //         await fetchMenus(); 

  //       } else {
  //         print("Failed to delete item. Status code: ${response.statusCode}");
  //       }
  //     } catch (e) {
  //       print("Error deleting item: $e");
  //       throw e;
  //     }
  //   }




 @override
Widget build(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  final crossAxisCount = width > 600 ? 3 : 2;
  return WillPopScope(
   onWillPop: () async => false, 
    child: Scaffold(
      backgroundColor: Colors.grey[300], 
      appBar: AppBar(
        title:  Stack(
          alignment: Alignment.center,
        children: [
          Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
          Text(
            'Ticket/Jobs',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
            ],
          ),
        ),
      ],
    ),
    backgroundColor: Colors.blue, // 👈 change this color
    foregroundColor: Colors.white, // text & icon color
     actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart),
                onPressed: showCart,
              ),
              if(orders.length > 0)
              Positioned(
                right: 4,
                top: 2,
                child: Container(
                  padding: EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${orders.length}',
                    style: TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],

    ),

    drawer: AppDrawer(),
  //    floatingActionButton: Padding(
  //   padding: const EdgeInsets.only(bottom: 10),
  //   child: Container(
  //     padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
  //     decoration: BoxDecoration(
  //       color: Colors.blue, // background color
  //       borderRadius: BorderRadius.circular(20),
  //     ),
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         const Text('Paid: ', style: TextStyle(fontSize: 12, color: Colors.white)),
  //         Text(
  //           '₱${paidsales?.toString() ?? "0.00"}',
  //           style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
  //         ),
  //         const SizedBox(width: 8),
  //         const Text(' | Unpaid: ', style: TextStyle(fontSize: 12, color: Colors.white)),
  //         Text(
  //           '₱${unpaidsales?.toString() ?? "0.00"}',
  //           style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
  //         ),
  //       ],
  //     ),
  //   ),
  // ),

  floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,


    body: LoadingOverlay(
      isLoading: isLoading,
      child: Column(
        children: [
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          //   child: TextField(
          //     controller: searchController,
          //     onChanged: filterMenus,
          //     decoration: InputDecoration(
          //       hintText: 'Search menu...',
          //       prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
          //       filled: true,
          //       fillColor: Colors.grey[100],
          //       contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          //       border: OutlineInputBorder(
          //         borderRadius: BorderRadius.circular(8),
          //         borderSide: BorderSide.none,
          //       ),
          //     ),
          //   ),
          // ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: TextField(
              controller: searchController,
              onSubmitted: getfilterMenusSearch,
              decoration: InputDecoration(
                hintText: 'Search...',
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
                  onPressed: () {
                    FocusScope.of(context).unfocus();
                    getfilterMenusSearch(searchController.text);
                  },
                ),
              ),
            ),
          ),







          // Category Filter Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: category.length + 1,
                itemBuilder: (context, index) {
                  bool isSelected;
                  String label;
                  VoidCallback onTap;

                  if (index == 0) {
                    isSelected = selectedCategory == null;
                    label = 'All';
                    onTap = () async {
                      setState(() {
                        selectedCategory = null;
                      });
                       await getfilterMenus(selectedCategory);
                       print('selectedCategory $selectedCategory');
                    };
                  } else {
                    final cat = category[index - 1];
                    isSelected = selectedCategory == cat['cloud_id'];
                    label = cat['name'];
                    onTap = () async {
                      setState(() {
                        selectedCategory = cat['cloud_id'];    
                        //  filterMenus(searchController.text);                  
                      });
                      await getfilterMenus(selectedCategory);
                        print('selectedCategory $selectedCategory');
                    };
                  }

                  return GestureDetector(
                    onTap: onTap,
                    child: Container(
                      margin: const EdgeInsets.only(right: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue : Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          label,
                          style: TextStyle(color: isSelected ? Colors.white : Colors.black),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Menu Grid
          Expanded(
  child: LayoutBuilder(
    builder: (context, constraints) {
      // You can set a breakpoint for small vs large screen width
      final screenWidth = constraints.maxWidth;
      final crossAxisCount = screenWidth < 600 ? 2 : screenWidth < 1100 ? 3
      : 4;
 // 3 columns if <600px, else 4 columns

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: GridView.builder(
          itemCount: filteredMenus.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: .9,
              ),
              itemBuilder: (context, index) {
                final menu = filteredMenus[index];
                // final reorderPoint = int.tryParse(menu['reorder_point']?.toString() ?? '0') ?? 0;
                // final currentQty = double.tryParse(menu['current_quantity']?.toString() ?? '0') ?? 0.0;

                // final isLowStock = currentQty < reorderPoint;
                // final borderColor = isLowStock ? Colors.red[200] : Colors.grey[300];

              
                return Card(
                  //   color: Colors.white,
                  //  elevation: 6,
                  //   shadowColor: isLowStock ? Colors.red : Colors.black.withOpacity(1),
                  // shape: RoundedRectangleBorder(
                  //   borderRadius: BorderRadius.circular(10),
                  //   side: BorderSide(color: borderColor!, width: 2), // 👈 border here
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  ),
                  child: InkWell(
                    onTap: () => handleMenuTap( 
                      index, 
                      menu['id'],  
                      (double.tryParse(menu['current_quantity']?.toString() ?? '0') ?? 0.0),
                      (double.tryParse(menu['servings']?.toString() ?? '0') ?? 0.0),
                      ),
                    child: Column(
                      children: [
                    LayoutBuilder(
                   builder: (context, constraints) {
                  double size = constraints.maxWidth * 0.7;

                  return Container(
                    margin: EdgeInsets.only(top: 16),
                    width: size,
                    height: size,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12), // 👈 Rounded corners only
                      child: SizedBox.expand(
                       child: menu['image'] != null && menu['image'].toString().isNotEmpty
                        ? Image.file(
                                File(menu['image']),
                                fit: BoxFit.cover,
                              )
                            : Icon(
                                Icons.broken_image,
                                size: size * 0.1,
                              ),
                          ),
                        ),
                      );
                    },
              ),
                        Expanded(child: Container()),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 8),
                       child: SingleChildScrollView(    
                      
                      child: Text(
                       '${menu['name']?.toString() ?? 'No name'}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                       ),
                    ),
                    Divider(height: 1, thickness: 1, color: Colors.grey[300]),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 6.0, horizontal: 11),
                      child: Text(
                        menu['price'] != null
                            // ? '₱ ${double.parse(menu['price'].toString()).toStringAsFixed(2)}'
                            ? '₱ ${NumberFormat('#,##0.00').format(double.tryParse(menu['price'].toStringAsFixed(2)))}'
                            : 'No Price',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.grey[700]),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    },
  ),
),

        ],
      ),
    ),
  ),

);
}




  
}





// --------------------- Cart Modal -------------------------

class CartModal extends StatefulWidget {
  final List<Map<String, dynamic>> orders;
  final List<Map<String, dynamic>> tables;
  final Future<String?> Function(int id, String action, String new_quantity) updateQuantity;
  final Future<void> Function(String) deleteItem;
  final TextEditingController paxController = TextEditingController();

  

  final String? selectedTableName;
  final dynamic? selectedTableID;
 

  final dynamic sc;
  final dynamic discount;
  final dynamic seniordiscount;
  final dynamic settings;
  final Future<void> Function() fetchMenus;
 

  CartModal({
    required this.orders,
    required this.tables,
    required this.updateQuantity,
    required this.deleteItem,
    this.selectedTableName,
    this.selectedTableID,
    required this.sc,
    required this.discount,
    required this.seniordiscount,
    required this.settings,
    required this.fetchMenus,
   
  });

  @override
  _CartModalState createState() => _CartModalState();
}



class _CartModalState extends State<CartModal> {
  late List<Map<String, dynamic>> localOrders;
  late List<Map<String, dynamic>> localTables;
  dynamic? selectedTableName;
  dynamic? selectedtableStatus;
  dynamic? selectedTableID;
  late TextEditingController paxController;


  dynamic? selectedDiscount;
  dynamic? selectedsenior;
  dynamic? selectedServiceCharge;
  dynamic? settings;
  dynamic? settingstax;

  dynamic? selectedServerId;
  List<Map<String, dynamic>> serverList = [];

 

  bool isLoading = false;
  Map<int, bool> checkedItems = {};
  Map<int, bool> checkedItemsPwd = {};
  bool isVatChecked = false;


  dynamic discount = [];
  Map<int, TextEditingController> quantityControllers = {};


  @override
  void initState() {
    super.initState();

    localOrders = widget.orders.map((item) => Map<String, dynamic>.from(item)).toList();
    localTables = widget.tables.map((e) => Map<String, dynamic>.from(e)).toList();
    selectedTableName = widget.selectedTableName;
    selectedTableID = widget.selectedTableID;
    print(widget.sc['percent']); 
    print(widget.discount['percent']);
    print(widget.seniordiscount['customer_with_discount']);
    print(widget.settings['tax']);
    paxController = TextEditingController(text: '1');
   
  selectedDiscount = double.tryParse(widget.discount['percent'].toString()) ?? 0;
  selectedServiceCharge = double.tryParse(widget.sc['percent'].toString()) ?? 0;
  selectedsenior = double.tryParse(widget.seniordiscount['customer_with_discount'].toString()) ?? 0;
  settingstax = double.tryParse(widget.settings['tax'].toString()) ?? 0;
  isVatChecked = widget.settings['tax'] == "1";
    _getserver(); 
  


  }


  Future<void> _getserver() async {
    // final res = await http.get(Uri.parse('$baseUrl/servers'));

    // if (res.statusCode == 200) {
    //    final data = json.decode(res.body);
      final data = await StaffDb.get_server();
    if (data.isNotEmpty){
      //  serverList = List<Map<String, dynamic>>.from(data['server']);
      setState(() {
        serverList = data;
        selectedServerId = serverList.first['id'];
        
      });
        print('$serverList');
    }
     else {
      print('Failed to load servers');
    }
  
  }





      Future<String?> changeQuantity(int id, String action, String new_quantity,) async {
      setState(() => isLoading = true);
       String? message;

      final index = localOrders.indexWhere((item) => item['id'] == id);
      if (index != -1) {
        double currentQty = double.tryParse(localOrders[index]['quantity'].toString()) ?? 0;
        
        if (action == 'increase') {
          message =  await widget.updateQuantity(id, action, new_quantity);
           if (message == 'success') 
           {
             localOrders[index]['quantity'] = currentQty + 1;
             quantityControllers[id]?.text =  localOrders[index]['quantity'].toString();
           }
          else{
             print("Failed to add quantity");
            Flushbar(
            messageText: const Text(
            'OUT OF STOCK!',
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
        
        else if (action == 'decrease' && currentQty > 1) {
          
            try {
            message =  await widget.updateQuantity(id, action, new_quantity);
            if (message == 'decrease') 
           {
            localOrders[index]['quantity'] = currentQty - 1;  
           quantityControllers[id]?.text =  localOrders[index]['quantity'].toString();
           }
            } catch (e) {
            print("Error updating quantity: $e");
            }
        } 
        else if (action == 'update') {
            try {
            message =  await widget.updateQuantity(id, action, new_quantity);
            if (message == 'update') 
            {
             
              double new_qty = double.tryParse(new_quantity.toString()) ?? 0.0;
              final testlocalorders = localOrders[index]['quantity'];
              print('l0ocal ordes quantity: $testlocalorders');
              localOrders[index]['quantity'] = new_quantity;
              quantityControllers[id]?.text =  localOrders[index]['quantity'].toString();
            }
            } catch (e, stackTrace) {
            print('$stackTrace');
            print("Error updating quantity: $e");
            }
        }
        
        setState(() {}); 
      }
      

      setState(() => isLoading = false);
    }



  
  Future<void> _handleDeleteItem(String id) async {
   setState(() => isLoading = true);
  try {
    await widget.deleteItem(id); 
    setState(() {
      localOrders.removeWhere((item) => item['id'].toString() == id);
    });
    print("Item $id removed from UI");
  } catch (e) {
    print("Error deleting item: $e"); 
  }
   finally {
    setState(() => isLoading = false); // Always stop loading, success or error
  }
}



Future<String?> _editqty(int id, double quantity, double previous) async {
    setState(() => isLoading = true);
  final url = Uri.parse('$baseUrl/editqty').replace(queryParameters: {
    'id': id.toString(),
    'quantity': quantity.toString(),
  });

    final response = await http.get(url);
    if (response.statusCode == 200) {
       final data = json.decode(response.body);
        final message = data['message'] ?? '';
        // final index = localOrders.indexWhere((item) =>
        // double.tryParse(item['id'].toString()) == double.tryParse(id.toString()));

        // double currentQty = double.tryParse(localOrders[index]['quantity'].toString()) ?? 0;
                  if (message == 'failed') {
                    
                      quantityControllers[id]?.text =  previous.toString();
                      Flushbar(
                      messageText: const Text(
                      'OUT OF STOCK!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.red,
                      duration: Duration(seconds: 2),
                      margin: EdgeInsets.symmetric(horizontal: 80),
                      borderRadius: BorderRadius.circular(8),
                      flushbarPosition: FlushbarPosition.TOP,
                    ).show(context);
                    setState(() => isLoading = false);
                    return 'failed';
                    }  

                    else if (message == 'updated')  {
                      setState(() => isLoading = false);
                       return 'updated';
                    }
                    else{
                        setState(() => isLoading = false);
                    }
                } 
    else {
      print(" error ");
          return 'exception';
    }
      setState(() => isLoading = false);
     
      

}




Future<void> _sendCheckedStatusToAPI(dynamic itemId, bool isChecked, String source) async {
    setState(() => isLoading = true);
     final data = await AndroidPOStDb.complementary(itemId, isChecked, source, '');
      if (data != null && (data['message'] == 'success')) {
      print(" $itemId, $isChecked");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}

Future<void> _sendCheckedtoPWD(dynamic itemId, bool isChecked, String source) async {
    setState(() => isLoading = true);
     final data = await AndroidPOStDb.pwdDiscount(itemId, isChecked, source, '');
      if (data != null && (data['message'] == 'success')) {
      print(" $itemId, $isChecked");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}




Future<void> _sendsettingstaxToAPI(bool isChecked, String source) async {
    setState(() => isLoading = true);
  // final url = Uri.parse('$baseUrl/settingstax').replace(queryParameters: {
  //   'isChecked': isChecked.toString(),
  //    'source': source,
  // });
  //   final response = await http.get(url);
  //   if (response.statusCode == 200) 
    final transactions = 0;
    final data = await Billing_modifier_DB.settingstax(isChecked, source, transactions);
    if (data != null && data['message'] == 'success') {
      print("Success");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}






 dynamic computeAll() {
  // Declare once
  double subtotal = 0.0;
  double discount = 0.0;
  double net = 0.0;
  double seniorDiscount = 0.0;
  double serviceCharge = 0.0;
  double total = 0.0;
  double vatExempt = 0.0;
  double lessVat = 0.0;
  double subtotalWithoutDiscount = 0.0;
  double vatSales = 0.0;
  double vat = 0.0;
  double deduction = 0.0;
  double scRate = 0.0;


  double roundUp2(double value) => (value * 100).ceil() / 100;




  for (var item in localOrders) {
    final int itemId = item['id'];
    if ((checkedItems[itemId] ?? (item['type'] == 1)) == true) continue;

    final price = double.tryParse(item['price'].toString()) ?? 0.0;
    final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
    subtotal += price * quantity;
  }
  final sccheck = selectedTableID;
  final noOfPax = int.tryParse(paxController.text) ?? 0;
  final selectsenior = selectedsenior ?? 0;
  final discountRate = (selectedDiscount ?? 0.0) / 100;
  discount = discountRate * subtotal;
  
  // if (sccheck != 1) {
    
  // }
  scRate = (selectedServiceCharge ?? 0.0) / 100;
  final bool isVat = isVatChecked ?? (widget.settings['tax'] == "1");

// pag discount sc = net * rate;
// pag walang discpunt sc = subtotalWithoutDiscount* rate;

if (isVat) {
    net = ((subtotal- discount) / 1.12); //339.2857142857143
    vatExempt = (noOfPax == 0) ? 0.0 : (net / noOfPax) * selectsenior;
    seniorDiscount = 0.2 * vatExempt;
    lessVat = vatExempt * 0.12;
    subtotalWithoutDiscount = subtotal - (seniorDiscount + lessVat);
    if(discountRate > 0 && selectsenior == 0)
    {
    serviceCharge = net * scRate;
    }
    else 
    {
    serviceCharge = subtotalWithoutDiscount * scRate;
    }
    vatSales = net - vatExempt;
    vat = vatSales * 0.12;
    deduction = lessVat + discount + seniorDiscount;
    total = subtotal + serviceCharge - deduction;
  }

    else {
    // Non-VAT computation
    net = subtotal - discount; // 342
    seniorDiscount = (noOfPax == 0) ? 0.0 : (0.2 * selectsenior) * (net / noOfPax); //34.2
    serviceCharge = subtotal * scRate; //38
    total = (net - seniorDiscount) + serviceCharge;
   
  } 

  // return {
  // 'subtotal': subtotal.toInt(),
  // 'discount': discount.toInt(),
  // 'seniorDiscount': seniorDiscount.toInt(),
  // 'serviceCharge': serviceCharge.toInt(),
  // 'total': total.toInt(),
  // 'net': net.toInt(),
  // 'vat': vat.toInt(),
  // 'vatExempt': vatExempt.toInt(),
  // 'lessVat': lessVat.toInt(),
  // 'vatSales': vatSales.toInt(),
  // 'deduction': deduction.toInt(),
  // };

  
  return {
  'subtotal': roundUp2(subtotal),
  'discount': roundUp2(discount),
  'seniorDiscount': roundUp2(seniorDiscount),
  'serviceCharge': roundUp2(serviceCharge),
  'total': roundUp2(total),
  'net': roundUp2(net),
  'vat': roundUp2(vat),
  'vatExempt': roundUp2(vatExempt),
  'lessVat': roundUp2(lessVat),
  'vatSales': roundUp2(vatSales),
  'deduction': roundUp2(deduction),
  };
}







 




  @override
Widget build(BuildContext context) {
  final result = computeAll();
    return LoadingOverlay(
       isLoading: isLoading,    
       child: Container(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Cart',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  width: 180,
                  height: 40,
                  decoration: BoxDecoration(
                    color: selectedtableStatus == 1
                        ? Colors.red
                        : selectedtableStatus == 0
                            ? Colors.green
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(12), // Adjust the value for more/less rounding
                  ),
                  child: Center(
                    child: Text(
                      selectedTableName ?? 'Select Client/Specialist',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                // IconButton(
                //   icon: Icon(Icons.table_chart),
                //   tooltip: 'Select Table',
                //   onPressed: () {
                //     showDialog(
                //       context: context,
                //       builder: (context) => YourTableSelectionModal(
                //         tables: localTables,
                //         onTableSelected: (tableName, tableID) {
                //           setState(() {
                //             selectedTableName = tableName;
                //             selectedTableID = tableID;
                //           });
                //         },
                //       ),
                //     );
                //   },
                // ),
                IconButton(
                  icon: Icon(Icons.table_chart),
                  tooltip: 'Select Client/Specialist',
                  onPressed: () async {
                      setState(() {isLoading = true;});
                      // final response = await http.get(Uri.parse('$baseUrl/tablelist'));
                      // if (response.statusCode == 200) 
                      //  final data = jsonDecode(response.body);
                      final data = await Tables_DB.get_table();            
                      if (data.isNotEmpty){                 
                        setState(() {
                          // localTables = List<Map<String, dynamic>>.from(data['tables'] ?? []);       
                          localTables = data;             
                        });
                        setState(() {isLoading = false;});
                        showDialog(
                          context: context,
                          builder: (context) => YourTableSelectionModal(
                            tables: localTables,
                            onTableSelected: (tableName, tableID, tableStatus) {
                              setState(() {
                                selectedtableStatus = tableStatus;
                                selectedTableName = tableName;
                                selectedTableID = tableID;
                              });
                            },
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to fetch tables.')),
                        );
                      }  
                  },
                ),
              ],
            ),
            Divider(),
              // Row(
              //     mainAxisAlignment: MainAxisAlignment.start,
              //     children:[
              //     Icon( Icons.card_giftcard, size: 18, color: Colors.pink),
              //     Icon(Icons.wheelchair_pickup, size: 18, color: Colors.blue),   // ♿ wheelchair pickup
              //     ] 
              // ),


            // Cart items or empty state
            Expanded(
              child: localOrders.isEmpty
                  ? Center(child: Text('Cart is empty'))
                  : ListView(
                    padding: EdgeInsets.zero,
                      children: localOrders.map((item) {
                        final itemId = item['id'];

                          quantityControllers[itemId] ??= TextEditingController(
                            text: item['quantity']?.toString() ?? '0',
                          );            
                            final controller = quantityControllers[itemId]!;
                            
                        return Padding(
                          padding: const EdgeInsets.symmetric(),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                   SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: Checkbox(
                                         value: checkedItems[itemId] ?? (item['type'] == 1),
                                        onChanged: (bool? value) {
                                          setState(() {
                                            checkedItems[itemId] = value ?? false;
                                            print('Checkbox tapped for item id: $itemId');
                                          });
                                         _sendCheckedStatusToAPI(itemId, value ?? false, 'pos');
                                        },
                                      ),
                                    ),
                                    // SizedBox(
                                    //   width: 20,
                                    //   height: 20,
                                    //   child: Checkbox(
                                    //      value: checkedItemsPwd[itemId] ?? (item['is_pwd'] == 1),
                                    //     onChanged: (bool? value) {
                                    //       setState(() {
                                    //         checkedItemsPwd[itemId] = value ?? false;
                                    //         print('Checkbox tapped for item id: $itemId');
                                    //       });
                                    //      _sendCheckedtoPWD(itemId, value ?? false, 'pos');
                                    //     },
                                    //   ),
                                    // ),

                                    
                                    SizedBox(width: 2),
                                    Expanded(
                                      child: Text(
                                        item['name'] ?? 'No Name',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    InkWell(
                                      child: Icon(Icons.remove, color: Colors.red, size: 24,),
                                      onTap: () => changeQuantity(item['id'], 'decrease', '0'),
                                    ),

                               Focus(
                                  onFocusChange: (hasFocus) async{
                                    if (!hasFocus) {
                                      final quantity = double.tryParse(controller.text) ?? 0;
                                      final previous = double.tryParse(item['quantity'].toString()) ?? 0;

                                      
                                      
                                    //  final message = await _editqty(item['id'], quantity, previous );
                                    //   print('API called with quantity: $quantity');
                                    //   print('API response message: $message');
                                    //   if (message == 'updated'){
                                    //        setState(() { item['quantity'] = quantity ?? 0; });
                                    //        controller.text = quantity.toString();
                                    //   }
                                    //  else {
                                    //   setState(() { item['quantity'] = previous ?? 0; });
                                        
                                    //  }
                                    final trim = controller.text.trim();
                                     changeQuantity(itemId, 'update', trim,);
                                    }
                                  },
                                    child: SizedBox(
                                      width: 40,
                                      height: 30,
                                      child: TextField(
                                        controller: controller,
                                        keyboardType: TextInputType.numberWithOptions(decimal: true),
                                        inputFormatters: [
                                            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,3}$')),
                                          ],

                                        style: TextStyle(fontSize: 12), 
                                        textAlign: TextAlign.center,
                                        decoration: InputDecoration(
                                          contentPadding: EdgeInsets.symmetric(vertical: 4),
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                    ),
                                  ),
                                  //   Text(
                                  //   " " + (double.tryParse(item['quantity'].toString()) ?? 0).toInt().toString() + " ",
                                  //   style: const TextStyle(fontSize: 14),
                                  //   textAlign: TextAlign.center,
                                  // ),




                                    InkWell(
                                      child: Icon(Icons.add, color: Colors.green, size: 24,),
                                      onTap: () => changeQuantity(item['id'], 'increase', '0'),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  () {
                                    final price = double.tryParse(item['price'].toString()) ?? 0.0;
                                    final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
                                    // return (price * quantity).toStringAsFixed(0);
                                      return '${NumberFormat('#,##0.00').format(price * quantity)}';
                                  }(),
                                  textAlign: TextAlign.end,
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                  maxLines: 1,
                                  
                                ),
                              ),
                             InkWell(
                              onTap: () => _handleDeleteItem(item['id'].toString()),
                              child: const Icon(Icons.close, color: Colors.red),
                            )
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
            Divider(),

            // Number of Pax input
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'No. of Pax:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 30,
                  width: 50,
                  child: TextField(
                    controller: paxController,
                    decoration: InputDecoration(
                      hintText: 'No.',
                      contentPadding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        TextInputFormatter.withFunction((oldValue, newValue) {
                          return newValue.text == '0' ? oldValue : newValue;
                        }),
                      ],
                       onChanged: (value) {
                setState(() {});
              },              
                  ),
                ),
              ],
            ),
            // Divider(),
            //   Row(
            //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
           
            //       children: [
            //         Text(
            //           'Server:',
            //           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            //         ),
            //         SizedBox(
            //             height: 30,
            //             width: 200,
            //             child: DropdownButton2(
            //                 dropdownStyleData: DropdownStyleData(
            //                 maxHeight: 200, // ✅ This replaces dropdownMaxHeight in 2.3.9
            //               ),
            //               value: 1,
                         
            //               isExpanded: true,
            //               underline: SizedBox(), // optional: hide underline
                         
            //                style: TextStyle(fontSize: 14), 
            //                 items: serverList.map((dynamic item) {
            //                 final fullName = "${item['fname']}, ${item['lname']}";
            //                 print('$fullName');
            //                 return DropdownMenuItem(
            //                   value: item['id'],
            //                   child: Container(
            //                     decoration: BoxDecoration(
            //                       border: Border(
            //                         bottom: BorderSide(color: Colors.grey.shade300, width: 1),
            //                       ),
            //                     ),
            //                     padding: EdgeInsets.symmetric(vertical: 7),
            //                     alignment: Alignment.centerLeft,
                             
            //                     child: Text(fullName,  style: TextStyle(fontSize: 12,  color: Colors.black,),),
            //                   ),
            //                 );
            //               }).toList(),
            //               onChanged: (value) {
            //                 setState(() {
            //                   selectedServerId = value!;
            //                 });
            //               },
            //             ),
            //           ),

            //       ],
            //     ),

            
             Divider(),

            // Pricing summary rows
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                // Text('${getSubtotal().toStringAsFixed(2)}',
                //     style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                // Text('${result['subtotal'].toStringAsFixed(2)}',
                Text(NumberFormat('#,##0.00').format(result['subtotal']),
                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
        Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                children: [
                Text('Vat:', style: TextStyle(fontSize:16)),
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: isVatChecked,
                    onChanged: (bool? value) {
                      setState(() {
                      isVatChecked = value ?? false;
                        // Optionally call a function like _sendCheckedStatusToAPI()
                      });
                      _sendsettingstaxToAPI(value ?? false, 'pos');
                    },
                  ),
                  ),
                 ],
                ), 
                Text(NumberFormat('#,##0.00').format(result['vat']), style: TextStyle(fontSize: 16)),
              ],
            ),

            // PWD/SrCitizen
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text('PWD/SrCitizen: ', style: TextStyle(fontSize: 16)),       
                      Text('${selectedsenior.toStringAsFixed(0)} ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    InkWell(                
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => PwdSenior(
                            onSubmit: (val1) {
                              selectedsenior = int.tryParse(val1) ?? 0.0;
                              print('Input 1: $val1');                       
                              setState(() {});
                            },
                          ),
                        );
                      },
                        child: Icon(Icons.edit, size: 16),
                    ),
                  ],
                ),
                // Text('${getsenior().toStringAsFixed(2)}', style: TextStyle(fontSize: 14)),
                  // Text('${result['seniorDiscount'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                    Text(NumberFormat('#,##0.00').format(result['seniorDiscount']), style: TextStyle(fontSize: 16)),
              ],
            ),

            // Discount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text('Discount:', style: TextStyle(fontSize: 16)),
                    SizedBox(width: 5),       
                    Text('${selectedDiscount.toStringAsFixed(0)}%  ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    InkWell(               
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => DiscountModal(
                            onSubmit: (discountVal) {
                              setState(() {
                                selectedDiscount = double.tryParse(discountVal,) ?? 0;
                              });
                              print("Discount selected: $discountVal%");
                            },
                          ),
                        );                        
                      },
                      child: Icon(Icons.edit, size: 16),
                    ),
                  ],
                ),
                // Text('${getDiscountDisplay().toStringAsFixed(2)}', style: TextStyle(fontSize: 14)),
                // Text('${result['discount'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                Text(NumberFormat('#,##0.00').format(result['discount']), style: TextStyle(fontSize: 16)),
              ],
            ),

            // Service Charge
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text('Additional Charges:', style: TextStyle(fontSize: 14)),
                    SizedBox(width: 5),
                    if (selectedServiceCharge != null)
                      Text('${selectedServiceCharge.toStringAsFixed(0)}%  ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

                    InkWell(                  
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => ScModal(
                            onSubmit: (scval) {
                              setState(() {
                                selectedServiceCharge = double.tryParse(scval) ?? 0.0;
                              });
                              print("Service Charge selected: $scval%");
                            },
                          ),
                        );
                      },
                        child: Icon(Icons.edit, size: 16),
                    ),
                  ],
                ),
                // Text('${getScDisplay().toStringAsFixed(2)}', style: TextStyle(fontSize: 14)),
                //  Text('${result['serviceCharge'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16)),
                 Text(NumberFormat('#,##0.00').format(result['serviceCharge']), style: TextStyle(fontSize: 16)),
              ],
            ),

            // Total
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                // Text('${gettotal().toStringAsFixed(2)}',
                //     style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                //  Text('${result['total'].toStringAsFixed(2)}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                 Text(NumberFormat('#,##0.00').format(result['total']), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),

            Divider(),
            SizedBox(height: 12),
            Row(
              children: [
                    // Pay
                Expanded(
                  child: ElevatedButton(
                    onPressed: (selectedTableID == null || selectedTableID.toString().isEmpty || paxController.text.trim().isEmpty) 
                    ? null
                   :() {  
                      final dynamic pax = int.tryParse(paxController.text) ?? 0;        
                      // if (selectedtableStatus == 1)
                      // {
                      //   Flushbar(
                      //   messageText: const Text(
                      //     'Table Occupied! \n Please Select Other Table!',
                      //     textAlign: TextAlign.center,
                      //     style: TextStyle(color: Colors.white),
                      //   ),
                      //   backgroundColor: Colors.pink,
                      //   duration: Duration(seconds: 2),
                      //   margin: EdgeInsets.symmetric(horizontal: 80),
                      //   borderRadius: BorderRadius.circular(8),
                      //   flushbarPosition: FlushbarPosition.TOP,
                      // ).show(context);
                      // }   


                    if (selectedServerId == null)
                      {
                        Flushbar(
                        messageText: const Text(
                          'Please Select Server',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: Colors.pink,
                        duration: Duration(seconds: 2),
                        margin: EdgeInsets.symmetric(horizontal: 80),
                        borderRadius: BorderRadius.circular(8),
                        flushbarPosition: FlushbarPosition.TOP,
                      ).show(context);
                      }     
                      else {
                      showDialog(
                          context: context,
                          builder: (context) => PayModal(
                                selectedTableID: selectedTableID,
                                paxCount: pax,
                                selectedDiscount: result['discount'] ?? 0,
                                selectedServiceCharge: result['serviceCharge'] ?? 0,
                                selectedsenior:  result['seniorDiscount'] ?? 0,
                                totalAmount: result['total'] ?? 0,
            
                                vat: result['vat'] ?? 0,
                                vatExempt: result['vatExempt'] ?? 0,
                                lessVat: result['lessVat'] ?? 0,
                                vatSales: result['vatSales'] ?? 0,

                                selectedServerId: selectedServerId,
                                
                         onSubmit: (Map<String, double> result) {
                         print('Submitted MOPs: $result');
                                 
                        },
                       ),
                     );
                   }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white, // White tex
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('Pay', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                SizedBox(width: 10),
                // MASK AS PAID  BUTTON END

                // PAYLATER BUTTON
               Expanded(
                  child: ElevatedButton(
                    // 👇 Disable the button if selectedTableID is null or empty
                    onPressed: (selectedTableID == null || selectedTableID.toString().isEmpty)
                        ? null
                        : () {
                            final dynamic pax = int.tryParse(paxController.text) ?? 0;

                            if(selectedtableStatus == 0 && paxController.text.trim().isEmpty)
                              {
                               Flushbar(
                                  messageText: const Text(
                                    'Please Input No. of Pax',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  backgroundColor: Colors.pink,
                                  duration: Duration(seconds: 2),
                                  margin: EdgeInsets.symmetric(horizontal: 80),
                                  borderRadius: BorderRadius.circular(8),
                                  flushbarPosition: FlushbarPosition.TOP,
                                ).show(context);


                              }

                            else if (selectedtableStatus == 0 && selectedServerId == null)
                            {
                               Flushbar(
                                messageText: const Text(
                                  'Please Select Server',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.pink,
                                duration: Duration(seconds: 2),
                                margin: EdgeInsets.symmetric(horizontal: 80),
                                borderRadius: BorderRadius.circular(8),
                                flushbarPosition: FlushbarPosition.TOP,
                              ).show(context);
                            }
                           

                            else
                          {
                            showDialog(
                              context: context,
                              builder: (context) => PayLaterModal(
                                selectedTableID: selectedTableID,
                                paxCount: pax,
                                selectedDiscount: result['discount'] ?? 0,
                                selectedServiceCharge: result['serviceCharge'] ?? 0,
                                selectedsenior:  result['seniorDiscount'] ?? 0,
                                totalAmount: result['total'] ?? 0,

                                vat: result['vat'] ?? 0,
                                vatExempt: result['vatExempt'] ?? 0,
                                lessVat: result['lessVat'] ?? 0,
                                vatSales: result['vatSales'] ?? 0,

                                selectedServerId: selectedServerId,
                              




                                
                                onSubmit: (name, account, remarks) {
                                  print('Name: $name');
                                  print('Account: $account');
                                  print('Remarks: $remarks');
                                },
                              ),
                            );
                          }
                          },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text(
                          'Pay Later',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),  // PAYLATER BUTTON END
          

                
              ],
            ),
           
            SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async { 
               await widget.fetchMenus(); 
                Navigator.pop(context);
              },
              child: Text('Close'),
              style: ElevatedButton.styleFrom(minimumSize: Size.fromHeight(40)),
            ),
          ],
        ),
      ),  
    
  );
}

}

// --------------------- Table Selection Modal -------------------------

class YourTableSelectionModal extends StatelessWidget {
  final List<Map<String, dynamic>> tables;
  final void Function(dynamic tableName, dynamic tableID, dynamic tableStatus ) onTableSelected;


  const YourTableSelectionModal({
    Key? key,
    required this.tables,
    required this.onTableSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 16,
      child: Container(
        width: 350,
        height: 400,
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Material(
            elevation: 20, // Adjust for stronger shadow
            color: Colors.transparent, // Keep background clean
            child: Text('Select Client/Specialist',style: TextStyle(fontSize: 16,fontWeight: FontWeight.bold,
                color: Colors.black, ),),
                ),
            SizedBox(height: 12),
            Expanded(
              child: tables.isEmpty
                  ? Center(child: Text('No Client/Specialist available'))
                  : GridView.builder(
                      itemCount: tables.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 2.2,
                      ),
                     itemBuilder: (context, index) {
                        final table = tables[index];
                        final tableName = table['name'] ?? 'Table';
                        final tableID = table['id'] ?? 0;
                        final tableStatus = int.tryParse(table['status'].toString()) ?? 0;


                        Color backgroundColor = tableStatus == 1 ? Colors.red : Colors.green;

                        return ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: backgroundColor,
                            elevation: 5,
                            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                            textStyle: TextStyle(fontSize: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          onPressed: () {
                            onTableSelected(tableName, tableID, tableStatus);
                            Navigator.of(context).pop();
                          },
                          child: Text(
                              tableName,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}


class LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const LoadingOverlay({
    Key? key,
    required this.isLoading,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}


Future<Map<String, dynamic>> _submitPayLaterDetails(
  BuildContext context,
  String name, 
  String account, 
  String remarks, 
  dynamic selectedTableID,
  dynamic paxCount,

  dynamic selectedDiscount,
  dynamic selectedServiceCharge,
  dynamic selectedsenior,
  dynamic totalAmount,

  dynamic vat,
  dynamic vatExempt,
  dynamic lessVat,
  dynamic vatSales,

  dynamic selectedServerId
  ) async {

  final userId = globalUserData['cloud_id'].toString();
  final data = await AndroidBillingMethod.paylater(
  userId,
   name, 
   account, 
   remarks, 
   selectedTableID,
   paxCount,
   selectedDiscount,
   selectedServiceCharge,
   selectedsenior,
   totalAmount,
   vat,
   vatExempt,
   lessVat,
   vatSales,
   selectedServerId
    );

  if (data != null && data['message'] == 'success') {
    print('Pay Later details submitted successfully');
    Navigator.pop(context);
    return data; // ✅ return response
  } else {
    print('Failed to submit:');
    return data; // return even on failure so caller can handle
  }

}




class PayLaterModal extends StatefulWidget {
  final Function(String name, String account, String remarks) onSubmit;
  final dynamic selectedTableID; 
  final dynamic paxCount; 

  final dynamic selectedDiscount; 
  final dynamic selectedServiceCharge; 
  final dynamic selectedsenior; 
 

  final dynamic totalAmount; 

  final dynamic vat; 
  final dynamic vatExempt; 
  final dynamic lessVat; 
  final dynamic vatSales; 

   final dynamic selectedServerId; 

  const PayLaterModal({
    Key? key,
    required this.onSubmit,
    required this.selectedTableID,
    required this.paxCount,  

    required this.selectedDiscount, 
    required this.selectedServiceCharge, 
    required this.selectedsenior, 
    required this.totalAmount, 

    required this.vat, 
    required this.vatExempt, 
    required this.lessVat, 
    required this.vatSales, 

     required this.selectedServerId, 


  }) : super(key: key);

  @override
  _PayLaterModalState createState() => _PayLaterModalState();
}

class _PayLaterModalState extends State<PayLaterModal> {  
  final _nameController = TextEditingController();
  final _accountController = TextEditingController();
  final _remarksController = TextEditingController();
  late dynamic selectedTableID;
  late dynamic paxCount;

  late dynamic selectedDiscount;
  late dynamic selectedServiceCharge;
  late dynamic selectedsenior;
  late dynamic totalAmount;

  late dynamic vat;
  late dynamic vatExempt;
  late dynamic lessVat;
  late dynamic vatSales;

  late dynamic selectedServerId;

  @override
  void dispose() {
    _nameController.dispose();
    _accountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  @override
  void initState() {
  super.initState();
  selectedTableID = widget.selectedTableID;
  paxCount = widget.paxCount;

  selectedDiscount = widget.selectedDiscount;
  selectedServiceCharge = widget.selectedServiceCharge;
  selectedsenior = widget.selectedsenior;
  totalAmount = widget.totalAmount;

  vat = widget.vat;
  vatExempt = widget.vatExempt;
  lessVat = widget.lessVat;
  vatSales = widget.vatSales;

  selectedServerId = widget.selectedServerId;

}


void _submit() async {
  final name = _nameController.text.trim();
  final account = _accountController.text.trim();
  final remarks = _remarksController.text.trim();

  // Show confirmation dialog before API call
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Confirm Pay Later'),
      content: const Text('Are you sure you want to proceed with Pay Later?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );

  if (confirmed == true) {
   final result =  await _submitPayLaterDetails(
    context,
    name, 
    account, 
    remarks, 
    selectedTableID, 
    paxCount, 
    selectedDiscount,
    selectedServiceCharge,
    selectedsenior,
    totalAmount,

    vat,
    vatExempt,
    lessVat,
    vatSales,

    selectedServerId
    );
   

if (result != null && result['message'] == 'success') {
      widget.onSubmit(name, account, remarks);
      Navigator.of(context).pop(); // Close the modal
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Orders()));
      Future.delayed(Duration.zero, () {
        Flushbar(
          messageText: const Text(
            'Paylater Confirmed!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          margin: EdgeInsets.symmetric(horizontal: 80),
          borderRadius: BorderRadius.circular(8),
          flushbarPosition: FlushbarPosition.TOP,
        ).show(context);
      });
    }

    else {
        Flushbar(
            messageText: const Text(
              'Paylater Failed!',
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

  }
}


  @override
Widget build(BuildContext context) {
  return Dialog(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.8, // 80% of screen width
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _accountController,
              decoration: InputDecoration(labelText: 'Account/Phone Number'),
            ),
            TextField(
              controller: _remarksController,
              decoration: InputDecoration(labelText: 'Other Remarks'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submit,
              child: Text('Submit', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    ),
  );
}

}
