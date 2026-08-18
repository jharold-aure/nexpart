import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:my_app/app_drawer.dart';
import 'package:my_app/helpers/report_db.dart';
import 'package:my_app/print/print_current_stocks.dart';

class MenuCurrentStockReport extends StatefulWidget {
  const MenuCurrentStockReport({super.key});

  @override
  _MenuCurrentStockReportState createState() => _MenuCurrentStockReportState();
}

class _MenuCurrentStockReportState extends State<MenuCurrentStockReport> {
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
    final data = await ReportDb.menu_currentstocks(currentPage, limit: itemsPerPage);
    if (data.isNotEmpty) {
      setState(() {
        menu = List<Map<String, dynamic>>.from(data['menus']);
        totalItems = data['total'] as int;
        settings = data['settings'];
        invSettings = settings['is_inv'].toString();
      });
    } else {
      setState(() {
        menu = [];
      });
    }
  }

Future<void> getfilterMenusSearch(String? query) async {

  final data = await ReportDb.getMenusSearch(query);
  final menusList = List<Map<String, dynamic>>.from(data['menus'] ?? []);
  final totalCount = data['total'] ?? 0;

    setState(() {
      menu = List<Map<String, dynamic>>.from(data['menus']);
      totalItems = data['total'] as int;
      currentPage = 1;

      if(menusList.isEmpty){
      itemsPerPage =  20;
      }else{
        itemsPerPage =  int.tryParse(totalCount.toString()) ?? 0;
      }
     
    });
  
}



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
            'Current Stocks',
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
            IconButton(
              icon: const Icon(Icons.print, color: Colors.white),
              onPressed: () async {
                await Print.print_currentstocks(context);
              },
            ),
          ],
        ),
        drawer: const AppDrawer(),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: invSettings == '1'
              ? Column(

                    children: [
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
                                      await _getData(); 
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
                        itemCount: currentItems.length,
                        itemBuilder: (context, index) {
                          final item = currentItems[index];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: ListTile(
                              leading: const Icon(Icons.inventory_2, color: Colors.blue),
                              title: Text(
                                item['name'] ?? 'Unnamed',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                "${item['quantity'] ?? 0}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepOrange,
                                ),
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
    );
  }
}
