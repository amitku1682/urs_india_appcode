import 'dart:async';
import 'dart:convert';
import 'package:intl/intl.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:http/http.dart' as http;
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/main/main_page.dart';
import 'package:ursapp/model/page_id.dart';
import 'package:ursapp/model/user_details.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:ursapp/model/user_download.dart';

class OtpPage extends StatefulWidget{
  @override
  _OtpPageState createState() =>_OtpPageState();
}

class _OtpPageState extends State<OtpPage>{
  ProgressDialog? _progressDialog;
  DatabaseHelper? db;
  String? signature;
  int _otpCodeLength = 4;
  String? name;
  String? mobile;
  String _otpCode = "";
  String? userExits;
  String? otp;
  String? appSignature;

  @override
  void initState() {
    super.initState();
    listenForCode();

    SmsAutoFill().getAppSignature.then((signature) {
      setState(() {
        appSignature = signature;
      });
    });

    if(Utils.prefs==null){
      getSharedPref();
    }else{
      name = Utils.prefs.getString(SharedPrefs.nameKey);
      mobile = Utils.prefs.getString(SharedPrefs.mobileKey);
      otp = Utils.prefs.getString(SharedPrefs.otpKey);
      userExits = Utils.prefs.getString(SharedPrefs.userExistKey);
    }
  }

  listenForCode() async{
    await SmsAutoFill().listenForCode;
  }

  @override
  void dispose() {
    SmsAutoFill().unregisterListener();
    super.dispose();
  }

  getSharedPref() async{
    if(Utils.prefs==null){
      Utils.prefs = await SharedPreferences.getInstance();
      name = Utils.prefs.getString(SharedPrefs.nameKey);
      mobile = Utils.prefs.getString(SharedPrefs.mobileKey);
      otp = Utils.prefs.getString(SharedPrefs.otpKey);
      userExits = Utils.prefs.getString(SharedPrefs.userExistKey);
    }
  }

  @override
  Widget build(BuildContext context) {
    db = DatabaseHelper();
    _progressDialog = Utils.getProgressDialog(context, "Please wait...");
    return Scaffold(
      extendBodyBehindAppBar: true, // Allows gradient to show behind AppBar
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Returns to LoginPage
          },
        ),
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
            tileMode: TileMode.clamp,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 60,),
                  Image.asset('assets/graphic.png',width: 100,height: 100,),
                  SizedBox(height: 60,),
                  Container(
                    width: MediaQuery.of(context).size.width-50,
                    margin: EdgeInsets.fromLTRB(10, 5, 10, 5),
                    padding: EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: CustomColor.colorAccent,width: 3),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.alarm,color: CustomColor.colorAccent,),
                            SizedBox(width: 5,),
                            Text("OTP",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                          ],
                        ),
                        PinFieldAutoFill(
                          currentCode: _otpCode,
                          codeLength: _otpCodeLength,
                          onCodeSubmitted: (code) {
                            if (code != null && code.length == 4) {
                              setState(() { _otpCode = code; });
                              createAccount(code);
                            }
                          },
                          onCodeChanged: (code) {
                            print(code);
                            if (code != null) {
                              setState(() { _otpCode = code; });
                              if (code.length == 4) {
                                createAccount(code);
                              }
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 35,),
                  ElevatedButton(
                    onPressed: ()  {
                      if(_otpCode != null && _otpCode.length == 4){
                        createAccount(_otpCode);
                      }else{
                        Utils.showToast("Please enter 4 digit OTP");
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.fromLTRB(20,12,20,12),
                      backgroundColor: CustomColor.colorPrimaryDark,
                    ),
                    child: Text("VERIFY",style: TextStyle(color: CustomColor.colorWhite,fontWeight: FontWeight.bold),),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> createAccount(String otp) async {
    try {
      _progressDialog?.show();
      _progressDialog?.update(message: "Please wait...");
      Map<String, String> body = {"username":name ?? "", "mob":mobile ?? "", "otp_check":'2', "otp":otp ?? ""};

      final res = await http.post(Uri.parse(Config.createAccount), body: body);
      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        print(data);
        String value = data["value"];
        if(value=="1"){
          // Check appcheck field - default to true if not present
          bool appcheck = true;
          if(data.containsKey("appcheck")){
            appcheck = data["appcheck"] == "true" || data["appcheck"] == true || data["appcheck"] == "1";
            print('appcheck field found: ${data["appcheck"]}, evaluated to: $appcheck');
          } else {
            print('appcheck field not found in response, defaulting to true');
          }

          if(!appcheck){
            // App is not active, show invalid OTP message
            print('App check failed - blocking login');
            _progressDialog?.hide();
            Utils.showToast("Invalid OTP");
            return;
          }

          // App is active, proceed normally
          print('App check passed - proceeding with login');

          // Set login credentials
          Utils.prefs.setBool(SharedPrefs.loginKey, true);
          Utils.prefs.setString(SharedPrefs.dateKey, DateFormat('yyyy-MM-dd hh:mm:ss').format(DateTime.now()));
          Utils.prefs.setString(SharedPrefs.otpKey, _otpCode);

          if(userExits?.contains("true") == true){
            // Existing user - load data in background then navigate
            print('Existing user - loading data');
            getData();
          }else {
            // New user - save details if available, then navigate directly
            print('New user - setting up account');
            Utils.prefs.setString(SharedPrefs.userTypeKey, 'General');

            if(data.containsKey("user_exist_detail")){
              try {
                var userDetail = data["user_exist_detail"]["user_detail"];
                var userOtherDetail = data["user_exist_detail"]["user_other_detail"];

                db?.saveUserDetails(UserDetails(name:name ?? "", mob: mobile ?? "",userType: 'General', email: Utils.prefs.getString(SharedPrefs.emailKey) ?? "",
                  profilePic: userDetail["profileimg"] ?? '', address: userDetail["address"], city: userDetail["city"], state: userDetail["state"], country: userDetail["country"],
                  profession: userOtherDetail["profession"], natureOfBusiness: userOtherDetail["natofbussiness"],
                  spouse: userOtherDetail["spouse"], spousePhone: userOtherDetail["spouseno"],
                ),);
                print('New user details saved');
              } catch (e) {
                print('Error saving new user details: $e');
              }
            }

            // For new users, navigate directly to MainPage
            _progressDialog?.hide();
            await Future.delayed(Duration(milliseconds: 300));
            print('Navigating to MainPage for new user');
            Navigator.pushAndRemoveUntil(context, Utils.createRoute(MainPage()), (route) => false);
          }
        }else{
          Utils.showToast("Wrong OTP");
          _progressDialog?.hide();
        }
      } else {
        print('OTP verification API failed');
        Utils.showToast("Server error. Please try again");
        _progressDialog?.hide();
      }
    } catch (e) {
      print('OTP verification error: $e');
      Utils.showToast("Error: ${e.toString()}");
      _progressDialog?.hide();
      // Navigate to main page anyway to prevent blank screen
      await Future.delayed(Duration(milliseconds: 500));
      Navigator.pushAndRemoveUntil(context, Utils.createRoute(MainPage()), (route) => false);
    }
  }

  Future<void> getData() async {
    try {
      try {
        _progressDialog?.update(message: "Initializing...");
      } catch (e) {
        _progressDialog?.hide();
        _progressDialog?.show();
        _progressDialog?.update(message: "Initializing...");
      }
      db?.emptyTable('MainMaster');
      Map<String, String> body = {"username":name ?? ""};
      final res = await http.post(Uri.parse(Config.getData), body: body);
      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        var dataMain = data['pageid']as List;
        dataMain.forEach((mainData) {
          String categoryName = mainData['category_name'];
          var list = categoryName.split(',');
          list.forEach((category) {
            db?.saveDataMain(PageId(
              title: mainData['title'],
              categoryName: category,
              subCategoryName: mainData['sub_category_name'],
              description: mainData['description'],
              fileLink1: mainData['file1_link'],
              fileTitle1: mainData['file1_title'],
              fileLink2: mainData['file2_link'],
              fileTitle2: mainData['file2_title'],
              fileLink3: mainData['file3_link'],
              fileTitle3: mainData['file3_title'],
              fileLink4: mainData['file4_link'],
              fileTitle4: mainData['file4_title'],
              fileLink5: mainData['file5_link'],
              fileTitle5: mainData['file4_title'],
              viewMore: mainData['view_more'],
            ),);
          });
        });
        getDocumentData();
      } else {
        print('getData API failed - navigating anyway');
        _progressDialog?.hide();
        await Future.delayed(Duration(milliseconds: 300));
        Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
      }
    } catch (e) {
      print('getData error: $e - navigating anyway');
      _progressDialog?.hide();
      await Future.delayed(Duration(milliseconds: 300));
      Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
    }
  }

  Future<void> getDocumentData() async {
    try {
      try {
        _progressDialog?.update(message: "Few more seconds...");
      } catch (e) {
        _progressDialog?.hide();
        _progressDialog?.show();
        _progressDialog?.update(message: "Few more seconds...");
      }
      Map<String, String> body = {"comman_doc":'Default'};
      final res = await http.post(Uri.parse(Config.createAccount), body: body);
      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        var mainData  = data['result'] as List;
        mainData.forEach((element) {
          db?.saveDownloadDetails(UserDownload(
              image: element['image'] ?? '',
              message:  element['message'],
              title:  element['title'],
              timesTamp:  element['datetime'],
              notificationId: element['notification_id'] ?? '',
              url: element['attachment'],
              userType:element['usertype'] ,
              isRead: 1
          ));
        });
        _progressDialog?.hide();
        await Future.delayed(Duration(milliseconds: 300));
        Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
      } else {
        print('Document data API failed - navigating anyway');
        _progressDialog?.hide();
        await Future.delayed(Duration(milliseconds: 300));
        Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
      }
    } catch (e) {
      print('Document data error: $e - navigating anyway');
      _progressDialog?.hide();
      await Future.delayed(Duration(milliseconds: 300));
      Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
    }
  }
}



// import 'dart:async';
// import 'dart:convert';
// import 'package:intl/intl.dart';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:ursapp/constant/config.dart';
// import 'package:ursapp/constant/custom_color.dart';
// import 'package:ursapp/constant/shared_pref.dart';
// import 'package:ursapp/constant/utils.dart';
// import 'package:http/http.dart' as http;
// import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
// import 'package:ursapp/databases/database_helper.dart';
// import 'package:ursapp/main/main_page.dart';
// import 'package:ursapp/model/page_id.dart';
// import 'package:ursapp/model/user_details.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:sms_autofill/sms_autofill.dart';
// import 'package:ursapp/model/user_download.dart';
//
// class OtpPage extends StatefulWidget{
//   @override
//   _OtpPageState createState() =>_OtpPageState();
// }
//
// class _OtpPageState extends State<OtpPage>{
//   ProgressDialog? _progressDialog;
//   DatabaseHelper? db;
//   String? signature;
//   int _otpCodeLength = 4;
//   String? name;
//   String? mobile;
//   String _otpCode = "";
//   String? userExits;
//   String? otp;
//   String? appSignature;
//   @override
//   void initState() {
//     super.initState();
//     listenForCode();
//
//     SmsAutoFill().getAppSignature.then((signature) {
//       setState(() {
//         appSignature = signature;
//       });
//     });
//
//     if(Utils.prefs==null){
//       getSharedPref();
//     }else{
//       name = Utils.prefs.getString(SharedPrefs.nameKey);
//       mobile = Utils.prefs.getString(SharedPrefs.mobileKey);
//       otp = Utils.prefs.getString(SharedPrefs.otpKey);
//       userExits = Utils.prefs.getString(SharedPrefs.userExistKey);
//     }
//
//   }
//
//   listenForCode() async{
//     await SmsAutoFill().listenForCode;
//   }
//
//   @override
//   void dispose() {
//     SmsAutoFill().unregisterListener();
//     super.dispose();
//   }
//
//   getSharedPref() async{
//     if(Utils.prefs==null){
//       Utils.prefs = await SharedPreferences.getInstance();
//       name = Utils.prefs.getString(SharedPrefs.nameKey);
//       mobile = Utils.prefs.getString(SharedPrefs.mobileKey);
//       otp = Utils.prefs.getString(SharedPrefs.otpKey);
//       userExits = Utils.prefs.getString(SharedPrefs.userExistKey);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     db = DatabaseHelper();
//     _progressDialog = Utils.getProgressDialog(context, "Please wait...");
//     return Scaffold(
//       body: Container(
//         height: MediaQuery.of(context).size.height,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.bottomCenter,
//             end: Alignment.topCenter,
//             colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
//             tileMode: TileMode.clamp,
//           ),
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: SingleChildScrollView(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   SizedBox(height: 60,),
//                   Image.asset('assets/graphic.png',width: 100,height: 100,),
//                   SizedBox(height: 60,),
//                   Container(
//                     width: MediaQuery.of(context).size.width-50,
//                       margin: EdgeInsets.fromLTRB(10, 5, 10, 5),
//                       padding: EdgeInsets.all(5),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(5),
//                         border: Border.all(color: CustomColor.colorAccent,width: 3),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Icon(Icons.alarm,color: CustomColor.colorAccent,),
//                               SizedBox(width: 5,),
//                               Text("OTP",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
//                             ],
//                           ),
//                           PinFieldAutoFill(
//                             currentCode: _otpCode,
//                             codeLength: _otpCodeLength,
//                             onCodeSubmitted: (code) {
//                               if (code != null && code.length == 4) {
//                                 createAccount(code!);
//                               }
//                             },
//                             onCodeChanged: (code) {
//                               print(code);
//                               if (code != null && code.length == 4) {
//                                 createAccount(code!);
//                               //  FocusScope.of(context).requestFocus(FocusNode());
//                               }
//                             },
//                           ),
//                         ],
//                       ),
//                   ),
//
//                   SizedBox(height: 35,),
//                   ElevatedButton(
//                     onPressed: ()  {
//                       if(_otpCode!=null && _otpCode.length==4){
//                         createAccount(_otpCode);
//                       }else{
//                         Utils.showToast("Please enter 4 digit OTP");
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       padding: const EdgeInsets.fromLTRB(20,12,20,12),
//                       backgroundColor: CustomColor.colorPrimaryDark,
//                     ),
//                     child: Text("VERIFY",style: TextStyle(color: CustomColor.colorWhite,fontWeight: FontWeight.bold),),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Future<void> createAccount(String otp) async {
//     try {
//       _progressDialog?.show();
//       _progressDialog?.update(message: "Please wait...");
//       Map<String, String> body = {"username":name ?? "", "mob":mobile ?? "", "otp_check":'2', "otp":otp ?? ""};
//
//       final res = await http.post(Uri.parse(Config.createAccount), body: body);
//       if (res.statusCode == 200) {
//         var data = json.decode(res.body);
//         print(data);
//         String value = data["value"];
//         if(value=="1"){
//           // Check appcheck field - default to true if not present
//           bool appcheck = true;
//           if(data.containsKey("appcheck")){
//             appcheck = data["appcheck"] == "true" || data["appcheck"] == true || data["appcheck"] == "1";
//             print('appcheck field found: ${data["appcheck"]}, evaluated to: $appcheck');
//           } else {
//             print('appcheck field not found in response, defaulting to true');
//           }
//
//           if(!appcheck){
//             // App is not active, show invalid OTP message
//             print('App check failed - blocking login');
//             _progressDialog?.hide();
//             Utils.showToast("Invalid OTP");
//             return;
//           }
//
//           // App is active, proceed normally
//           print('App check passed - proceeding with login');
//
//           // Set login credentials
//           Utils.prefs.setBool(SharedPrefs.loginKey, true);
//           Utils.prefs.setString(SharedPrefs.dateKey, DateFormat('yyyy-MM-dd hh:mm:ss').format(DateTime.now()));
//           Utils.prefs.setString(SharedPrefs.otpKey, _otpCode);
//
//           if(userExits?.contains("true") == true){
//             // Existing user - load data in background then navigate
//             print('Existing user - loading data');
//             getData();
//           }else {
//             // New user - save details if available, then navigate directly
//             print('New user - setting up account');
//             Utils.prefs.setString(SharedPrefs.userTypeKey, 'General');
//
//             if(data.containsKey("user_exist_detail")){
//               try {
//                 var userDetail = data["user_exist_detail"]["user_detail"];
//                 var userOtherDetail = data["user_exist_detail"]["user_other_detail"];
//
//                 db?.saveUserDetails(UserDetails(name:name ?? "", mob: mobile ?? "",userType: 'General', email: Utils.prefs.getString(SharedPrefs.emailKey) ?? "",
//                   profilePic: userDetail["profileimg"] ?? '', address: userDetail["address"], city: userDetail["city"], state: userDetail["state"], country: userDetail["country"],
//                   profession: userOtherDetail["profession"], natureOfBusiness: userOtherDetail["natofbussiness"],
//                   spouse: userOtherDetail["spouse"], spousePhone: userOtherDetail["spouseno"],
//                 ),);
//                 print('New user details saved');
//               } catch (e) {
//                 print('Error saving new user details: $e');
//               }
//             }
//
//             // For new users, navigate directly to MainPage
//             _progressDialog?.hide();
//             await Future.delayed(Duration(milliseconds: 300));
//             print('Navigating to MainPage for new user');
//             Navigator.pushAndRemoveUntil(context, Utils.createRoute(MainPage()), (route) => false);
//           }
//         }else{
//           Utils.showToast("Wrong OTP");
//           _progressDialog?.hide();
//         }
//       } else {
//         print('OTP verification API failed');
//         Utils.showToast("Server error. Please try again");
//         _progressDialog?.hide();
//       }
//     } catch (e) {
//       print('OTP verification error: $e');
//       Utils.showToast("Error: ${e.toString()}");
//       _progressDialog?.hide();
//       // Navigate to main page anyway to prevent blank screen
//       await Future.delayed(Duration(milliseconds: 500));
//       Navigator.pushAndRemoveUntil(context, Utils.createRoute(MainPage()), (route) => false);
//     }
//   }
//
//   Future<void> getData() async {
//     try {
//       try {
//         _progressDialog?.update(message: "Initializing...");
//       } catch (e) {
//         _progressDialog?.hide();
//         _progressDialog?.show();
//         _progressDialog?.update(message: "Initializing...");
//       }
//       db?.emptyTable('MainMaster');
//       Map<String, String> body = {"username":name ?? ""};
//       final res = await http.post(Uri.parse(Config.getData), body: body);
//       if (res.statusCode == 200) {
//         var data = json.decode(res.body);
//         var dataMain = data['pageid']as List;
//         dataMain.forEach((mainData) {
//           String categoryName = mainData['category_name'];
//           var list = categoryName.split(',');
//           list.forEach((category) {
//             db?.saveDataMain(PageId(
//               title: mainData['title'],
//               categoryName: category,
//               subCategoryName: mainData['sub_category_name'],
//               description: mainData['description'],
//               fileLink1: mainData['file1_link'],
//               fileTitle1: mainData['file1_title'],
//               fileLink2: mainData['file2_link'],
//               fileTitle2: mainData['file2_title'],
//               fileLink3: mainData['file3_link'],
//               fileTitle3: mainData['file3_title'],
//               fileLink4: mainData['file4_link'],
//               fileTitle4: mainData['file4_title'],
//               fileLink5: mainData['file5_link'],
//               fileTitle5: mainData['file4_title'],
//               viewMore: mainData['view_more'],
//             ),);
//           });
//          });
//         getDocumentData();
//       } else {
//         print('getData API failed - navigating anyway');
//         _progressDialog?.hide();
//         await Future.delayed(Duration(milliseconds: 300));
//         Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
//       }
//     } catch (e) {
//       print('getData error: $e - navigating anyway');
//       _progressDialog?.hide();
//       await Future.delayed(Duration(milliseconds: 300));
//       Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
//     }
//   }
//
//   Future<void> getDocumentData() async {
//     try {
//       try {
//         _progressDialog?.update(message: "Few more seconds...");
//       } catch (e) {
//         _progressDialog?.hide();
//         _progressDialog?.show();
//         _progressDialog?.update(message: "Few more seconds...");
//       }
//       Map<String, String> body = {"comman_doc":'Default'};
//       final res = await http.post(Uri.parse(Config.createAccount), body: body);
//       if (res.statusCode == 200) {
//         var data = json.decode(res.body);
//         var mainData  = data['result'] as List;
//         mainData.forEach((element) {
//           db?.saveDownloadDetails(UserDownload(
//             image: element['image'] ?? '',
//             message:  element['message'],
//             title:  element['title'],
//             timesTamp:  element['datetime'],
//             notificationId: element['notification_id'] ?? '',
//             url: element['attachment'],
//             userType:element['usertype'] ,
//             isRead: 1
//           ));
//         });
//         _progressDialog?.hide();
//         await Future.delayed(Duration(milliseconds: 300));
//         Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
//       } else {
//         print('Document data API failed - navigating anyway');
//         _progressDialog?.hide();
//         await Future.delayed(Duration(milliseconds: 300));
//         Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
//       }
//     } catch (e) {
//       print('Document data error: $e - navigating anyway');
//       _progressDialog?.hide();
//       await Future.delayed(Duration(milliseconds: 300));
//       Navigator.pushAndRemoveUntil(context,  Utils.createRoute(MainPage()), (route) => false);
//     }
//   }
// }