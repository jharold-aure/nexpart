import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:my_app/helpers/database.dart';
import 'package:my_app/app_drawer.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final TextEditingController logoController = TextEditingController();
  final TextEditingController footerController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController bufferMarginController = TextEditingController();
  final TextEditingController markupController = TextEditingController();
  final TextEditingController priceAdjustmentController = TextEditingController();
  final TextEditingController staffIncentivesController = TextEditingController();
  final TextEditingController managerIncentivesController = TextEditingController();
  final TextEditingController taxController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  final TextEditingController scController = TextEditingController();
  final TextEditingController staffController = TextEditingController();
  final TextEditingController apilikController = TextEditingController();
  final TextEditingController branchCodeController = TextEditingController();
  final TextEditingController codeController = TextEditingController();

  bool _loading = true;
  late Database db;

  @override
  void initState() {
    super.initState();
    _initDb();
  }

  Future<void> _initDb() async {
    db = await AndroidDatabase.getDatabase();
    await _loadSettings();
    setState(() {
      _loading = false;
    });
  }

  Future<void> _loadSettings() async {
    final List<Map<String, dynamic>> results = await db.query('settings', limit: 1);

    if (results.isNotEmpty) {
      final s = results.first;
      setState(() {
        nameController.text = s['name'] ?? '';
        addressController.text = s['address'] ?? '';
        numberController.text = s['number'] ?? '';
        logoController.text = s['logo'] ?? '';
        footerController.text = s['footer'] ?? '';
        emailController.text = s['email'] ?? '';
        bufferMarginController.text = s['buffer_margin'] ?? '0';
        markupController.text = s['markup'] ?? '0';
        priceAdjustmentController.text = s['price_adjustment'] ?? '0';
        staffIncentivesController.text = s['staff_incentives'] ?? '0';
        managerIncentivesController.text = s['manager_incentives'] ?? '0';
        taxController.text = s['tax'] ?? '0';
        discountController.text = s['discount'] ?? '0';
        scController.text = s['sc'] ?? '0';
        staffController.text = s['staff']?.toString() ?? '0';
        apilikController.text = s['apilik'] ?? '';
        codeController.text = s['code']?.toString() ?? '0';
        branchCodeController.text = s['branch_code']?.toString() ?? '';
      });
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    final apilink = apilikController.text ?? '';
    final branch_code = branchCodeController.text ?? '';

    if(apilink.isNotEmpty && branch_code.isEmpty){
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved Failed. Please Provide Server Code'),
          backgroundColor: Colors.red, // Make the snackbar green
          behavior: SnackBarBehavior.floating, // optional, nicer UI
        ),
      );
    }

    final existing = await db.query('settings', limit: 1);
    if (existing.isEmpty) {
      await db.insert('settings', {
        'name': nameController.text,
        'address': addressController.text,
        'number': numberController.text,
        'logo': logoController.text,
        'footer': footerController.text,
        'email': emailController.text,
        'buffer_margin': bufferMarginController.text,
        'markup': markupController.text,
        'price_adjustment': priceAdjustmentController.text,
        'staff_incentives': staffIncentivesController.text,
        'manager_incentives': managerIncentivesController.text,
        'tax': taxController.text,
        'discount': discountController.text,
        'sc': scController.text,
        'staff': int.tryParse(staffController.text) ?? 0,
        'apilik': apilikController.text,
        'branch_code': branchCodeController.text ?? '',
        'code': codeController.text ?? '',
      });
    } else {
      await db.update(
        'settings',
        {
          'name': nameController.text,
          'address': addressController.text,
          'number': numberController.text,
          'logo': logoController.text,
          'footer': footerController.text,
          'email': emailController.text,
          'buffer_margin': bufferMarginController.text,
          'markup': markupController.text,
          'price_adjustment': priceAdjustmentController.text,
          'staff_incentives': staffIncentivesController.text,
          'manager_incentives': managerIncentivesController.text,
          'tax': taxController.text,
          'discount': discountController.text,
          'sc': scController.text,
          'staff': int.tryParse(staffController.text) ?? 0,
          'apilik': apilikController.text,
          'branch_code': branchCodeController.text ?? '',
          'code': codeController.text ?? '',
          'is_sync': 0,
        },
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }

     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Settings saved'),
          backgroundColor: Colors.green, // Make the snackbar green
          behavior: SnackBarBehavior.floating, // optional, nicer UI
        ),
      );

  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text('Settings')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

  return WillPopScope(
   onWillPop: () async => false, 
   
    child: Scaffold(
      backgroundColor: Colors.grey[300], 
       appBar: AppBar(
      title: const Text(
        'App Settings',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('General Info'),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 24),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildTextField(nameController, 'Name', required: true),
                      _buildTextField(addressController, 'Address', required: true),
                      _buildTextField(numberController, 'Number', required: true),
                    //   _buildTextField(logoController, 'Logo URL'),
                      _buildTextField(footerController, 'Footer', required: true),
                      // _buildTextField(emailController, 'Email', required: true, keyboardType: TextInputType.emailAddress),
                      _buildTextField(codeController, 'Security Code', required: true),
                       
                    ],
                  ),
                ),
              ),
              

              _buildSectionTitle('Sync'),
               Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 24),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                       _buildTextField(branchCodeController, 'Server Code',),
                       _buildTextField(apilikController, 'Server: Ex. https://google.com',),
                    ],
                  ),
                ),
              ),

         


              
            //   _buildSectionTitle('Financial Settings'),
            //   Card(
            //     elevation: 2,
            //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            //     margin: const EdgeInsets.only(bottom: 24),
            //     child: Padding(
            //       padding: const EdgeInsets.all(16),
            //       child: Column(
            //         children: [
            //           _buildTextField(bufferMarginController, 'Buffer Margin', keyboardType: TextInputType.number),
            //           _buildTextField(markupController, 'Markup', keyboardType: TextInputType.number),
            //           _buildTextField(priceAdjustmentController, 'Price Adjustment', keyboardType: TextInputType.number),
            //           _buildTextField(staffIncentivesController, 'Staff Incentives', keyboardType: TextInputType.number),
            //           _buildTextField(managerIncentivesController, 'Manager Incentives', keyboardType: TextInputType.number),
            //           _buildTextField(taxController, 'Tax', keyboardType: TextInputType.number),
            //           _buildTextField(discountController, 'Discount', keyboardType: TextInputType.number),
            //           _buildTextField(scController, 'SC', keyboardType: TextInputType.number),
            //         ],
            //       ),
            //     ),
            //   ),

            //   _buildSectionTitle('Staff & Other'),
            //   Card(
            //     elevation: 2,
            //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            //     margin: const EdgeInsets.only(bottom: 24),
            //     child: Padding(
            //       padding: const EdgeInsets.all(16),
            //       child: Column(
            //         children: [
            //           _buildTextField(staffController, 'Staff', keyboardType: TextInputType.number, required: true),
            //           _buildTextField(apilikController, 'Apilik'),
            //         ],
            //       ),
            //     ),
            //   ),

              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(180, 48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 4,
                    backgroundColor: Theme.of(context).primaryColor,
                    textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  onPressed: _saveSettings,
                  child: Text('Save Settings', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.grey[800],
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool required = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        keyboardType: keyboardType,
        validator: required
            ? (value) {
                if (value == null || value.isEmpty) {
                  return '$label is required';
                }
                return null;
              }
            : null,
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    numberController.dispose();
    logoController.dispose();
    footerController.dispose();
    emailController.dispose();
    bufferMarginController.dispose();
    markupController.dispose();
    priceAdjustmentController.dispose();
    staffIncentivesController.dispose();
    managerIncentivesController.dispose();
    taxController.dispose();
    discountController.dispose();
    scController.dispose();
    staffController.dispose();
    apilikController.dispose();
    super.dispose();
  }
}
