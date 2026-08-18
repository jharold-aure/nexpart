import 'package:flutter/material.dart';
import 'app_drawer.dart';
import 'login_page.dart';
import 'package:http/http.dart' as http; // api
import 'constants.dart';   // base url
import 'dart:convert';  //json decode
import 'package:my_app/helpers/zkey_db.dart';
import 'package:device_info_plus/device_info_plus.dart'; // device info
import 'dart:io'; // device info
// import 'package:platform_device_id/platform_device_id.dart'; //device id

import 'dart:async';
import 'package:url_launcher/url_launcher.dart';


class MainPage extends StatefulWidget {
  const MainPage({super.key});

 @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {

final TextEditingController _companyNameController = TextEditingController(); // define this in your State
final TextEditingController _companyAddressController = TextEditingController(); // define this in your State
final TextEditingController _contactNumberController = TextEditingController(); // define this in your State
final TextEditingController _accessTokenController = TextEditingController(); // define this in your State

String? phoneModel;
String? phoneVersion;
String? phoneId;
String? message;
bool isLoading = false;


int? months;
int? days;
int? hrs;
int? mins;



String? deviceId;

  @override
  void initState() {
    super.initState();
    _getDeviceInfo();
  }

Future<void> _launchSignUpUrl() async {
  final Uri url = Uri.parse('https://dealmakers.avlacorp.com/');
  
  try {
    // Open in external browser
    await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (e) {
    // Show error if it fails
    _showError('Could not open the link');
  }
}

 void _showError(String message) {
  showDialog(
    context: context,
    barrierDismissible: false, // prevents dismiss by tapping outside
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Row(
        children: const [
          Icon(Icons.error_outline, color: Colors.red),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Login Failed!',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 16),
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'OK',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}


Future<void> _getDeviceInfo() async {
  final deviceInfo = DeviceInfoPlugin();

  if (Platform.isAndroid) {
    final androidInfo = await deviceInfo.androidInfo; 
    setState((){
      phoneModel = androidInfo.model;
      phoneVersion = androidInfo.version.release;
      phoneId = androidInfo.id;
    });
    
    print('Model: ${phoneModel}');
    print('OS Version: Android ${phoneVersion}');
    print("Android ID: ${phoneId}");
    // print('Android ID: ${androidInfo.fingerprint}');


    // final id = await PlatformDeviceId.getDeviceId;
    // print('Device ID: ${id}');
  } else if (Platform.isIOS) {
    final iosInfo = await deviceInfo.iosInfo;
    print('Model: ${iosInfo.utsname.machine}');
    print('OS Version: iOS ${iosInfo.systemVersion}');
  }
}
    
Future<void> _submitKey(
  String companyname,
  String companyaddress,
  String contactnumber,
  String? token,
  String? model,
  String? version,
  String? buildnumber,

  ) async {
      setState(() {
        isLoading = true; 
      });
    try {
    final uri = Uri.parse('$baseUrl/keytoken').replace(queryParameters: {
    'companyname': companyname.toString(),
    'companyaddress': companyaddress.toString(),
    'contactnumber': contactnumber.toString(),
    'token': token.toString(),
    'model': model.toString(),
    'version': version.toString(),
    'buildnumber': buildnumber.toString(),
    });
      
      print('url: $uri');

      final res = await http.get(uri).timeout(Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          message = data['message'];    
           months = data['months'];   
           days = data['days'];  
           hrs = data['hrs'];   
           mins = data['mins'];   
        });
        print('Duration: $months, $days, $hrs, $mins' );
         _verify(message, token, companyname, companyaddress, contactnumber, months, days, hrs, mins);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something Went Wrong! ')), );
        setState(() {isLoading = false; });
      }
    }catch (e){
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something Went Wrong! Please Check your Internet')), );
        print('$e');
        setState(() {isLoading = false; });
    }
    
  }


Future <void> _verify(
String? message, 
String? token,
String? companyname, 
String? companyaddress, 
String? contactnumber, 
int? months,
int? days,
int? hrs,
int? mins,


)async{
if(token != null){
if(message == 'failed'){
   ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Invalid Token! Please Contact your Provider')), );
    setState(() {isLoading = false; });
}
else if(message == 'used'){
   ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(content: Text('Token Already Used! Please Contact your Provider')), );
  setState(() {isLoading = false; });
}
  else if(message == 'success'){
   final bool success = await Zkey_Db.saveZKey(token, companyname, companyaddress, contactnumber, months, days, hrs, mins );
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Token Verification Success')), );
        Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => LoginPage()));
     
      }
      else{
        ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(content: Text('Failed Saving Data! Please Contact your Provider')), );
         setState(() {isLoading = false; });

      }
  }
}else{
  ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Token! Please Contact your Provider')), );
        setState(() {isLoading = false; });
      
}
}


  @override
  Widget build(BuildContext context) {
  return WillPopScope(
   onWillPop: () async => false, 
    child: Scaffold(
      backgroundColor: Colors.grey[200], // soft background
      body: Center(
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 30),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Enter Your Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                  TextField(
                  controller: _companyNameController,
                    decoration: InputDecoration(
                    labelText: 'Business Name',
                    border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: const Icon(Icons.business),
                  ),
                ),
                 const SizedBox(height: 20),
                  TextField(
                  controller: _companyAddressController,
                    decoration: InputDecoration(
                    labelText: 'Business Address',
                    border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: const Icon(Icons.location_on),
                  ),
                ),
                 const SizedBox(height: 20),
                  TextField(
                  controller: _contactNumberController,
                    decoration: InputDecoration(
                    labelText: 'Contact Number',
                    border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                ),
                 const SizedBox(height: 25),
                TextField(
                  controller: _accessTokenController,
                    decoration: InputDecoration(
                    labelText: 'Access Token',
                    border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    ),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                 width :   isLoading 
                      ? 40: double.infinity,
                  child:isLoading
                  ? CircularProgressIndicator(
                          strokeWidth: 3,
                        )
                    : ElevatedButton(
                     onPressed: () async {
                      final companyname = _companyNameController.text.trim();
                      final companyaddress = _companyAddressController.text.trim();
                      final contactnumber = _contactNumberController.text.trim();
                      final token = _accessTokenController.text.trim();
                      final model = phoneModel;
                      final version = phoneVersion;
                      final buildnumber  = phoneId;
                       if ( token.isNotEmpty &&
                            companyname.isNotEmpty &&
                            companyaddress.isNotEmpty &&
                            contactnumber.isNotEmpty){
                            print('token: $token');
                            print('companyname: $companyname');
                            print('companyaddress: $companyaddress');
                            print('contactnumber: $contactnumber');
                            print('Clicked Token: $token'); 
                            await _submitKey(
                            companyname,
                            companyaddress,
                            contactnumber,
                            token,
                            model,
                            version,
                            buildnumber,
                            );    
                       }
                       else {
                         print('error: $token'); 
                       }
                             
                    },
                    style: ElevatedButton.styleFrom(
                       backgroundColor: Colors.pink,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'Submit',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),

              //  Row(
              //   mainAxisAlignment: MainAxisAlignment.end, // align to right
              //   children: [
              //     TextButton(
              //       onPressed: () {
              //         Navigator.push(
              //           context,
              //           MaterialPageRoute(builder: (context) => const LoginPage()),
              //         );
              //       },
              //       child: const Text(
              //         'LogIn Page',
              //         style: TextStyle(fontSize: 12),
              //       ),
              //     ),
              //   ],
              // ),

              //  Padding(
              //           padding: const EdgeInsets.only(top: 20),
              //           child: Row(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: [
              //               const Text("Don't have Token? "),
              //               GestureDetector(
              //                 onTap: _launchSignUpUrl,
              //                 child: const Text(
              //                   "Sign Up Here!",
              //                   style: TextStyle(
              //                     color: Colors.blueAccent,
              //                     fontWeight: FontWeight.bold,
              //                     decoration: TextDecoration.underline,
              //                   ),
              //                 ),
              //               ),
              //             ],
              //         ),
              //       ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  }
}
