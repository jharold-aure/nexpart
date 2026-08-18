import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'globals.dart'; // Import your global variables here
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';
import 'package:intl/intl.dart';
import 'dart:async';


import 'package:my_app/widget/global_functions.dart';


import 'package:my_app/helpers/users_db.dart';
import 'package:my_app/helpers/database.dart';
import 'package:my_app/helpers/zkey_db.dart';
import 'package:my_app/helpers/system_settings_db.dart';


class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}


class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool isLoading = false;

  Map<String,dynamic> getduration = {};
  String gettime = '2000-01-01 00:00:00';
  String gettoken = '';

  Map<String,dynamic> zkeydata = {};
  String updated_date = '';

  String? message;
  String? tokendate;
  String? store_code; 

  // bool is_remember = false;


  @override
  void initState() {
    super.initState();
    _getkeyduration();
    _loadSettings();
    // _check_remember();
    // _check_remember_login();
  }

  Future<void> _loadSettings() async {
    final Map<String, dynamic> results = await System_settings.get_settings();
    if (results.isNotEmpty) {
      final s = results;
      setState(() {
        store_code = s['branch_code']?.toString() ?? '';
      });
    }
  }




  //   Future <void> _isRemember_clicked(bool remember) async{
  //     final data = await System_settings.update_isRemember(remember);
  //     if(data){
  //       print('Remember Me : 1');
  //     }else{
  //       print('Remember Me : 0');
  //     }
    
  // }

  //  Future <void> _check_remember() async{
  //     final data = await System_settings.check_isRemember();
  //     if(data > 0){
  //       setState((){
  //         is_remember = true;
  //       });
  //       print('is_remember : True');
  //     }else{
  //       setState((){
  //         is_remember = false;
  //       });
  //       print('is_remember : false');
  //     }
    
  // }


  //  Future <void> _check_remember_login() async{
  //     setState(() => isLoading = true); 
  //     final data = await User_db.check_rememberLogin();
  //     if(data['message'] != null && data['message'] == 'success' ){
  //           globalUsername = data['user']['username'];
  //           globalUserData = data['user'];
  //           globalToken = data['token'] ?? '';
  //            print("Welcome $globalUsername");
  //           setState(() => isLoading = false); 
  //           Navigator.pushReplacementNamed(context, '/orders');  
  //     }else{
  //        setState(() => isLoading = false); 
  //     }
    
  // }













  Future <Map<String,dynamic>> _getkeyduration() async {
  final data = await Zkey_Db.getkeyduration();
  if (data.isNotEmpty){
    setState(() {
    getduration = data ?? {};
    gettime = data['expired_at'];
    gettoken = data['name'] ?? '';
    }); 
    print('$gettime');
  }else{
     getduration = {};
  }
   return getduration ?? {};
  }



  Future <void> _updatetoken(token) async {
  final uri = Uri.parse('$baseUrl/updatetoken').replace(queryParameters:{
    'apptoken': token,
  });
 
      final res = await http.get(uri).timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        throw TimeoutException('The connection has timed out, please try again!');
      },
    );
  if (res.statusCode == 200) {
    final data = json.decode(res.body);
      setState((){
        message = data['message'].toString();
        tokendate = data['tokendate'].toString() ?? '';
      });
      final update = await Zkey_Db.updatetoken(tokendate);
        if(update['message'] == 'SUCCESS'){
          setState((){
              gettime = tokendate.toString() ?? '2000-01-01 00:00:00';
          });
          await showSuccess(context, 'Token Updated'); 
        }else if(update['message'] == 'FAILED'){
         await showError(context, 'Token Updated FAILED');
        }else{
          await showError(context, 'Something Went Wrong');
        }
      
    }else{
   await showError(context, 'Token Updated Failed');
  }

  }




Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      String username = _usernameController.text;
      String password = _passwordController.text;

      print('$username');
      if ((username.isNotEmpty || username != null) || (password.isNotEmpty || password != null)){
      setState(() => isLoading = true);
      try {
      final data = await User_db.login_user(username, password);
      if (data != null && data['message'] == 'success'){  
          globalUsername = data['user']['username'];
          globalUserData = data['user'];
          globalToken = data['token'] ?? '';

          print("Welcome $globalUsername");
          setState(() => isLoading = false); 
          Navigator.pushReplacementNamed(context, '/orders');
        }else if(data != null && data['message'] == 'invalid'){
            setState(() => isLoading = false); 
            _showError('Invalid Credentials');
        }else if(data != null && data['message'] == 'wrong'){
            setState(() => isLoading = false); 
            _showError('Invalid Credentials or Please Try to Check your Internet Connection.');
        }else if(data != null && data['message'] == 'wrongpassword'){
            setState(() => isLoading = false); 
            _showError('Invalid Credentials');
        }else if(data != null && data['message'] == 'notstaff'){
            setState(() => isLoading = false); 
            _showError('Access denied: Staff account required \n \n \n Note: You must use a staff account to proceed');
        }else if(data != null && data['message'] == 'expired'){
            setState(() => isLoading = false); 
            _showError('Token Expired');
        }
        
        else{
            setState(() => isLoading = false); 
            _showError('Something went wrong. Please Try to Open your Internet Connection.');
        }
      }catch (e) {
        setState(() => isLoading = false); 
         print("Login failed: $e"); 
        _showError('Something went wrong. Try again.');
      }
      }



    }
  }

  // void _showError(String message) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Login Failed!'),
  //       content: Text(message),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('OK'),
  //         )
  //       ],
  //     ),
  //   );
  // }
  void _showSuccess(String message) {
  showDialog(
    context: context,
    barrierDismissible: false, // prevents dismiss by tapping outside
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Row(
        children: const [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Success',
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
            backgroundColor: Colors.green,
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




Future <void> _updateUserInfo() async{
    setState(() => isLoading = true); 
    final data = await User_db.updateUserInfo();
    if (data != null && data['message'] == 'success'){  
      _showSuccess('User Details Updated');
      setState(() => isLoading = false); 
    }else{
      _showError('Something Went Wrong');
      setState(() => isLoading = false); 
    }

}


  @override
  Widget build(BuildContext context) {
     String datetimeString = gettime ?? '2000-01-01 00:00:00';
    DateTime dt = DateTime.parse(datetimeString);
    String formatted = DateFormat('MMMM d, y hh:mm a').format(dt);

      return WillPopScope(
      onWillPop: () async => false, 
        child: Scaffold(
          appBar: AppBar(
          title: const Text(
            '',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          leading: Builder(
            builder: (context) => InkWell(
              onTap: () {
                // Scaffold.of(context).openDrawer(); // ✅ opens the drawer
              },
              // child: const Icon(Icons.menu),
            ),
          ),
            backgroundColor: const Color(0xFFF7F9FB),
            foregroundColor: const Color(0xFFF7F9FB), 

            actions:[
              IconButton(
              icon: const Icon(Icons.download, color: Colors.black),
              onPressed:() async{
                await _updateUserInfo();
              }
            ),
            ],
        ),


      backgroundColor: const Color(0xFFF7F9FB),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.blueAccent),
              const SizedBox(height: 20),
               Text('Welcome',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text('Login to continue', style: TextStyle(color: Colors.grey)),
               const Text('version: 1.0.1+3', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 10),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person),
                        labelText: 'Username',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your username';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock),
                        labelText: 'Password',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),


                    //   Row(
                    //   mainAxisAlignment: MainAxisAlignment.end, // ensures it's on the left
                    //   children: [
                    //     Checkbox(
                    //       value: is_remember,
                    //       onChanged: (value) {
                    //         setState(() {
                    //           is_remember = value ?? false;
                    //         });

                    //       _isRemember_clicked(is_remember);
                    //       },
                    //       activeColor: Colors.blueAccent,
                    //       shape: RoundedRectangleBorder(
                    //         borderRadius: BorderRadius.circular(4),
                    //       ),
                    //     ),
                    //     const Text(
                    //       'Remember me',
                    //       style: TextStyle(fontSize: 14),
                    //     ),
                    //   ],
                    // ),


                    
                    const SizedBox(height: 30),
                   SizedBox(
                  width: double.infinity,
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.blueAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('Login', style: TextStyle(fontSize: 16, color: Colors.white)),
                        ),
                     ),

                    

                     
                    const SizedBox(height: 30),      
                         
                    Text('Account Expired at [$formatted]'),  
                    Text('$gettoken'), 
                    Text('$store_code'), 
                    // Text('Token at [$gettoken]'),  
                    InkWell(
                      onTap: () async{
                        final token = gettoken;
                        await _updatetoken(token);
                        print("Button tapped!");
                      },
                      borderRadius: BorderRadius.circular(18), // rounded ripple
                      splashColor: Colors.pink.withOpacity(0.3), // ripple color
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent, // background color
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Update Validity",
                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )

                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
