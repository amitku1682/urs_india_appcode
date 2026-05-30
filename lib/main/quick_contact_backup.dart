import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:http/http.dart' as http;
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuickContact extends StatefulWidget{

  final String title;

  QuickContact(this.title);
  @override
  _QuickContactState createState() =>_QuickContactState();
}

class _QuickContactState extends State<QuickContact>{
  ProgressDialog? _progressDialog;
  TextEditingController _nameController = TextEditingController();
  TextEditingController _mobileController = TextEditingController();
  TextEditingController _descController = TextEditingController();
  String _email = "";
  bool _autoValidate=false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Initialize controller values once
    _nameController.text = Utils.prefs.getString(SharedPrefs.nameKey) ?? "";
    _mobileController.text = Utils.prefs.getString(SharedPrefs.mobileKey) ?? "";
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _progressDialog = Utils.getProgressDialog(context, "Please wait...");

    return Scaffold(
     appBar: (widget.title=='Quick Contact')? AppBar(
       title: Text(widget.title),
       leading: IconButton(icon: Platform.isAndroid? Icon(Icons.arrow_back):Icon(Icons.arrow_back_ios), onPressed: (){
         Navigator.of(context).pop();
       }),
     ) : null,
     body:Container(
       height: MediaQuery.of(context).size.height,
       decoration: BoxDecoration(
         gradient: LinearGradient(
           begin: Alignment.bottomCenter,
           end: Alignment.topCenter,
           colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
           tileMode: TileMode.clamp,
         ),
       ),
       child: SafeArea(child: Form(key: _formKey,autovalidateMode: _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,child: getBody())),
     ) ,
   );
  }

  Widget getBody(){
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 25,),
            Image.asset('assets/graphic.png',width: 100,height: 100,),
            SizedBox(height: 25,),
            TextFormField(
              controller: _nameController,
              showCursor: false,
              decoration: InputDecoration(labelText: 'Name',icon:Icon(Icons.perm_identity),labelStyle: TextStyle(fontWeight: FontWeight.bold), ),
              readOnly: true,
            ),
            TextFormField(
              controller: _mobileController,
              showCursor: false,
              decoration: InputDecoration(labelText: 'Mobile',icon:Icon(Icons.phone_iphone),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              readOnly: true,
            ),
            TextFormField(
            //  controller: _emailController,
              initialValue: _email,
              validator: (value){
               return value != null ? validateEmail(value) : "Email is required";
              },
              onChanged: (value){
                _email=value;
              },
              decoration: InputDecoration(labelText: 'Email',icon:Icon(Icons.email),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
            ),
            SizedBox(height: 10,),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
             child: Column(
               children: [
                 Row(
                   children: [
                     Icon(Icons.description,color: CustomColor.colorAccent),
                     SizedBox(width: 10,),
                     Text('Description',style:TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorAccent)),
                   ],
                 ),
                 Padding(
                   padding: const EdgeInsets.fromLTRB(5,0,5,0),
                   child: TextFormField(
                     minLines: 5,
                     maxLines: 6,
                     autofocus: false,
                     controller: _descController,
                     validator: (value){
                       if(value == null || value.isEmpty){
                         return "Please enter description";
                       }
                       return null;
                     },
                     cursorColor: CustomColor.colorAccent,
                     decoration: InputDecoration(hintText: 'Type here...', border: InputBorder.none, errorStyle: TextStyle(color: Colors.red, fontSize: 12)),
                   ),
                 )
               ],
             ),
            ),
            SizedBox(height: 15,),
            ElevatedButton(
              onPressed: () {
                _performSend();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.fromLTRB(20,12,20,12),
                backgroundColor: CustomColor.colorPrimaryDark,
              ),
              child: Text("SEND",style: TextStyle(color: CustomColor.colorWhite,fontWeight: FontWeight.bold),),
            )
          ],
        ),
      ),
    );
  }

  void _performSend() async {
    print("===== _performSend called =====");
    print("Email value: '$_email'");
    print("Description: '${_descController.text}'");

    // Validate email manually first
    String? emailError = validateEmail(_email);
    print("Email validation error: $emailError");

    // Check description
    bool descValid = _descController.text.isNotEmpty;
    print("Description valid: $descValid");

    // Show validation status in alert
    if (emailError != null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("Validation Error"),
          content: Text("Email: $emailError"),
          actions: [TextButton(child: Text("OK"), onPressed: () => Navigator.pop(ctx))],
        ),
      );
      setState(() {
        _autoValidate = true;
      });
      return;
    }

    if (!descValid) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("Validation Error"),
          content: Text("Please enter description"),
          actions: [TextButton(child: Text("OK"), onPressed: () => Navigator.pop(ctx))],
        ),
      );
      return;
    }

    // All validation passed
    print("All validation passed, calling sendDetails()");
    sendDetails();
  }

  String? validateEmail(String value) {
    bool emailValid = RegExp(
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(value);
    if ((value.isEmpty || !emailValid)) {
      return "Email address is not valid";
    }
    return null;
  }

  Future<void> sendDetails() async {
    print("===== sendDetails called =====");

    // Check internet connectivity first
    bool isConnected = await Utils.checkInternetConnection(context);
    print("Internet connected: $isConnected");
    if (!isConnected) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("No Internet"),
          content: Text("Please check your internet connection"),
          actions: [TextButton(child: Text("OK"), onPressed: () => Navigator.pop(ctx))],
        ),
      );
      return;
    }

    try {
      if(Utils.prefs==null){
        Utils.prefs = await SharedPreferences.getInstance();
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Sending..."),
            ],
          ),
        ),
      );

      // Get usertype with default value
      String userType = Utils.prefs.getString(SharedPrefs.userTypeKey) ?? "General";
      if (userType.isEmpty) {
        userType = "General";
      }

      Map<String, String> body = {
        "email":_email,
        "mob":_mobileController.text,
        "usertype":userType,
        "des":_descController.text,
        "feedback": (widget.title=='Feedback')? '1' : '2'
      };

      print("API URL: ${Config.getFeedbackApi}");
      print("Request body: $body");

      final res = await http.post(Uri.parse(Config.getFeedbackApi), body: body);

      print("Response status: ${res.statusCode}");
      print("Response body: ${res.body}");

      // Close progress dialog
      Navigator.of(context).pop();

      if (res.statusCode == 200) {
        // Check if response contains success indicator
        if (res.body.contains("pass") || res.body.contains("success")) {
          setState(() {
            _descController.clear();
            _email = "";
            _autoValidate = false;
          });
          // Show success dialog
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 30),
                  SizedBox(width: 10),
                  Text('Success!'),
                ],
              ),
              content: Text('Thank you for contacting us. We will get back to you soon.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('OK', style: TextStyle(color: CustomColor.colorPrimaryDark, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        } else {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text("Error"),
              content: Text("Unexpected response: ${res.body}"),
              actions: [TextButton(child: Text("OK"), onPressed: () => Navigator.pop(ctx))],
            ),
          );
        }
      } else {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text("Server Error"),
            content: Text("Status: ${res.statusCode}\nPlease try again later."),
            actions: [TextButton(child: Text("OK"), onPressed: () => Navigator.pop(ctx))],
          ),
        );
      }
    } catch (e) {
      Navigator.of(context).pop(); // Close progress dialog
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text("Error"),
          content: Text("Exception: ${e.toString()}"),
          actions: [TextButton(child: Text("OK"), onPressed: () => Navigator.pop(ctx))],
        ),
      );
      print("Exception in sendDetails: ${e.toString()}");
    }
  }

}