import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/constants.dart';
import 'package:my_app/globals.dart';
import 'package:my_app/tables.dart';
import 'package:my_app/orders.dart';
import 'package:my_app/print/print_bill_pay.dart'; 
import 'package:another_flushbar/flushbar.dart';


import 'package:my_app/print/print_transaction.dart';

// local database
import 'package:my_app/helpers/billing_modifiers_db.dart';
import 'package:my_app/helpers/billing_method_db.dart';
import 'package:intl/intl.dart';
// SENIOR MODAL  
// =================== SENIOR MODAL ===================

Future<void> _savescdiscount({
  required String senior,
  required dynamic transactionId,
}) async {
  // final uri = Uri.parse('$baseUrl/saveseniordiscount').replace(queryParameters: {
  //   'senior': senior,
  //   'userid': globalUserData['id'].toString(),
  //   'transaction_id': transactionId.toString(),
  // });
  // final response = await http.get(uri);
  // if (response.statusCode == 200)
  final data = await Billing_modifier_DB.saveseniordiscount(senior, transactionId);
     if (data != null && (data['message'] == 'success')){
    print('Discount saved successfully for transaction $transactionId');
  } else {
    print('Failed to save discount');
  }
}

// =================== WIDGET ===================

class PwdSenior extends StatefulWidget {
  final Function(String) onSubmit;
  final dynamic transactionId;

  const PwdSenior({
    Key? key,
    required this.onSubmit,
      this.transactionId = 0
  }) : super(key: key);

  @override
  _PwdSeniorState createState() => _PwdSeniorState();
}

class _PwdSeniorState extends State<PwdSenior> {
  final TextEditingController _input1 = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    _input1.dispose();
    super.dispose();
  }

  Future<void>  _handleSubmit()  async{
      final String senior = _input1.text.trim().isEmpty ? '0' : _input1.text.trim();

      setState(() {isLoading = true;});
    await _savescdiscount(
      senior: senior,
      transactionId: widget.transactionId,
    );
    setState(() {isLoading = false;});
    widget.onSubmit(senior);
    Navigator.of(context).pop();
  }

Widget build(BuildContext context) {
  return AlertDialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    title: const Text(
      "Enter Discount",
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    content: TextField(
      controller: _input1,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Number with Discount',
        border: OutlineInputBorder(), // M3 style outlined
      ),
    ),
    actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    actions: [
      if (isLoading)
        const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
      else ...[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _handleSubmit,
          child: const Text('Submit'),
        ),
      ],
    ],
  );
}


}



// DISCOUNT MODAL  
Future<void> _saveDiscountToAPI({
  required String value,
  required dynamic transactionId,
  }) async {
  // final uri = Uri.parse('$baseUrl/savediscount')
  //   .replace(queryParameters: {
  //   'value': value,
  //   'userid': globalUserData['id'].toString(), 
  //   'transaction_id': transactionId.toString(),
  //   });
  // final response = await http.get(uri);
  // if (response.statusCode == 200)


final data = await Billing_modifier_DB.savediscount(value, transactionId);

   if (data != null && (data['message'] == 'success')) {
    print('Discount saved successfully');
  } else {
    print('Failed to save discount');
  }
}

class DiscountModal extends StatefulWidget {
  final Function(String) onSubmit;
    final dynamic transactionId;


  const DiscountModal({Key? key, 
  required this.onSubmit,
  this.transactionId = 0
  }) : super(key: key);

  @override
  State<DiscountModal> createState() => _DiscountModalState();
}

class _DiscountModalState extends State<DiscountModal> {
  final _controller = TextEditingController();
  int? selected; 
  final _options = [5, 10, 15, 20, 25, 50];
   bool isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(int value) async {

    setState(() {isLoading = true;});
    await _saveDiscountToAPI(
        value: value.toString(),    
        transactionId: widget.transactionId,
      );
    setState(() {isLoading = false;});
    widget.onSubmit(value.toString());
    Navigator.pop(context);
  }

@override
Widget build(BuildContext context) {
  return AlertDialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    title: const Text(
      'Select Discount',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _options.map((opt) => ChoiceChip(
              label: Text('$opt%'),
              selected: selected == opt,
              onSelected: (_) => setState(() {
                selected = opt;
                _controller.clear();
              }),
            )).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Or enter custom discount %',
              border: OutlineInputBorder(), // ✅ M3 outlined input
            ),
            onChanged: (_) => setState(() => selected = null),
          ),
        ],
      ),
    ),
    actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    actions: [
      if (isLoading)
        const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
      else ...[
        TextButton(
          onPressed: () => _submit(0), // Remove discount
          child: const Text(
            'Remove Discount',
            style: TextStyle(color: Colors.red),
          ),
        ),
        FilledButton(
          onPressed: () {
            int value;
            if (selected != null) {
              value = selected!;
            } else {
              value = int.tryParse(_controller.text) ?? 0;
            }
            _submit(value);
          },
          child: const Text('Submit'),
        ),
      ],
    ],
  );
}


}


// SERVICE CHARGE MODAL  
Future<void> _saveSCT({
  required dynamic value,
  required dynamic transactionId,
  }) async {

  // final uri = Uri.parse('$baseUrl/saveSC')
  //   .replace(queryParameters: {
  //   'value': value,
  //   'userid': globalUserData['id'].toString(), 
  //   'transaction_id': transactionId.toString(),
  //   });
  // final response = await http.get(uri);

  // if (response.statusCode == 200)

    final data = await Billing_modifier_DB.saveSC(value, transactionId);
     if (data != null && (data['message'] == 'success'))
    {
    print('Service Charge saved successfully');
    } else {
      print('Failed to save discount');
    }
}



class ScModal extends StatefulWidget {
  final Function(String) onSubmit;
  final int transactionId;

  const ScModal({Key? key, 
  required this.onSubmit,
  this.transactionId = 0
  }) : super(key: key);

  @override
  State<ScModal> createState() => _ScModalState();
}

class _ScModalState extends State<ScModal> {
  final _controller = TextEditingController();
  String selected = '';
  final _options = ['5', '10', '15', '20'];
  bool isLoading = false;

   @override
    void dispose() {
    _controller.dispose();
    super.dispose();
  }


  Future<void> _submit(dynamic value) async{
     setState(() {isLoading = true;});
    _saveSCT(
      value: value.toString(),
     transactionId: widget.transactionId,
    );
     setState(() {isLoading = true;});
    widget.onSubmit(value.toString());
    Navigator.pop(context);
  }

  @override
Widget build(BuildContext context) {
  return AlertDialog(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    title: const Text(
      'Additional Charges',
      style: TextStyle(fontWeight: FontWeight.bold),
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _options.map((opt) => ChoiceChip(
              label: Text(opt),
              selected: selected == opt,
              selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              onSelected: (_) => setState(() {
                selected = opt;
                _controller.clear();
              }),
            )).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Or enter custom %',
              border: OutlineInputBorder(), // ✅ Material 3 style
            ),
            onChanged: (_) => setState(() => selected = ''),
          ),
        ],
      ),
    ),
    actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    actions: [
      if (isLoading)
        const Padding(
          padding: EdgeInsets.all(8),
          child: SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        )
      else ...[
        TextButton(
          onPressed: () => _submit('0'), // Remove service charge
          child: const Text(
            'Remove',
            style: TextStyle(color: Colors.red),
          ),
        ),
        FilledButton(
          onPressed: () {
            dynamic value;
            if (selected != null && selected.isNotEmpty) {
              value = selected;
            } else {
              value = int.tryParse(_controller.text) ?? 0;
            }
            _submit(value);
          },
          child: const Text('Submit'),
        ),
      ],
    ],
  );
}

}











//  MARK AS PAID 

Future<Map<String, dynamic>?>  _paidorders(
  Map<String, double> payments, 
  dynamic selectedTableID,
  dynamic totalAmount,
  dynamic transactionId,
  dynamic paidAmount,
 

) async {
  final Map<String, String> mopMap = {
    'Cash': 'cashMop',
    'Debit / Credit Card': 'debitMop',
    'GCash / Maya': 'gcashMop',

    // 'Credit Card': 'ccMop',
    // 'Visa': 'visaMop', 
    // 'GGives': 'ggivesMop',
    // 'Amex': 'amexMop',
    // 'Bank Transfer': 'banktMop',
    // 'Diners': 'dinersMop',
    // 'DP': 'dpMop',
    // 'Gift Check': 'giftMop',
    // 'JCB': 'jcbMop',
    // 'Maya': 'mayaMop',
    // 'Maya QR': 'mayaQrMop',
    // 'UnionPay': 'unionMop',
    // 'GrabPay': 'grabMop',
    // 'FoodPanda': 'pandaMop',
    // 'QRPH': 'qrphMop',
  };

  final Map<String, String> mopQuery = {};
  final List<String> usedLabels = [];

  payments.forEach((label, amount) {
    final key = mopMap[label];
    if (key != null && amount > 0) {
      mopQuery[key] = amount.toString();
      usedLabels.add(label);
    }
  });

  // final String mopLabel = usedLabels.length == 1 ? usedLabels.first : "MULTIPLE";
  final String mopLabel = usedLabels.first;


  final userid = globalUserData['cloud_id'];
  // final uri = Uri.parse('$baseUrl/savepayments').replace(queryParameters: {
  //   'userid': globalUserData['id'].toString(),
  //   'tableID': selectedTableID.toString(),
  //   'totalAmount': totalAmount.toString(),
  //   'paidAmount': paidAmount.toString(),
  //   'transactionId': transactionId.toString(),
  //   'mop': mopLabel,
  //   ...mopQuery,
  // });

  try {
  final response  = await AndroidBillingMethod.savepayments(
      userid,
      selectedTableID,
      totalAmount,
      transactionId,
      paidAmount,
      mopLabel,
  );


      if (response != null) {
          return response;
        }
        return null;  
  } catch (e) {
    print('❌ API Error: ');
    return null;
  }
}





class PaymentModal extends StatefulWidget {
  final Function(Map<String, double>) onSubmit;
  final dynamic totalAmount;
  final dynamic transactionId;
  final dynamic selectedTableID;

  const PaymentModal({
    Key? key,
    required this.onSubmit,
    required this.totalAmount,
    required this.transactionId,
    required this.selectedTableID,
  }) : super(key: key);

  @override
  _PaymentModalState createState() => _PaymentModalState();
}

class _PaymentModalState extends State<PaymentModal> {
  final List<Map<String, dynamic>> paymentModes = [
    {'label': 'Cash', 'icon': Icons.attach_money},
     {'label': 'Debit / Credit Card', 'icon': Icons.credit_score},
     {'label': 'GCash / Maya', 'icon': Icons.phone_android},
    // {'label': 'Credit Card', 'icon': Icons.credit_card},
    // {'label': 'Visa', 'icon': Icons.payment},
    
    // {'label': 'GGives', 'icon': Icons.wallet_giftcard},
    // {'label': 'Amex', 'icon': Icons.credit_card_outlined},
    // {'label': 'Bank Transfer', 'icon': Icons.account_balance},
   
    // {'label': 'Diners', 'icon': Icons.dining},
    // {'label': 'DP', 'icon': Icons.money_off},
    // {'label': 'Gift Check', 'icon': Icons.card_giftcard},
    // {'label': 'JCB', 'icon': Icons.payments_outlined},
    // {'label': 'Maya', 'icon': Icons.qr_code},
    // {'label': 'Maya QR', 'icon': Icons.qr_code_scanner},
    // {'label': 'UnionPay', 'icon': Icons.language},
    // {'label': 'GrabPay', 'icon': Icons.emoji_transportation},
    // {'label': 'FoodPanda', 'icon': Icons.fastfood},
    // {'label': 'QRPH', 'icon': Icons.qr_code_2},
  ];

  final Map<String, TextEditingController> controllers = {};
  final Set<String> selectedModes = {};
  late dynamic selectedTableID;
  late dynamic totalAmount;
  late dynamic transactionId;
  
  bool isLoading = false;



  @override
  void initState() {
    super.initState();
     selectedTableID = widget.selectedTableID;
     totalAmount = widget.totalAmount ?? 0;
     transactionId = widget.transactionId;
    for (var mode in paymentModes) {
      controllers[mode['label']] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double _calculatePaid() {
    double total = 0;
    for (var mode in selectedModes) {
      total += double.tryParse(controllers[mode]?.text ?? '') ?? 0;
    }
    return total;
  }


// SUBMIT MARK AS PAID 


void _handleSubmit() async {
  Map<String, double> result = {};
  for (var mode in selectedModes) {
    final val = double.tryParse(controllers[mode]?.text ?? '') ?? 0;
    if (val > 0) {
      result[mode] = val;
    }
  }

  double paidAmount = _calculatePaid();
  double balance = (widget.totalAmount - paidAmount);

        if (paidAmount < widget.totalAmount) {
                // Show warning modal if underpaid
                await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Invalid amount.'),
                    content: Text(
                      'Please enter the remaining amount (₱${balance.toStringAsFixed(2)}) ',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
                return; 
              }

  final response = await _paidorders(
  result,
  selectedTableID,
  totalAmount,
  transactionId,
  paidAmount,
);

 if (response != null) {
  // show modal with change
  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text('Success'),
      // content: Text('Change: ₱${(paidAmount - widget.totalAmount).toStringAsFixed(2)}'),
      content: Text('Change: ₱${NumberFormat('#,##0.00').format(paidAmount - widget.totalAmount)}',),
      actions: [
        TextButton(
          child: Text('OK'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );

  setState(() => isLoading = true);
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => Center(
      child: CircularProgressIndicator(),
    ),
  );


  // then navigate
  widget.onSubmit(result);
  final tableID = selectedTableID;
  final tranid = transactionId;
  await PrinterTransaction.printtransaction(context, tranid);
  // await PrinterBillService.printbillReceipt(context, tableID);
  // Navigator.pop(context);
  // Navigator.pop(context);
  setState(() => isLoading = false);
  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Tables()));
} else {
  print('❌ Failed to send payment');
}


  
}



 @override
Widget build(BuildContext context) {
  final paid = _calculatePaid();
  final isOverpaid = paid > widget.totalAmount;
  final balance = (widget.totalAmount - paid).abs();

  return Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: SizedBox(
      height: MediaQuery.of(context).size.height * 0.8,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 140), // leave space for footer
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Text(
                    'Mode of Payment',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 16),

                  ...paymentModes.map((mode) {
                    final label = mode['label'];
                    final icon = mode['icon'];

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: selectedModes.contains(label)
                            ? Colors.grey.shade100
                            : Colors.transparent,
                        border: Border.all(
                            color: selectedModes.contains(label)
                                ? Colors.green
                                : Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ListTile(
                        leading: Icon(icon, size: 22),
                        title: Text(label),
                        trailing: selectedModes.contains(label)
                            ? SizedBox(
                                width: 100,
                                child: TextField(
                                  controller: controllers[label],
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                  ],
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: '₱0.00',
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            if (selectedModes.contains(label)) {
                              selectedModes.remove(label);
                            } else {
                              selectedModes
                               ..clear()
                              ..add(label);
                            }
                          });
                        },
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          ),

          // FOOTER SECTION (SUMMARY + BUTTONS)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Summary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Amount:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      // Text( '₱${widget.totalAmount.toStringAsFixed(2)}',style: TextStyle(fontWeight: FontWeight.bold),),
                      Text('₱${NumberFormat('#,##0.00').format(widget.totalAmount)}', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 2),
                   Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Payment:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        // Text('₱${paid.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600), ),
                        Text('₱${NumberFormat('#,##0.00').format(paid)}', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isOverpaid ? 'Change:' : 'Remaining:',
                        style: TextStyle(
                          color: isOverpaid ? Colors.green : Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                        ),
                      // Text('₱${balance.toStringAsFixed(2)}', style: TextStyle(color: isOverpaid ? Colors.green : Colors.redAccent,fontWeight: FontWeight.w600, ), ),
                     Text('₱${NumberFormat('#,##0.00').format(balance)}', style: TextStyle(color: isOverpaid ? Colors.green : Colors.redAccent,fontWeight: FontWeight.w600,)),

                    ],
                  ),
                  const SizedBox(height: 8),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _handleSubmit,
                          icon: const Icon(Icons.check),
                          label: const Text('Submit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    ),
  );
}


}























// PAY NOW

Future<Map<String, dynamic>?>  _paynoworders(
  Map<String, double> payments,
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
  dynamic selectedServerId,
  String name,
  String account,
  String remarks,
  double paidAmount
) async {

 final Map<String, String> mopMap = {
    'Cash': 'cashMop',
    'Debit / Credit Card': 'debitMop',
    'GCash / Maya': 'gcashMop',
   

    // 'Credit Card': 'ccMop',
    // 'Visa': 'visaMop',
    // 'GGives': 'ggivesMop',
    // 'Amex': 'amexMop',
    // 'Bank Transfer': 'banktMop',
    // 'Diners': 'dinersMop',
    // 'DP': 'dpMop',
    // 'Gift Check': 'giftMop',
    // 'JCB': 'jcbMop',
    // 'Maya': 'mayaMop',
    // 'Maya QR': 'mayaQrMop',
    // 'UnionPay': 'unionMop',
    // 'GrabPay': 'grabMop',
    // 'FoodPanda': 'pandaMop',
    // 'QRPH': 'qrphMop',
  };


  final Map<String, String> mopQuery = {};
  final List<String> usedLabels = [];

 payments.forEach((label, amount) {
    final key = mopMap[label];
    if (key != null && amount > 0) {
      mopQuery[key] = amount.toString();
      usedLabels.add(label);
    }
  });

  // final String mopLabel = usedLabels.length == 1 ? usedLabels.first : "MULTIPLE";
    final String mopLabel = usedLabels.first;

  // final uri = Uri.parse('$baseUrl/paynow').replace(queryParameters: {
  //   'userid': globalUserData['id'].toString(),
  //   'selectedTableID': selectedTableID.toString(),
  //   'totaldiscount': selectedDiscount.toString(),
  //   'totalservicecharge': selectedServiceCharge.toString(),
  //   'totalsenoior': selectedsenior.toString(),
  //   'totalAmount': totalAmount.toString(),
  //   'paxCount': paxCount.toString(),

  //   'vat': vat.toString(),
  //   'vatExempt': vatExempt.toString(),
  //   'lessVat': lessVat.toString(),
  //   'vatSales': vatSales.toString(),

  //   'selectedServerId': selectedServerId.toString(),

    
  //   'name': name,
  //   'account': account,
  //   'remarks': remarks,
  //   'mop': mopLabel,
  //   'paidAmount': paidAmount.toString(),
  //   ...mopQuery,
  // });

  // try {
  //   final res = await http.get(uri);

  final userid = globalUserData['cloud_id'];
  try{
    final response  = await AndroidBillingMethod.paynow(
      userid,
      selectedTableID,
      selectedDiscount,
      selectedServiceCharge,
      selectedsenior,
      totalAmount,
      paxCount,
      vat,
      vatExempt,
      lessVat,
      vatSales,
      selectedServerId,
      name,
      account,
      remarks,
      mopLabel,
      paidAmount,
  );

    if (response != null) {
    return response;
  }
      return null;  
  } catch (e) {
    print('Error sending payment: $e');
    return null;
  }
}



class PayModal extends StatefulWidget {
  final Function(Map<String, double>) onSubmit;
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

  const PayModal({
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
  _PayModalState createState() => _PayModalState();
}

class _PayModalState extends State<PayModal> {
  final List<Map<String, dynamic>> paymentModes = [
    {'label': 'Cash', 'icon': Icons.attach_money},
     {'label': 'Debit / Credit Card', 'icon': Icons.credit_score},
     {'label': 'GCash / Maya', 'icon': Icons.phone_android},
    // {'label': 'Credit Card', 'icon': Icons.credit_card},
    // {'label': 'Visa', 'icon': Icons.payment},
    
    // {'label': 'GGives', 'icon': Icons.wallet_giftcard},
    // {'label': 'Amex', 'icon': Icons.credit_card_outlined},
    // {'label': 'Bank Transfer', 'icon': Icons.account_balance},
   
    // {'label': 'Diners', 'icon': Icons.dining},
    // {'label': 'DP', 'icon': Icons.money_off},
    // {'label': 'Gift Check', 'icon': Icons.card_giftcard},
    // {'label': 'JCB', 'icon': Icons.payments_outlined},
    // {'label': 'Maya', 'icon': Icons.qr_code},
    // {'label': 'Maya QR', 'icon': Icons.qr_code_scanner},
    // {'label': 'UnionPay', 'icon': Icons.language},
    // {'label': 'GrabPay', 'icon': Icons.emoji_transportation},
    // {'label': 'FoodPanda', 'icon': Icons.fastfood},
    // {'label': 'QRPH', 'icon': Icons.qr_code_2},
  ];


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

  final TextEditingController nameController = TextEditingController();
  final TextEditingController accountController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  final Map<String, TextEditingController> controllers = {};
  final Set<String> selectedModes = {};
  bool showDetails = false;
  bool isLoading = false;


  @override
  void initState() {
    super.initState();
    selectedTableID = widget.selectedTableID;
    paxCount = widget.paxCount;
    selectedDiscount = widget.selectedDiscount;
    selectedServiceCharge = widget.selectedServiceCharge;
    selectedsenior = widget.selectedsenior;
    totalAmount = widget.totalAmount ?? 0;
    vat = widget.vat;
    vatExempt = widget.vatExempt;
    lessVat = widget.lessVat;
    vatSales = widget.vatSales;
    selectedServerId = widget.selectedServerId;

    for (var mode in paymentModes) {
      controllers[mode['label']] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in controllers.values) {
      controller.dispose();
    }
    nameController.dispose();
    accountController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  double _calculatePaid() {
    double total = 0;
    for (var mode in selectedModes) {
      total += double.tryParse(controllers[mode]?.text ?? '') ?? 0;
    }
    return total;
  }

  Future<void> _handleSubmit() async {
    Map<String, double> result = {};
    for (var mode in selectedModes) {
      final val = double.tryParse(controllers[mode]?.text ?? '') ?? 0;
      if (val > 0) {
        result[mode] = val;
      }
    }

    dynamic paidAmount = _calculatePaid();
    final dynamic totalDue = totalAmount ?? 0.0;
    final dynamic balance = (totalDue - paidAmount).abs();

    if (paidAmount < totalDue) {
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Invalid amount.'),
          content: Text('Please enter the remaining amount ₱${balance.toStringAsFixed(2)}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final response = await _paynoworders(
      result,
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
      selectedServerId,
      nameController.text,
      accountController.text,
      remarksController.text,
      paidAmount,
    );

  //  if(res != null && res == 'success') 
    if (response != null){
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Success'),
          content: Text('Change: ₱${NumberFormat('#,##0.00').format(paidAmount - totalDue)}',),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context), 
            ),
          ],
        ),
      );

       setState(() => isLoading = true);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Center(
          child: CircularProgressIndicator(),
        ),
      );

      widget.onSubmit(result);
      final tableID = selectedTableID;
     
      await PrinterBillService_pay.printbillReceipt(context, tableID);
      setState(() => isLoading = false);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Orders()));
       Future.delayed(Duration.zero, () {
      Flushbar(
        messageText: const Text(
          'ORDER PAID SUCCESSFULLY',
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
    } else {
      print('❌ Failed to send payment');
    }
  }

  @override
  Widget build(BuildContext context) {
    final paid = _calculatePaid();
    final isOverpaid = paid > (totalAmount ?? 0.0);
    final balance = ((totalAmount ?? 0.0) - paid).abs();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const Text(
                      'Mode of Payment',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    const SizedBox(height: 16),
                    ...paymentModes.map((mode) {
                      final label = mode['label'];
                      final icon = mode['icon'];
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: selectedModes.contains(label) ? Colors.grey.shade100 : Colors.transparent,
                          border: Border.all(
                            color: selectedModes.contains(label)
                                ? Colors.green
                                : Colors.grey.shade300,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: Icon(icon, size: 22),
                          title: Text(label),
                          trailing: selectedModes.contains(label)
                              ? SizedBox(
                                  width: 100,
                                  child: TextField(
                                    controller: controllers[label],
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                                    ],
                                    onChanged: (_) => setState(() {}),
                                    decoration: const InputDecoration(
                                      hintText: '₱0.00',
                                      isDense: true,
                                      contentPadding:
                                          EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                )
                              : null,
                          onTap: () {
                             setState(() {
                            if (selectedModes.contains(label)) {
                              selectedModes.remove(label);
                            } else {
                              selectedModes
                               ..clear()
                              ..add(label);
                            }
                          });
                          },
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                                    GestureDetector(
                                          onTap: () => setState(() => showDetails = !showDetails),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text(
                                                'Input Details',
                                                style: TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                              Row(
                                                children: [                                                 
                                                  Icon(showDetails ? Icons.expand_more : Icons.expand_less),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        AnimatedCrossFade(
                                          firstChild: const SizedBox.shrink(),
                                          secondChild: Column(
                                            children: [
                                              const SizedBox(height: 10),
                                              TextField(
                                                controller: nameController,
                                                style: const TextStyle(fontSize: 14),
                                                decoration: InputDecoration(
                                                  labelText: 'Name',
                                                  isDense: true,
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              TextField(
                                                controller: accountController,
                                                style: const TextStyle(fontSize: 14),
                                                decoration: InputDecoration(
                                                  labelText: 'Account / Phone Number',
                                                  isDense: true,
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              TextField(
                                                controller: remarksController,
                                                style: const TextStyle(fontSize: 14),
                                                decoration: InputDecoration(
                                                  labelText: 'Other Remarks',
                                                  isDense: true,
                                                  contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                            ],
                                          ),
                                          crossFadeState: showDetails ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                          duration: const Duration(milliseconds: 200),
                                        ),
                   Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold)),
                        // Text('₱${(totalAmount ?? 0.0).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                         Text('₱${NumberFormat('#,##0.00').format( totalAmount)}', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Payment:', style: TextStyle(fontWeight: FontWeight.w600)),
                        // Text('₱${paid.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                         Text('₱${NumberFormat('#,##0.00').format(paid)}', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isOverpaid ? 'Change:' : 'Remaining:',
                          style: TextStyle(
                            color: isOverpaid ? Colors.green : Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        // Text('₱${balance.toStringAsFixed(2)}',style: TextStyle( color: isOverpaid ? Colors.green : Colors.redAccent,fontWeight: FontWeight.w600, )),
                         Text('₱${NumberFormat('#,##0.00').format(balance)}', style: TextStyle(color: isOverpaid ? Colors.green : Colors.redAccent,fontWeight: FontWeight.w600,)),

                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _handleSubmit,
                            icon: const Icon(Icons.check),
                            label: const Text('Submit'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )          
          ],
        ),
      ),
    );
  }
}
