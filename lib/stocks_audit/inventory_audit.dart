import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_app/app_drawer.dart';
import 'package:my_app/helpers/audit_db.dart';
import 'package:my_app/helpers/staff_db.dart';
import 'package:another_flushbar/flushbar.dart';
class InventoryAudit extends StatefulWidget {
  const InventoryAudit({super.key});

  @override
  State<InventoryAudit> createState() => _InventoryAuditState();
}

class _InventoryAuditState extends State<InventoryAudit> {
  List<Map<String, dynamic>> items = [];
List<Map<String, dynamic>> stafflist = [];
  // Sample staff list
  // Replace this with your database data later.
List<Map<String, dynamic>> staffList = [];



int? currentDuty;
int? nextDuty;

List<int?> currentOtherDuty = [null];
List<int?> nextOtherDuty = [null];

  @override
  void initState() {
    super.initState();
    get_staff();
        getMenu();
  }


Future<void> get_staff() async {
    final data = await Audit.get_staff();
    if (data.isNotEmpty) {
      setState(() {
        staffList = data;
      });
    }else{
        setState(() {
        staffList = [];
      });
    }
    print('$staffList');
  }
  

  
  Future<void> getMenu() async {
    final data = await Audit.getMenus();

    if (!mounted) return;

    if (data["message"] == "success") {
      setState(() {
        items = (data["menus"] as List)
            .map(
              (e) => {
                ...Map<String, dynamic>.from(e),
                "controller": TextEditingController(),
              },
            )
            .toList();
      });
    } else {
      setState(() {
        items = [];
      });
    }
  }

  @override
  void dispose() {
    for (var item in items) {
      (item["controller"] as TextEditingController).dispose();
    }
    super.dispose();
  }

Widget buildOtherDuty({
  required List<int?> values,
  required VoidCallback onAdd,
  required VoidCallback onRemove,
}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          children: List.generate(values.length, (index) => Padding(
            padding: EdgeInsets.only(bottom: index == values.length - 1 ? 0 : 6),
            child: SizedBox(
              height: 36,
              child: DropdownButtonFormField<int>(
                 style: const TextStyle(fontSize: 14,color: Colors.black,),
                value:  values[index],
                isDense: true,
                 isExpanded: true,
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                items: staffList
                    .map<DropdownMenuItem<int>>(
                      (staff) => DropdownMenuItem<int>(
                        value: staff["cloud_id"] as int,
                        child: Text(staff["fname"] as String),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                    setState(() {
                       values[index] = value;
                    });
                },
              ),
            ),
          )),
        ),
      ),
      const SizedBox(width: 6),
      Column(
        children: [
          InkWell(
            onTap: onAdd,
            child: const Icon(Icons.add_circle, color: Colors.blue, size: 20),
          ),
          const SizedBox(height: 2),
          InkWell(
            onTap: onRemove,
            child: const Icon(Icons.remove_circle, color: Colors.red, size: 20),
          ),
        ],
      ),
    ],
  );
}

 Widget buildDutySection({
  required String title,
  required int? selectedValue,
  required ValueChanged<int?> onChanged,
  required List<int?> otherDuty,
  required VoidCallback onAdd,
  required VoidCallback onRemove,
}) {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 3),
        SizedBox(
          height: 36,
          child: DropdownButtonFormField<int>(
            style: const TextStyle(fontSize: 14,color: Colors.black,),
            value: selectedValue,
            isDense: true,
            isExpanded: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            items: staffList
              .map<DropdownMenuItem<int>>(
                (staff) => DropdownMenuItem<int>(
                  value: staff["cloud_id"] as int,
                  child: Text(staff["fname"] as String),
                ),
              )
              .toList(),
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          "Other Duty Name",
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 3),
        buildOtherDuty(
          values: otherDuty,
          onAdd: onAdd,
          onRemove: onRemove,
        ),
      ],
    ),
  );
}
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Audit",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      drawer: AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildDutySection(
                  title: "Current On Duty",
                  selectedValue: currentDuty,
                  onChanged: (value) {
                    setState(() {
                      currentDuty = value;
                    });
                  },
                  otherDuty: currentOtherDuty,
                  onAdd: () {
                    setState(() {
                      currentOtherDuty.add(null);
                    });
                  },
                  onRemove: () {
                    if (currentOtherDuty.length > 1) {
                      setState(() {
                        currentOtherDuty.removeLast();
                      });
                    }
                  },
                ),
                const SizedBox(width: 12),
                buildDutySection(
                  title: "Next Shift Duty",
                  selectedValue: nextDuty,
                  onChanged: (value) {
                    setState(() {
                      nextDuty = value;
                    });
                  },
                  otherDuty: nextOtherDuty,
                  onAdd: () {
                    setState(() {
                      nextOtherDuty.add(null);
                    });
                  },
                  onRemove: () {
                    if (nextOtherDuty.length > 1) {
                      setState(() {
                        nextOtherDuty.removeLast();
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];

                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item["name"],
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 70,
                        height: 30,
                        child: TextField(
                          controller: item["controller"],
                          keyboardType:
                              const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}$'),
                            ),
                          ],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: "0",
                            isDense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                debugPrint("===== CURRENT DUTY =====");
                debugPrint('${currentDuty}');
                if(currentDuty == null || nextDuty == null){
                    _showSnack("PLease Select Curent and Next Shift Duty", Colors.red);
                    return;
                }

                for (int i = 0; i < currentOtherDuty.length; i++) {
                  debugPrint("Current Other ${i + 1}: ${currentOtherDuty[i]}");
                }

                debugPrint("===== NEXT DUTY =====");
                debugPrint('${nextDuty}');

                for (int i = 0; i < nextOtherDuty.length; i++) {
                  debugPrint("Next Other ${i + 1}: ${nextOtherDuty[i]}");
                }

                // debugPrint("===== INVENTORY =====");

                for (var item in items) {
                    final controller = item["controller"] as TextEditingController;
                      if (controller.text.trim().isEmpty) {
                      controller.text = "0";
                    }
                  item["get_quantity"] = int.tryParse(controller.text.trim()) ?? 0;
         
                  debugPrint("-----------------id: ${item["cloud_id"]}: Quantity: ${controller.text}",);
                }
   

                final data = await Audit.saveAudit(
                     currentDuty,
                     nextDuty,
                     currentOtherDuty,
                     nextOtherDuty,
                     items,
                  );

                if(data['message'] == 'success'){
                    Navigator.pushReplacement(context,MaterialPageRoute(builder: (_) => InventoryAudit()));
                    _showSnack("Audit Saved", Colors.green);;
                }else{
                  _showSnack("Failed To Save Audit", Colors.red);
                }

              },
              child: const Text(
                "SAVE INVENTORY",
                style: TextStyle(fontSize: 17),
              ),
            ),
          ),
        ),
      ),
    );
  }

//-------------FUNCTION---------------------//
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


}