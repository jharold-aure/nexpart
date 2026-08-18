import 'package:flutter/material.dart';
import 'home_page.dart';
import 'orders.dart';
import 'tables.dart';
import 'transactions.dart';
import 'globals.dart';
import 'system-management/btsettings.dart';


import '/expenses/expenses.dart';

//stocks
import '/stocks/menu.dart';
import '/stocks/menucombo.dart';
import '/stocks/raw.dart';  //5-17
import '/stocks/portion.dart';  //5-23
//stocks end 

// system management
import '/staff-management/position.dart';
import '/staff-management/staff.dart';
import '/system-management/menucategory.dart';
import '/system-management/department.dart';
import '/system-management/tablelist.dart';
import 'system-management/users.dart';
import 'system-management/system_settings.dart';
import '/system-management/expenses_category.dart';
import '/system-management/rawcategory.dart';  // 5-17
// system management end

//audit
import '/stocks_audit/inventory_audit.dart';
//stocks end 



//report
import 'report/sales.dart';
import 'report/menu_currentstocks.dart';
import 'report/expenses_rp.dart';
import 'globals.dart';
//report end


import '/app/app_manual.dart';




class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  bool _systemExpanded = false;
  bool _staffExpanded = false;
  bool _reportExpanded = false;





  void _logout(BuildContext context) {
    globalUsername = '';
    globalID = '';
    globalUserData = {};
    globalToken = '';
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  Widget _menuCard({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Icon(icon, size: 28, color: iconColor ?? Colors.blue),
        title: Text(label, style: const TextStyle(fontSize: 16)),
        onTap: onTap,
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _userHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 26,
            backgroundColor: Colors.blueAccent,
            child: Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              globalUserData['username'] ?? 'User',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(  
      backgroundColor: Colors.grey[300], 
      child: SafeArea(
        child: Column(
          children: [
            _userHeader(),
            Expanded(
              child: ListView(
                children: [
                    if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                  _sectionHeader('Main', Icons.dashboard),
                   if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                  _menuCard(
                    icon: Icons.shopping_cart,
                    label: 'Ticket/Jobs',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => Orders()));
                    },
                  ),
                  if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                  _menuCard(
                    icon: Icons.person,
                    label: 'Client/Specialist',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => Tables()));
                    },
                  ),
                   if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                  _menuCard(
                    icon: Icons.receipt_long,
                    label: 'Transactions',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => Transaction()));
                    },
                  ),
                  
                
              //     _menuCard(
              //       icon: Icons.restaurant_menu,
              //       label: 'Menu',
              //       onTap: () {
              //         Navigator.pop(context);
              //         Navigator.pushReplacement(context,
              //         MaterialPageRoute(builder: (_) => MenuCombo()));
              //       },
              //     ),
              
              //     _menuCard(
              //       icon: Icons.inventory,
              //       label: 'Inventory',
              //       onTap: () {
              //         Navigator.pop(context);
              //         Navigator.pushReplacement(context,
              //             MaterialPageRoute(builder: (_) => MenuList()));
              //       },
              //     ),

               if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                  _menuCard(
                    icon: Icons.money_off,
                    label: 'Expenses',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => Expenses()));
                    },
                  ),
                      _menuCard(
                    icon: Icons.money_off,
                    label: 'Audit',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                          MaterialPageRoute(builder: (_) => InventoryAudit()));
                    },
                  ),

                 _sectionHeader('Stocks', Icons.bar_chart),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        title: const Text(
                          "Stocks",
                          style: TextStyle(fontSize: 12),
                        ),
                        leading: const Icon(Icons.analytics),
                        trailing: Icon(
                          _reportExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                        ),
                        initiallyExpanded: _reportExpanded,
                        onExpansionChanged: (expanded) {
                          setState(() => _reportExpanded = expanded);
                        },
                        children: [
                                // if (globalUserData['role'] == 2 || globalUserData['role'] == 1 ||  globalUserData['role'] == 3) 
                                //   ListTile(
                                //   leading: const Icon(Icons.call_split, color: Colors.blue),
                                //   title: const Text('Portion'),
                                //   onTap: () {
                                //     Navigator.pop(context);
                                //     Navigator.pushReplacement(
                                //         context, MaterialPageRoute(builder: (_) => Portion()));
                                //   },
                                // ),   
                               ListTile(
                              leading: const Icon(Icons.restaurant_menu, color: Colors.blue),
                              title: const Text('Combo'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context, MaterialPageRoute(builder: (_) => MenuCombo()));
                              },
                            ),   


                               ListTile(
                              leading: const Icon(Icons.inventory, color: Colors.blue),
                              title: const Text('Item'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context, MaterialPageRoute(builder: (_) => MenuList()));
                              },
                            ),   



             
                            //  ListTile(
                            //   leading: const Icon(Icons.request_quote, color: Colors.blue),
                            //   title: const Text('Raw Materials'),
                            //   onTap: () {
                            //     Navigator.pop(context);
                            //     Navigator.pushReplacement(
                            //         context, MaterialPageRoute(builder: (_) => RawList()));
                            //   },
                            // ),         
                                                        
                        ],
                      ),
                    ),
                  ),



                  // if (globalUserData['role'] == 1) 
                  // // staff management
                  //  _sectionHeader('Staff', Icons.manage_accounts),
                  //  if (globalUserData['role'] == 1) 
                  //   Padding(
                  //   padding:
                  //       const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  //   child: Card(
                  //     elevation: 1,
                  //     shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12)),
                  //     child: ExpansionTile(
                  //       title: const Text(
                  //         "Staff Management",
                  //         style: TextStyle(fontSize: 12),
                  //       ),
                  //       leading: const Icon(Icons.manage_accounts),
                  //       trailing: Icon(
                  //         _staffExpanded
                  //             ? Icons.expand_less
                  //             : Icons.expand_more,
                  //       ),
                  //       initiallyExpanded: _staffExpanded,
                  //       onExpansionChanged: (expanded) {
                  //         setState(() => _staffExpanded = expanded);
                  //       },
                  //       children: [
                  //         ListTile(
                  //             leading: const Icon(Icons.people, color: Colors.blue),
                  //             title: const Text('Staff Members'),
                  //             onTap: () {
                  //               Navigator.pop(context);
                  //               Navigator.pushReplacement(
                  //                   context, MaterialPageRoute(builder: (_) => StaffList()));
                  //             },
                  //           ),
                  //        ListTile(
                  //         leading: const Icon(Icons.work_outline, color: Colors.blue),
                  //         title: const Text('Staff Positions'),
                  //         onTap: () {
                  //           Navigator.pop(context);
                  //           Navigator.pushReplacement(
                  //               context, MaterialPageRoute(builder: (_) => PositionList()));
                  //         },
                  //       ),

                          
                         
                  //       ],
                  //     ),
                  //   ),
                  // ),




                 if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                          // system management
                  _sectionHeader('System', Icons.settings),
                    if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        title: const Text(
                          "System Management",
                          style: TextStyle(fontSize: 12),
                        ),
                        leading: const Icon(Icons.settings),
                        trailing: Icon(
                          _systemExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                        ),
                        initiallyExpanded: _systemExpanded,
                        onExpansionChanged: (expanded) {
                          setState(() => _systemExpanded = expanded);
                        },
                        children: [
                          // if (globalUserData['role'] == 1) 
                          // ListTile(
                          //   leading: const Icon(Icons.account_circle, color: Colors.blue),
                          //   title: const Text('Users'),
                          //   onTap: () {
                          //     Navigator.pop(context);
                          //     Navigator.pushReplacement(
                          //         context,
                          //         MaterialPageRoute(
                          //             builder: (_) => UserList()));
                          //   },
                          // ),
                         if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                          ListTile(
                            leading: const Icon(Icons.category, color: Colors.blue),
                            title: const Text('Item Category'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => MenuCategory()));
                            },
                          ),
                           if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                            // ListTile(
                            //   leading: const Icon(Icons.category, color: Colors.blue),
                            //   title: const Text('Raw Category'),
                            //   onTap: () {
                            //     Navigator.pop(context);
                            //     Navigator.pushReplacement(
                            //         context,
                            //         MaterialPageRoute(
                            //             builder: (_) => RawCategory()));
                            //   },
                            // ),
                        //  if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                        //   ListTile(
                        //     leading: const Icon(Icons.apartment, color: Colors.blue),
                        //     title: const Text('Department'),
                        //     onTap: () {
                        //       Navigator.pop(context);
                        //       Navigator.pushReplacement(
                        //           context,
                        //           MaterialPageRoute(
                        //               builder: (_) => Department()));
                        //     },
                        //   ),
                          //  if (globalUserData['role'] == 1) 
                          // ListTile(
                          //   leading: const Icon(Icons.style, color: Colors.blue),
                          //   title: const Text('Expenses Category'),
                          //   onTap: () {
                          //     Navigator.pop(context);
                          //     Navigator.pushReplacement(
                          //         context,
                          //         MaterialPageRoute(
                          //             builder: (_) => ExpensesCategory()));
                          //   },
                          // ),
                          if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                          ListTile(
                            leading: const Icon(Icons.person, color: Colors.blue),
                            title: const Text('Client/Specialist List'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => TablesList()));
                            },
                          ),
                          
                          
                          ListTile(
                            leading: const Icon(Icons.bluetooth, color: Colors.blue),
                            title: const Text('Bluetooth Settings'),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          BluetoothPrinterSettingsPage()));
                            },
                          ),

                          //    ListTile(
                          //   leading: const Icon(Icons.settings_input_component , color: Colors.blue),
                          //   title: const Text('App Settings'),
                          //   onTap: () {
                          //     Navigator.pop(context);
                          //     Navigator.pushReplacement(
                          //         context,
                          //         MaterialPageRoute(
                          //             builder: (_) =>
                          //                 SettingsPage()));
                          //   },
                          // ),
                        ],
                      ),
                    ),
                  ),

              // if (globalUserData['role'] == 1) 
                 _sectionHeader('Report', Icons.bar_chart),
              //  if (globalUserData['role'] == 1) 
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                      child: ExpansionTile(
                        title: const Text(
                          "Report",
                          style: TextStyle(fontSize: 12),
                        ),
                        leading: const Icon(Icons.analytics),
                        trailing: Icon(
                          _reportExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                        ),
                        initiallyExpanded: _reportExpanded,
                        onExpansionChanged: (expanded) {
                          setState(() => _reportExpanded = expanded);
                        },
                        children: [
                            if (globalUserData['role'] == 2 || globalUserData['role'] == 1) 
                          ListTile(
                              leading: const Icon(Icons.point_of_sale, color: Colors.blue),
                              title: const Text('Sales'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context, MaterialPageRoute(builder: (_) => SalesReport()));
                              },
                            ),
                              ListTile(
                              leading: const Icon(Icons.inventory_2, color: Colors.blue),
                              title: const Text('Current Stocks'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context, MaterialPageRoute(builder: (_) => MenuCurrentStockReport()));
                              },
                            ),   
                              if (globalUserData['role'] == 2 || globalUserData['role'] == 1)   
                             ListTile(
                              leading: const Icon(Icons.request_quote, color: Colors.blue),
                              title: const Text('Expenses'),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.pushReplacement(
                                    context, MaterialPageRoute(builder: (_) => ExpensesReport()));
                              },
                            ),                                     
                        ],
                      ),
                    ),
                  ),
                if (globalUserData['role'] == 1) 
                 _sectionHeader('App', Icons.phone_iphone),
                   if (globalUserData['role'] == 1) 
                _menuCard(
                    icon: Icons.settings_input_component,
                    label: 'App Settings',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => SettingsPage()));
                    },
                  ),
                  _menuCard(
                    icon: Icons.picture_as_pdf,
                    label: 'App Manual',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(context,
                      MaterialPageRoute(builder: (_) => PdfViewerPage()));
                    },
                  ),





                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: GestureDetector(
                onTap: () => _logout(context),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text("Logout",
                          style: TextStyle(
                              fontSize: 16,
                              color: Colors.red,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
