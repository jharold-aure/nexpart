import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/app_drawer.dart';
import 'package:my_app/helpers/portion_db.dart';
import 'package:my_app/print/print_current_stocks.dart';

class Portion extends StatefulWidget {
  const Portion({super.key});

  @override
  _PortionState createState() => _PortionState();
}

class _PortionState extends State<Portion> {
  List<Map<String, dynamic>> menu = [];
  dynamic settings = {};
  String? invSettings;

  int currentPage = 1;
  int itemsPerPage = 20;
  int totalItems = 0;

  bool isLoading = false;
  TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> get filteredData => menu;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  Future<void> _getData() async {
    final data = await PortionDB.data(currentPage, limit: itemsPerPage);
    if (data.isNotEmpty) {
      setState(() {
        menu = List<Map<String, dynamic>>.from(data['data']);
        totalItems = data['total'] as int;
        settings = data['settings'];
        invSettings = settings['is_inv'].toString();
      });
      print('$menu');
    } else {
      setState(() {
        menu = [];
      });
    }
  }

// Future<void> getfilterMenusSearch(String? query) async {

//   final data = await PortionDB.getMenusSearch(query);
//   final menusList = List<Map<String, dynamic>>.from(data['menus'] ?? []);
//   final totalCount = data['total'] ?? 0;
//     setState(() {
//       menu = List<Map<String, dynamic>>.from(data['menus']);
//       totalItems = data['total'] as int;
//       currentPage = 1;

//       if(menusList.isEmpty){
//       itemsPerPage =  20;
//       }else{
//         itemsPerPage =  int.tryParse(totalCount.toString()) ?? 0;
//       }
     
//     });
  
// }



  @override
  Widget build(BuildContext context) {
    final currentItems = filteredData
        .skip((currentPage - 1) * itemsPerPage)
        .take(itemsPerPage)
        .toList();

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: Colors.grey[300],
        appBar: AppBar(
          title: const Text(
            'Portions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: Builder(
            builder: (context) => InkWell(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: const Icon(Icons.menu),
            ),
          ),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          actions: [
            // IconButton(
            //   icon: const Icon(Icons.print, color: Colors.white),
            //   onPressed: () async {
            //     await Print.print_currentstocks(context);
            //   },
            // ),
          ],
        ),
        drawer: const AppDrawer(),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: invSettings == '1'
              ? Column(
                    children: [ 
                   Expanded(
                      child: ListView.builder(
                        itemCount: currentItems.length,
                        itemBuilder: (context, index) {
                          final item = currentItems[index];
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
                                              'RW - ${item['raw_name']}',
                                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),

                                        //  Expanded(
                                        //     flex: 6,
                                        //     child: Text(
                                        //       '->',
                                        //       style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                        //       overflow: TextOverflow.ellipsis,
                                        //     ),
                                        //   ),


                                          Text(
                                            '${item['menu_name']}',
                                             style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                            overflow: TextOverflow.ellipsis,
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
                                               '${item['raw_quantity']} ${item['raw_unit']}',
                                               style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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
                                                '${item['por_quantity']} ea',
                                                 style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                              overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                     Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            flex: 6,
                                            child: Text(
                                              '${item['user_name']}',
                                               style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),


                                          Text(
                                            '${item['created_at']}',
                                              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                              overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),

                                    ],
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
                          onTap: currentPage > 1
                              ? () async {
                                  setState(() => isLoading = true);
                                  currentPage--;
                                  await _getData();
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
                                  const BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(1, 2)),
                              ],
                            ),
                            child: const Text(
                              'Previous',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Page $currentPage of ${(totalItems / itemsPerPage).ceil()}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: (currentPage * itemsPerPage) < totalItems
                              ? () async {
                                  setState(() => isLoading = true);
                                  currentPage++;
                                  await _getData();
                                  setState(() => isLoading = false);
                                }
                              : null,
                          child: Container(
                            width: 80,
                            height: 35,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (currentPage * itemsPerPage) < totalItems
                                  ? Colors.blue
                                  : Colors.grey,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                if ((currentPage * itemsPerPage) < totalItems)
                                  const BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                      offset: Offset(1, 2)),
                              ],
                            ),
                            child: const Text(
                              'Next',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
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
                            "Please turn ON inventory to view this.",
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
    );
  }
}
