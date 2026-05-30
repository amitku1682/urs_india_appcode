import 'dart:io';
import 'package:flutter/material.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class QuickContact extends StatefulWidget{
  final String title;
  QuickContact(this.title);

  @override
  _QuickContactState createState() =>_QuickContactState();
}

class _QuickContactState extends State<QuickContact>{
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = Utils.prefs.getString(SharedPrefs.nameKey) ?? "";
    _mobileController.text = Utils.prefs.getString(SharedPrefs.mobileKey) ?? "";
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _descController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: (widget.title=='Quick Contact')? AppBar(
       title: Text(widget.title),
       leading: IconButton(
         icon: Platform.isAndroid? Icon(Icons.arrow_back):Icon(Icons.arrow_back_ios),
         onPressed: () => Navigator.of(context).pop(),
       ),
     ) : null,
     body:Container(
       height: MediaQuery.of(context).size.height,
       decoration: BoxDecoration(
         gradient: LinearGradient(
           begin: Alignment.bottomCenter,
           end: Alignment.topCenter,
           colors: [Colors.grey[300]!,CustomColor.holoGreen500],
           tileMode: TileMode.clamp,
         ),
       ),
       child: SafeArea(
         child: Padding(
           padding: const EdgeInsets.all(25),
           child: SingleChildScrollView(
             child: Column(
               children: [
                 SizedBox(height: 25),
                 Image.asset('assets/graphic.png',width: 100,height: 100),
                 SizedBox(height: 25),

                 TextField(
                   controller: _nameController,
                   readOnly: true,
                   decoration: InputDecoration(
                     labelText: 'Name',
                     icon: Icon(Icons.perm_identity),
                     labelStyle: TextStyle(fontWeight: FontWeight.bold),
                   ),
                 ),

                 TextField(
                   controller: _mobileController,
                   readOnly: true,
                   decoration: InputDecoration(
                     labelText: 'Mobile',
                     icon: Icon(Icons.phone_iphone),
                     labelStyle: TextStyle(fontWeight: FontWeight.bold),
                   ),
                 ),

                 TextField(
                   controller: _emailController,
                   decoration: InputDecoration(
                     labelText: 'Email',
                     icon: Icon(Icons.email),
                     labelStyle: TextStyle(fontWeight: FontWeight.bold),
                   ),
                 ),

                 SizedBox(height: 10),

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
                          SizedBox(width: 10),
                          Text('Description',style:TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorAccent)),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(5,0,5,0),
                        child: TextField(
                          minLines: 5,
                          maxLines: 6,
                          controller: _descController,
                          cursorColor: CustomColor.colorAccent,
                          decoration: InputDecoration(
                            hintText: 'Type here...',
                            border: InputBorder.none,
                          ),
                        ),
                      )
                    ],
                  ),
                 ),

                 SizedBox(height: 15),

                 ElevatedButton(
                   onPressed: () async {
                     // Simple validation
                     if (_emailController.text.isEmpty) {
                       ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text('Please enter email')),
                       );
                       return;
                     }

                     if (_descController.text.isEmpty) {
                       ScaffoldMessenger.of(context).showSnackBar(
                         SnackBar(content: Text('Please enter description')),
                       );
                       return;
                     }

                     // Show loading
                     showDialog(
                       context: context,
                       barrierDismissible: false,
                       builder: (ctx) => Center(child: CircularProgressIndicator()),
                     );

                     try {
                       // Get usertype
                       String userType = Utils.prefs.getString(SharedPrefs.userTypeKey) ?? "General";

                       // Send data
                       final response = await http.post(
                         Uri.parse(Config.getFeedbackApi),
                         body: {
                           "email": _emailController.text,
                           "mob": _mobileController.text,
                           "usertype": userType,
                           "des": _descController.text,
                           "feedback": (widget.title=='Feedback')? '1' : '2',
                         },
                       );

                       // Close loading
                       Navigator.of(context).pop();

                       // Show result
                       if (response.statusCode == 200 && response.body.contains("pass")) {
                         _descController.clear();
                         _emailController.clear();

                         showDialog(
                           context: context,
                           builder: (ctx) => AlertDialog(
                             title: Text('Success!'),
                             content: Text('Thank you for contacting us.'),
                             actions: [
                               TextButton(
                                 onPressed: () => Navigator.pop(ctx),
                                 child: Text('OK'),
                               ),
                             ],
                           ),
                         );
                       } else {
                         showDialog(
                           context: context,
                           builder: (ctx) => AlertDialog(
                             title: Text('Error'),
                             content: Text('Failed to send. Please try again.'),
                             actions: [
                               TextButton(
                                 onPressed: () => Navigator.pop(ctx),
                                 child: Text('OK'),
                               ),
                             ],
                           ),
                         );
                       }
                     } catch (e) {
                       Navigator.of(context).pop();
                       showDialog(
                         context: context,
                         builder: (ctx) => AlertDialog(
                           title: Text('Error'),
                           content: Text('Exception: ${e.toString()}'),
                           actions: [
                             TextButton(
                               onPressed: () => Navigator.pop(ctx),
                               child: Text('OK'),
                             ),
                           ],
                         ),
                       );
                     }
                   },
                   style: ElevatedButton.styleFrom(
                     padding: const EdgeInsets.fromLTRB(20,12,20,12),
                     backgroundColor: CustomColor.colorPrimaryDark,
                   ),
                   child: Text("SEND",style: TextStyle(color: CustomColor.colorWhite,fontWeight: FontWeight.bold)),
                 )
               ],
             ),
           ),
         ),
       ),
     ) ,
   );
  }
}
