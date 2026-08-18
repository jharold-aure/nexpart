import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_drawer.dart';
import 'constants.dart';
import 'package:flutter/services.dart';
import 'widget/modals.dart';
import 'print/print.dart'; 
import 'print/print_bill.dart';
import 'globals.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:another_flushbar/flushbar.dart';


import 'package:my_app/widget/global_functions.dart';
// localdatabase
import 'package:my_app/helpers/pos_table_db.dart';
import 'package:my_app/helpers/androidPOS_db.dart';
import 'package:my_app/helpers/billing_modifiers_db.dart';
import 'package:my_app/helpers/pos_paidorunpaid_db.dart';
import 'package:intl/intl.dart';
class Tables extends StatefulWidget {
  @override
  _TablesState createState() => _TablesState();
}

class _TablesState extends State<Tables> {
  List<Map<String, dynamic>> table = [];
  dynamic isLoading = true;

  dynamic? paidsales;
  dynamic? unpaidsales;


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





  Future<void> fetchtable() async {
    try {
  //     final res = await http.get(Uri.parse('$baseUrl/table').replace(queryParameters: {
  //     'userid': globalUserData['id'].toString(),
  // }));
  //     if (res.statusCode == 200) 
  //     {
  //       final data = json.decode(res.body);


  final data = await POSTables_DB.get_table();
      if (data.isNotEmpty) {
          setState(() {
          table = data;
          // paidsales = data['paid'] ?? '0';
          // unpaidsales = data['unpaid'] ?? '0';
          isLoading = false;
        });
      } else {
        _handleFetchError();
      }
    } catch (e) {
      _handleFetchError();
    }
  }

  void _handleFetchError() {
    setState(() {
      table = [];
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchtable();
    getpaid_unpaid();
  }

  @override
  Widget build(BuildContext context) {
    dynamic screenWidth = MediaQuery.of(context).size.width;
    dynamic crossAxisCount = screenWidth < 600 ? 5 : 7;

    return WillPopScope(
   onWillPop: () async => false, 
   
    child: Scaffold(
    backgroundColor: Colors.grey[300], 
    appBar: AppBar(
      title: const Text(
        'Client/Specialist',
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
    drawer: const AppDrawer(),



      //   floatingActionButton: Padding(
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

      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : table.isEmpty
              ? Center(child: Text('No tables found'))
              : Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1,
                    ),
                    itemCount: table.length,
                    itemBuilder: (context, index) {
                      final tableItem = table[index];
                      final status = tableItem['status'];
                      final bool isOccupied = status != null && status.toString() == '1';
                      final boxColor = isOccupied ? Colors.red : Colors.green;

                      return GestureDetector(
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => TableModal(
                              tableID: tableItem['cloud_id'],
                              tableName: tableItem['name'],
                              tableStatus: tableItem['status'],
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: boxColor,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 4,
                                offset: Offset(2, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(8),
                          child: Center(
                            child: Text(
                              tableItem['name'] ?? 'No Name',
                              style: TextStyle(fontSize: 10, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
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




class TableModal extends StatefulWidget {
  final dynamic tableID;
  final dynamic tableName;
  final dynamic tableStatus;

  const TableModal({super.key, required this.tableID, required this.tableName, required this.tableStatus});

  @override
  State<TableModal> createState() => _TableModalState();
}

class _TableModalState extends State<TableModal> {
  dynamic isLoading = true;
  List<Map<String, dynamic>> ordered = [];
  dynamic trans;
 
  dynamic selectedsenior;
  dynamic selectedDiscount;
  dynamic selectedSC;
  dynamic transactionId; 
  dynamic tableID = 0; 
  dynamic numberofpax = 0;
  

  Map<dynamic, bool> checkedItems = {};
  Map<dynamic, bool> checkedItemsPWD = {};
  bool isVatChecked = false;

  dynamic? settings;
  dynamic? settingstax;



    Map<String,dynamic> item = {}; 
    double currentQty = 0.0;
    double totalamount = 0.0;
    double eachprice = 0.0;
 
  final TextEditingController paxController = TextEditingController(text: '1');

  bool _isExpanded = true;


  @override
  void initState() {
    super.initState();
    fetchData();
  }

Future<void> fetchData() async {
  //   final uri = Uri.parse('$baseUrl/ordereditem')
  //       .replace(queryParameters: {
  //     'tableID': widget.tableID.toString(),
  //   });

  //   final res = await http.get(uri);
  //   if (res.statusCode == 200)
        // final data = json.decode(res.body);
      final data = await POSTables_DB.ordereditem(widget.tableID.toString());
      if (data != null && data['message'] == 'success'){       
      ordered = (data['ordered'] as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
      trans = data['trans'] ?? {};


      selectedsenior = double.tryParse(trans['customer_with_discount'].toString()) ?? 0.0;
      selectedDiscount = double.tryParse(trans['owner_discount_percent'].toString()) ?? 0.0;
      selectedSC = double.tryParse(trans['sc_percent'].toString()) ?? 0.0;
      transactionId = int.tryParse(trans['id'].toString()) ?? 0.0;
      tableID = int.tryParse(trans['table_id'].toString()) ?? 0;
      numberofpax = int.tryParse(trans['total_customer'].toString()) ?? 0;

      settingstax = int.tryParse(trans['is_vat'].toString()) ?? 0;
      isVatChecked = settingstax == 1;

      //  if (settingstax == 1)
      //  {
      //   isVatChecked = true;
      //  }
      //  else
      //  {
      //    isVatChecked = false;
      //  }
      
    
      

      setState(() {
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }


Future<void> _sendsettingstaxToAPI(bool isChecked, dynamic transactionId) async {
    setState(() => isLoading = true);
  // final url = Uri.parse('$baseUrl/settingstax').replace(queryParameters: {
  //   'isChecked': isChecked.toString(),
  //    'transactionId': transactionId.toString(),
  // });

  //   final response = await http.get(url);
  //   if (response.statusCode == 200) 
    
    final data = await Billing_modifier_DB.settingstax(isChecked, '', transactionId);
    if (data != null && data['message'] == 'success') {
      print("Success");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}


Future<void> _sendCheckedStatusToAPI(dynamic itemId, bool isChecked, String source, dynamic transactionId) async {
    setState(() => isLoading = true);
       final data = await AndroidPOStDb.complementary(itemId, isChecked, source, transactionId);
    if (data != null && (data['message'] == 'success')) {
      print(" $itemId, $isChecked");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}

Future<void> _sendCheckedtoPWD(dynamic itemId, bool isChecked, String source, dynamic transactionId) async {
    setState(() => isLoading = true);
       final data = await AndroidPOStDb.pwdDiscount(itemId, isChecked, source, transactionId);
    if (data != null && (data['message'] == 'success')) {
      print(" $itemId, $isChecked");
    } else {
      print(" error ");
    }
      setState(() => isLoading = false);
}


Future<void> _openTable(dynamic tableID) async {
    setState(() => isLoading = true);
  //  final url = Uri.parse('$baseUrl/opentable').replace(queryParameters: {
  //   'tableID': tableID.toString(),
  // });

  // final response = await http.get(url);
  //   if (response.statusCode == 200) 
    final data = await POSTables_DB.opentable(tableID);
      if (data != null && data['message'] == 'success') {
      print(" $tableID");
    } else {
      print(" $tableID ");
    }
      setState(() => isLoading = false);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Tables()));
}

  





Future<void> _updateQuantity(int id, String action, dynamic transactionId) async {
  setState(() => isLoading = true);
  // final uri = Uri.parse('$baseUrl/updateTableQuantity')
  //     .replace(queryParameters: {
  //       'id': id.toString(), 
  //       'action': action,
  //       'transactionId': transactionId.toString(),
  //       });

  
  //   final response = await http.get(uri);
  //   if (response.statusCode == 200) 
  final data = await POSTables_DB.updateTableQuantity(id, action, transactionId);
  if (data != null && data['message'] == 'sucess'){
      print("success");
    } else {
      print("failed");
    }
     setState(() => isLoading = false);
 
}

 Future<int?> verifycode(BuildContext context) {
      TextEditingController securtycode = TextEditingController();

          return showDialog<int>(
            context: context,
            builder: (_) => AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text(
                'Enter Security Code',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: TextField(
                controller: securtycode,
                decoration: InputDecoration(
                  labelText: 'Security Code',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('Cancel'),
                  onPressed: () => Navigator.pop(context,3),
                ),
                ElevatedButton(
                  child: const Text('Submit'),
                  onPressed: () async {
                    final code = securtycode.text.trim();
                    if (code.isNotEmpty) {
                    final res =  await POSTables_DB.checkcode(code);
                      if (res == 1){
                        Navigator.pop(context, 1);
                      }
                      else{
                        Navigator.pop(context, 2); 
                      }                                     
                    }
                  },
                ),
              ],
            ),
          );
        }

Future<void> changeQuantity(dynamic itemId, String action, dynamic transactionId) async {
  if (action == 'decrease') {
    setState(() {
      item = ordered.firstWhere((item) => item['id'] == itemId);
      currentQty = double.tryParse(item['quantity'].toString()) ?? 1;
      totalamount = double.tryParse(item['amount'].toString()) ?? 0;
      eachprice = double.tryParse(item['price'].toString()) ?? 0;
      });

       if (currentQty > 1) {
          final checkcode = await verifycode(context);
            if(checkcode == 1){
            setState(() {
            item['quantity'] = currentQty - 1;
            item['amount'] = totalamount - eachprice;    
            });
            _updateQuantity(itemId, action, transactionId);
            await showSuccess(context, 'Item Reduced!'); 
            }else if(checkcode == 3){
             
            } else{
            await showError(context, 'Invalid Code!'); 
            }
        }else{    
         print('Remaning Quantity is 1');
      }       
    
  
  } else if (action == 'remove') {
   
        final checkcode = await verifycode(context);
        if(checkcode == 1){
        setState(() {
          ordered.removeWhere((item) => item['id'] == itemId);
          print("Ordered length: ${ordered.length}");
        });
        _updateQuantity(itemId, action, transactionId);
         await showSuccess(context, 'Item Removed!'); 
        }else if(checkcode == 3){
        
        } else{
          await showError(context, 'Invalid Code!'); 
      }

  }

  
}



Future<void> _transfertablenow(dynamic? selectable, dynamic? tranid)  async {
   final data = await POSTables_DB.transfer_table_now(selectable, tranid);

if (data['message'] != null && data['message'] == 'success'){
  Navigator.pop(context); 
  Future.delayed(Duration(milliseconds: 100), () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Tables()),
    );

    Flushbar(
      messageText: Text(
        'Transfer Successfully',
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
      messageText: Text(
        'Transfer Failed, Something Went Wrong!',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: Colors.green,
      duration: Duration(seconds: 2),
      margin: EdgeInsets.symmetric(horizontal: 80),
      borderRadius: BorderRadius.circular(8),
      flushbarPosition: FlushbarPosition.TOP,
    ).show(context);
    }
}



void _transfertable(BuildContext context, dynamic tranid) async {
  final data = await POSTables_DB.get_available_table();

  if (data.isEmpty) {
     Flushbar(
      messageText: Text(
        'No Table Available',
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

  final List<Map<String, dynamic>> tablelist = data;

  String? selectable;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Text(
              'Transfer Table',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Please select a table:'),
                const SizedBox(height: 10),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectable,
                      hint: Text('Select Table'),
                      isExpanded: true,
                      items: tablelist.map<DropdownMenuItem<String>>((table) {
                        return DropdownMenuItem<String>(
                          value: table['id'].toString(),
                          child: Text(table['name'], style: TextStyle(fontSize: 12)),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectable = newValue;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () async {
                  if (selectable != null) {
                    await _transfertablenow(selectable, tranid);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Please select a table')),
                    );
                  }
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
















  //-----------------------------compute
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

  for (var item in ordered) {
    final dynamic itemId = item['id'];
    if ((checkedItems[itemId] ?? (item['type'] == 1)) == true) continue;

    final price = double.tryParse(item['price'].toString()) ?? 0.0;
    final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
    subtotal += price * quantity;
  }
  final sccheck = tableID;
  final noOfPax = numberofpax ?? 0;
  final selectsenior = selectedsenior ?? 0;

  final discountRate = (selectedDiscount ?? 0.0) / 100;
  discount = discountRate * subtotal;

  final bool isVat = isVatChecked ?? (settingstax == "1");

  if (sccheck != 1) {
    scRate = (selectedSC ?? 0.0) / 100;
  }

  


if (isVat) {
    // VAT computation
    net = ((subtotal- discount) / 1.12); 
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
    net = subtotal - discount;  // 342
    seniorDiscount = (noOfPax == 0) ? 0.0 : (0.2 * selectsenior) * (net / noOfPax);  //34.2
    serviceCharge = subtotal * scRate;  //38  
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



//---------------------------------

  double getSubtotal() {
  double subtotal = 0.0;

  for (var item in ordered) {
     final dynamic itemId = item['id'];
   if ((checkedItems[itemId] ?? (item['type'] == 1)) == true) continue;
    final price = double.tryParse(item['amount'].toString()) ?? 0;
    final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
    subtotal += price * quantity;
  
  }
  return subtotal;
}

  double getvat() {
   final vat = getSubtotal();
    return vat * (1 - 1 / 1.2); // 20% VAT
}

getsenior() {
  dynamic seniorval = 0;
  seniorval = selectedsenior ?? 0;
  return seniorval;
}


  getDiscountDisplay() {
  double getDiscountDisplay = 0;
  getDiscountDisplay = selectedDiscount  ?? 0;
  return getDiscountDisplay;
}

getSCDisplay() {
  double getsc = 0;
  getsc =  selectedSC  ?? 0;
  return getsc;
}






@override
Widget build(BuildContext context) {
  final result = computeAll();

  return Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    elevation: 3,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 420,
        maxHeight: ordered.isNotEmpty ? 700 : 300, 
      ),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔹 Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.tableName,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      if (ordered.isNotEmpty)
                        Row(
                          children: [
                            FilledButton.icon(
                              icon: const Icon(Icons.payments, size: 14),
                              label: const Text("Paid", style: TextStyle(fontSize: 11)),
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.green,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                minimumSize: const Size(0, 0),
                              ),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => PaymentModal(
                                    selectedTableID: tableID.toString(),
                                    transactionId: transactionId,
                                    totalAmount: result['total'] ?? 0,
                                    onSubmit: (Map<String, double> result) {
                                      print('Submitted MOPs: $result');
                                    },
                                  ),
                                );
                              },
                            ),
                            const SizedBox(width: 6),
                            OutlinedButton.icon(
                              icon: isLoading
                                  ? const SizedBox(
                                      height: 12,
                                      width: 12,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                                    )
                                  : const Icon(Icons.print, size: 14),
                              label: const Text("Bill", style: TextStyle(fontSize: 11)),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                minimumSize: const Size(0, 0),
                              ),
                              onPressed: isLoading
                                  ? null
                                  : () async {
                                      setState(() => isLoading = true);
                                      try {
                                        await PrinterBillService.printbillReceipt(context, tableID);
                                      } catch (e) {
                                        print("Print failed: $e");
                                      } finally {
                                        setState(() => isLoading = false);
                                      }
                                    },
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // 🔹 Transaction Info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Text(
                        (ordered.isNotEmpty && trans?['number'] != null)
                            ? '${trans!['number']}'
                            : 'No Transaction',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: trans?['status'] == 'UNPAID'
                              ? Colors.red[100]
                              : trans?['status'] == 'PAID'
                                  ? Colors.green[100]
                                  : Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          trans?['status'] ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: trans?['status'] == 'UNPAID'
                                ? Colors.red
                                : trans?['status'] == 'PAID'
                                    ? Colors.green
                                    : Colors.black,
                          ),
                        ),
                        
                      ),

                   
                    //  if (trans?['number'] != null)
                    //   IconButton(
                    //     icon: Icon(Icons.swap_horiz, color: Colors.blue, size: 24), // smaller size
                    //     onPressed: () {
                    //       final tranid = trans['id'];
                    //       _transfertable(context, tranid);
                    //     },
                    //     padding: EdgeInsets.zero,       // remove extra padding
                    //     constraints: BoxConstraints(),  // remove default min size
                    //   )


                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1),
                 if (trans?['number'] != null)
                  // Padding(
                  //   padding: EdgeInsets.only(left: 17), // left margin
                  //   child: Row(
                  //     mainAxisAlignment: MainAxisAlignment.start,
                  //     children: [
                  //       Icon(Icons.card_giftcard, size: 18, color: Colors.pink),
                  //       SizedBox(width: 6), // spacing between icons
                  //       Icon(Icons.wheelchair_pickup, size: 18, color: Colors.blue),
                  //     ],
                  //   ),
                  // ),


                // 🔹 Orders List
                Expanded(
                  child: ordered.isEmpty
                      ? const Center(child: Text('No items ordered.'))
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: ordered.length,
                          itemBuilder: (context, index) {
                            final item = ordered[index];
                            final name = item['menu_name'] ?? 'Unknown Item';
                            final itemId = item['id'];
                            final quantity = double.tryParse(item['quantity'].toString()) ?? 0;
                            final price = double.tryParse(item['price'].toString()) ?? 0;
                            final totalPrice = quantity * price;

                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              child: Card(
                                margin: EdgeInsets.zero,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0.5,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                         mainAxisSize: MainAxisSize.min,
                                           crossAxisAlignment: CrossAxisAlignment.center,
                                       children: [
                                    SizedBox(
                                      width: 23,  // ⬅️ make checkbox smaller
                                      height: 23,
                                      child: Checkbox(
                                        value: checkedItems[itemId] ?? (item['type'] == 1),
                                        onChanged: (bool? value) {
                                          setState(() {
                                            checkedItems[itemId] = value ?? false;
                                          });
                                          _sendCheckedStatusToAPI(itemId, value ?? false, 'table', transactionId);
                                        },
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // remove extra padding
                                        visualDensity: VisualDensity.compact, // tighter layout
                                      ),
                                    ),
                                      // SizedBox(
                                      //   width: 23,  // ⬅️ make checkbox smaller
                                      //   height: 23,
                                      //   child: Checkbox(
                                      //     value: checkedItemsPWD[itemId] ?? (item['is_pwd'] == 1),
                                      //     onChanged: (bool? value) {
                                      //       setState(() {
                                      //         checkedItemsPWD[itemId] = value ?? false;
                                      //       });
                                      //       _sendCheckedtoPWD(itemId, value ?? false, 'table', transactionId);
                                      //     },
                                      //     materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, // remove extra padding
                                      //     visualDensity: VisualDensity.compact, // tighter layout
                                      //   ),
                                      // ),

                                    
                                    const SizedBox(width: 6), // ⬅️ small spacing between checkbox and text
                                    Expanded(
                                      child: Text(
                                        name,
                                        style: const TextStyle(fontSize: 15),
                                         overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      '₱${totalPrice.toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ],

                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text('Qty: ${quantity.toStringAsFixed(2)}',
                                                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                            Row(
                                              children: [
                                                // if (globalUserData['role'] == 2 || globalUserData['role'] == 1)
                                                  InkWell(
                                                    onTap: () => changeQuantity(item['id'], 'decrease', transactionId),
                                                    borderRadius: BorderRadius.circular(6), // ripple matches background
                                                    child: Container(
                                                      width: 34,
                                                      height: 28,
                                                      decoration: BoxDecoration(
                                                        color: Colors.blue.withOpacity(0.1), // light bg color
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: const Icon(Icons.remove_circle, size: 18, color: Colors.blue),
                                                    ),
                                                  ),
                                                const SizedBox(width: 6), // spacing between buttons
                                                // if (globalUserData['role'] == 2 || globalUserData['role'] == 1)
                                                  InkWell(
                                                    onTap: () => changeQuantity(item['id'], 'remove', transactionId),
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: Container(
                                                      width: 34,
                                                      height: 28,
                                                      decoration: BoxDecoration(
                                                        color: Colors.red.withOpacity(0.1),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: const Icon(Icons.delete, size: 18, color: Colors.red),
                                                    ),
                                                  ),
                                              ],
                                            )


                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              

            if (ordered.isNotEmpty)
            InkWell(
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
            },
            child:Icon(_isExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up,),),


          if (ordered.isNotEmpty)
            AnimatedCrossFade(  // collapsed 
            firstChild: const SizedBox.shrink(), // collapsed 
            secondChild: Column(  // collapsed 
            children: [  // collapsed 
               const Divider(),
               Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row (
                            children: [
                          const Text('No of Pax   ', style: TextStyle(fontSize: 14)),
                          InkWell(
                            onTap: () async {
                              final updatedValue = await showDialog<int>(
                              context: context,
                              builder: (context) => EditNumberOfPax(
                              initialValue:  numberofpax,
                              transactionId: transactionId,
                              ),
                            );
                             if (updatedValue != null && updatedValue > 0) {
                                setState(() {
                                  numberofpax = updatedValue;
                                });
                              }
                            },
                            child: Icon(Icons.edit, size: 15),
                          ),
                            ],
                          ),
                        Text('${numberofpax}', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                 ),


                
                  ],  // collapsed 
                  ),     // collapsed 
                  crossFadeState: // collapsed 
                  _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst, // collapsed 
                  duration: const Duration(milliseconds: 300), // collapsed 
                ), // collapsed 
                // 🔹 Summary Section


                if (ordered.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Column(
                      children: [
                        AnimatedCrossFade(  // collapsed 
                        firstChild: const SizedBox.shrink(), // collapsed 
                        secondChild: Column(  // collapsed 
                        children: [  // collapsed 

                          const Divider(height: 1),
                            Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Subtotal', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),                       
                              Row( 
                                 children:[ 
                              // Text('₱${result['subtotal'].toStringAsFixed(2)}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                             Text(NumberFormat('#,##0.00').format(result['subtotal']), style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

                              // InkWell(
                              // onTap: () {
                              //           setState(() => _isExpanded = !_isExpanded);
                              //           },                        
                              //   child:Icon( _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, ),    
                              // ),          
                              ],
                             ),
                            ],
                          ),


               


                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Text("VAT", style: TextStyle(fontSize: 14)),
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: Checkbox(
                                      value: isVatChecked,
                                      onChanged: (bool? value) {
                                        setState(() => isVatChecked = value ?? false);
                                        _sendsettingstaxToAPI(value ?? false, transactionId);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              // Text('₱${result['vat'].toStringAsFixed(2)}',style: const TextStyle(fontSize: 14), ),
                            Text(NumberFormat('#,##0.00').format(result['vat']), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            ],
                          ),

                        _buildSummaryRow("PWD/SrCitizen [${getsenior().toStringAsFixed(0)}]", result['seniorDiscount'],
                            editable: () {
                          showDialog(
                            context: context,
                            builder: (context) => PwdSenior(
                              transactionId: transactionId,
                              onSubmit: (val1) {
                                selectedsenior = int.tryParse(val1) ?? 0;
                                setState(() {});
                              },
                            ),
                          );
                        }),
                        _buildSummaryRow("Discount [${getDiscountDisplay().toStringAsFixed(0)}%]", result['discount'],
                            editable: () {
                          showDialog(
                            context: context,
                            builder: (context) => DiscountModal(
                              transactionId: transactionId,
                              onSubmit: (val) {
                                selectedDiscount = double.tryParse(val) ?? 0.0;
                                setState(() {});
                              },
                            ),
                          );
                        }),
                        _buildSummaryRow("Additinal Charges [${getSCDisplay().toStringAsFixed(0)}%]", result['serviceCharge'],
                            editable: () {
                          showDialog(
                            context: context,
                            builder: (context) => ScModal(
                              transactionId: transactionId,
                              onSubmit: (val) {
                                selectedSC = double.tryParse(val) ?? 0.0;
                                setState(() {});
                              },
                            ),
                          );
                        }),


                   ],  // collapsed 
                  ),     // collapsed 
                  crossFadeState: // collapsed 
                  _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst, // collapsed 
                  duration: const Duration(milliseconds: 300), // collapsed 
                ), // collapsed 


                        const Divider(height: 1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            //  Text("₱${result['total'].toStringAsFixed(2)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                            Text('₱${NumberFormat('#,##0.00').format(result['total'])}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                         ],
                        ),
                      ],
                    ),
                  ),

                // 🔹 Footer
                if (widget.tableStatus != '0' && ordered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async => await _openTable(widget.tableID),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Open Client/Specialist", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),

               Padding(
                padding: const EdgeInsets.only(bottom:2),
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(6), // ripple shape
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.close, size: 16, color: Colors.red),
                        SizedBox(width: 4),
                        Text(
                          "Close",
                          style: TextStyle(fontSize: 14, color: Colors.red),
                        ),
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

    // 🔸 Helper for compact summary rows
    Widget _buildSummaryRow(String label, dynamic value, {Widget? trailing, VoidCallback? editable}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(label, style: const TextStyle(fontSize: 14)),
                if (editable != null) ...[
                  const SizedBox(width: 4),
                  InkWell(onTap: editable, child: const Icon(Icons.edit, size: 14)),
                ]
              ],
            ),
            Row(
              children: [
                if (trailing != null) trailing,
                // Text("₱${(value ?? 0).toStringAsFixed(2)}", style: const TextStyle(fontSize: 14)),
                Text(NumberFormat('#,##0.00').format(value), style: const TextStyle(fontSize: 14)),
              ],
            ),
          ],
        ),
      );
    }




  // Widget _buildSummaryRow(dynamic label, dynamic value, {bool isTotal = false}) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 2.0),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text(label.toString(),
  //             style: TextStyle(
  //               fontSize: isTotal ? 14 : 12,
  //               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
  //             )),
  //         Text('₱${(value ?? 0).toStringAsFixed(2)}',
  //             style: TextStyle(
  //               fontSize: isTotal ? 14 : 12,
  //               fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
  //             )),
  //       ],
  //     ),
  //   );
  // }
}




Future<void> _noOfPax({
  required dynamic numpax,
  required dynamic transactionId,
}) async {
  // final uri = Uri.parse('$baseUrl/savenumberofpax').replace(queryParameters: {
  //   'numpax': numpax.toString(),
  //   'transaction_id': transactionId.toString(),
  // });

  // final response = await http.get(uri);

  // if (response.statusCode == 200) 
  final data = await POSTables_DB.savenumberofpax(numpax, transactionId);
  if (data != null && data['message'] == 'success'){
    print('No of Pax saved successfully for transaction $transactionId');
  } else {
    print('Failed to save No of Pax:');
  }
}



class EditNumberOfPax extends StatefulWidget {
  final int initialValue;
  final dynamic transactionId;

  const EditNumberOfPax({super.key, 
  required this.initialValue,
  required this.transactionId
  });

  @override
  State<EditNumberOfPax> createState() => _EditNumberOfPaxState();
}

class _EditNumberOfPaxState extends State<EditNumberOfPax> {
  late TextEditingController _controller;
   bool isLoading = false;


  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());

  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

Future<void> _handleSubmit() async
    {
  
    final input = int.tryParse(_controller.text);
    if (input != null && input > 0) {
    setState(() {isLoading = true;});
    
    await _noOfPax(
    numpax: input,
    transactionId: widget.transactionId,
    );
    setState(() {isLoading = false;});

    Navigator.of(context).pop(input); 
     
    }

  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
        decoration: const InputDecoration(
          labelText: 'Enter number of pax',
        ),
      ),
      actions: [
         isLoading
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
        : TextButton(
          onPressed: () => Navigator.of(context).pop(), // Cancel
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _handleSubmit,
          // {
          //   final input = int.tryParse(_controller.text);
          //   if (input != null && input > 0) {
          //     Navigator.of(context).pop(input); // Return new value
          //   }
          // },
          
          child: const Text('Save'),
        ),
      ],
    );
  }
}
