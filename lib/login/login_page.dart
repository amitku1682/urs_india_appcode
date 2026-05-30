import 'dart:convert';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/push_nofitications.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/login/otp_page.dart';
import 'package:ursapp/model/user_child.dart';
import 'package:ursapp/model/user_details.dart';
import 'package:ursapp/model/user_download.dart';
import 'package:ursapp/model/user_notification.dart';

class LoginPage extends StatefulWidget{
  @override
  _LoginPageState createState() =>_LoginPageState();
}

class _LoginPageState extends State<LoginPage>{
  String? _name;
  String _email='';
  String? _mobile;
  String _countryCode='91';
  bool _autoValidate=false;
  ProgressDialog? _progressDialog;
  final _formKey = GlobalKey<FormState>();
  late DatabaseHelper db;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    db = DatabaseHelper();
    _progressDialog = Utils.getProgressDialog(context, "Creating...");
    return Scaffold(
      body: Form(
        key: _formKey,
        autovalidateMode: _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: Container(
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
                    SizedBox(height: 40,),
                    Image.asset('assets/graphic.png',width: 100,height: 100,),
                    SizedBox(height: 40,),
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
                                Icon(Icons.perm_identity,color: CustomColor.colorAccent,),
                                SizedBox(width: 5,),
                                Text("Name",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                              ],
                            ),
                            TextFormField(
                              autofocus: true,
                              enableSuggestions: true,
                              keyboardType: TextInputType.name,
                              validator: (value){
                                if(value?.isEmpty ?? true){
                                  return "Please enter your name";
                                }else{
                                  return null;
                                }
                              },
                              onChanged: (value) {
                                setState(() {
                                  _name = value;
                                });
                              },
                              decoration: InputDecoration(
                                hintText: 'Name',
                              ),
                            )
                          ],
                        ),
                    ),
                    Container(
                      margin: EdgeInsets.fromLTRB(10, 5, 10, 5),
                      padding: EdgeInsets.all(5),
                      width: MediaQuery.of(context).size.width-50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: CustomColor.colorAccent,width: 3),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.phone_iphone,color: CustomColor.colorAccent,),
                              SizedBox(width: 5,),
                              Text("Mobile",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                            ],
                          ),
                          Row(
                            children: [
                              Flexible(
                                flex: 1,
                                fit: FlexFit.loose,
                                child: Container(
                                  child: CountryCodePicker(
                                    onChanged: _onCountryChange,
                                    initialSelection: '+91',
                                    favorite: ['+91','IN'],
                                    showCountryOnly: false,
                                    padding: EdgeInsets.zero,
                                    showOnlyCountryWhenClosed: false,
                                    alignLeft: true,
                                  ),
                                ),
                              ),
                              Flexible(
                                fit: FlexFit.loose,
                                flex: 2,
                                child:  Container(
                                  margin: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                  child: TextFormField(
                                    keyboardType: TextInputType.phone,
                                    validator: (value){
                                      if(value?.isEmpty ?? true){
                                        return 'Please enter mobile number';
                                      }else
                                        return null;
                                    },
                                    onChanged: (value) {
                                      setState(() {
                                        _mobile = _countryCode+value;
                                      });
                                    },
                                    decoration: InputDecoration(
                                      hintText: 'Mobile',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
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
                              Icon(Icons.email,color: CustomColor.colorAccent,),
                              SizedBox(width: 5,),
                              Text("Email",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                            ],
                          ),
                          TextFormField(
                            enableSuggestions: true,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (value) {
                              setState(() {
                                _email = value;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: 'Email (Optional)',
                            ),
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 35,),
                    ElevatedButton(
                      onPressed: (){
                        print("Button clicked!");
                        if(_formKey.currentState?.validate() ?? false){
                          print("Validation passed, creating account...");
                          String fbToken = '';
                          try {
                            if(Utils.prefs != null) {
                              fbToken = Utils.prefs.getString(SharedPrefs.firebaseToken) ?? '';
                            }
                          } catch (e) {
                            print("Error getting firebase token: $e");
                          }
                          createAccount(name: _name ?? '',mob: _mobile ?? '',email: _email,fbid: fbToken);
                        }else{
                          print("Validation failed");
                          Utils.showToast("Please fill all required fields");
                          setState(() {
                            _autoValidate =true;
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.fromLTRB(8,8,8,8),
                        backgroundColor: CustomColor.colorPrimaryDark,
                      ),
                      child: Padding(
                        padding:  const EdgeInsets.fromLTRB(12,4,12,4),
                        child: Text("REQUEST OTP",style: TextStyle(color: CustomColor.colorWhite,fontWeight: FontWeight.bold),),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onCountryChange(CountryCode countryCode) {
    setState(() {
      _countryCode = countryCode.toString().replaceAll("+", "");
    });
    print("New Country selected: " + countryCode.toString());
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Email is optional
    }
    bool emailValid = RegExp(
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(value);
    if (!emailValid) {
      return "Email address is not valid";
    }
    return null;
  }

  Future<void> createAccount({required String name, required String mob, required String email, required String fbid}) async {
    print('createAccount called with name: $name, mob: $mob');
    try {
      if(Utils.prefs==null){
        print('Utils.prefs is null, initializing...');
        Utils.prefs = await SharedPreferences.getInstance();
        print('Utils.prefs initialized in createAccount');
      }
      _progressDialog?.show();
      _progressDialog?.update(message: "Please wait...");
      print('Making API call to: ${Config.createAccount}');
      Map<String, String> body = {"username":name, "mob":mob, "otp_check":'1', "fbid":fbid ?? '', 'email':email, 'flutter':'1'};
      print('Request body: $body');
      final res = await http.post(Uri.parse(Config.createAccount), body: body).timeout(Duration(seconds: 30));
      print('Response status code: ${res.statusCode}');
      print('Response body: ${res.body}');
      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        String otp = data["otp"];
        String userExit = data["user_exist"];
        print('OTP = '+otp);
        if(otp.length>1){

          Utils.prefs.setString(SharedPrefs.nameKey, name);
          Utils.prefs.setString(SharedPrefs.mobileKey, mob);
          Utils.prefs.setString(SharedPrefs.emailKey, email);

          Utils.prefs.setString(SharedPrefs.userExistKey, userExit);
          Utils.prefs.setString(SharedPrefs.otpKey, otp);
          Utils.prefs.setString(SharedPrefs.userTypeKey, 'General');

          if(userExit.contains("true")){
            print('Existing user detected');
            Utils.showToast('Existing user - loading data...');
            var userDetail = data["user_exist_detail"]["user_detail"];
            var userOtherDetail = data["user_exist_detail"]["user_other_detail"];
            var userNotification = data["user_exist_detail"]["user_notification"] as List;

            db.emptyTable('UserMaster');
            db.emptyTable('ChildMaster');
            db.emptyTable('NotificationMaster');
            db.emptyTable('DownloadMaster');
            db.emptyTable('MainMaster');

            String userType = userDetail["usertype"];
            if(userType=="Bussiness" || userType=="Business"){
              userType = 'Business';
              Utils.prefs.setString(SharedPrefs.userTypeKey, 'Business');
            }else{
              Utils.prefs.setString(SharedPrefs.userTypeKey, 'General');
            }

            db.saveUserDetails(UserDetails(name:name, mob: mob, email: email, profilePic: userDetail["profileimg"] ?? '', address: userDetail["address"], city: userDetail["city"],
              state: userDetail["state"], country: userDetail["country"], userType: userType,
              profession: userOtherDetail["profession"], natureOfBusiness: userOtherDetail["natofbussiness"],
              spouse: userOtherDetail["spouse"], spousePhone: userOtherDetail["spouseno"],
            ),);

            for(int i=1; i<=5; i++){
              db.saveChildDetails(UserChild(
                name: userOtherDetail['children$i'],
                age: userOtherDetail['cage$i'],
                mobile: userOtherDetail['c_mobile$i'],
              ));
            }

            db.getCount().then((value) => {
              for(int i=value ?? 0;i<=5;i++){
                db.saveChildDetails(UserChild(
                  name: "",
                  age: "",
                  mobile: "",
                ))
              }
            });
            userNotification.forEach((element) {
              String type = element["type"];
              if(type=="Notification"){
                db.saveNotificationDetails(UserNotification(
                  image: element['image'],
                  message:  element['message'],
                  title:  element['title'],
                  timesTamp:  element['timestamp'],
                  notificationId:  element['notification_id'],
                  isRead: 1
                ));
              }else if(type=="Download"){
                String userType = element['usertype'];
                if(userType=='Bussiness'){
                  userType = 'Business';
                }
                db.saveDownloadDetails(UserDownload(
                  image: element['image'],
                  message:  element['message'],
                  title:  element['title'],
                  timesTamp:  element['timestamp'],
                  notificationId:  element['notification_id'],
                    userType: userType,
                    url: element['subject'],
                    isRead: 1));
              }
            });
            sendOtp(mob);
          } else {
            // New user - OTP already received from createAccount API, navigate to OTP page
            print('New user - navigating to OTP page. OTP: $otp, userExit: $userExit');
            Utils.showToast('New user - Opening OTP screen...');
            _progressDialog?.hide();
            Future.delayed(Duration(milliseconds: 300), () {
              Navigator.push(context, Utils.createRoute(OtpPage(),),);
            });
          }
        } else {
          print('OTP length invalid: ${otp.length}');
          _progressDialog?.hide();
          Utils.showToast('OTP not send, try again');
        }
      } else {
        _progressDialog?.hide();
        Utils.showToast('Server error. Please try again');
      }
    } catch (e) {
      _progressDialog?.hide();
      print('Create account error: $e');
      Utils.showToast('Error: ${e.toString()}');
    }
  }

  Future<void> sendOtp(String mob) async {
    try {
      print('sendOtp called for mob: $mob');
      Map<String, String> body = {"mob":mob};
      final res = await http.post(Uri.parse(Config.sendOtpApi), body: body).timeout(Duration(seconds: 30));
      print('sendOtp response: ${res.statusCode}');

      _progressDialog?.hide();
      await Future.delayed(Duration(milliseconds: 300));

      if (res.statusCode == 200) {
        Utils.showToast('OTP sent successfully');
        Navigator.push(context, Utils.createRoute(OtpPage(),),);
      } else {
        // Even if OTP API fails, still navigate to OTP page
        // User can manually enter OTP received via SMS
        print('OTP API failed with status: ${res.statusCode}');
        Utils.showToast('Opening OTP screen...');
        Navigator.push(context, Utils.createRoute(OtpPage(),),);
      }
    } catch (e) {
      _progressDialog?.hide();
      print('Send OTP error: $e');
      // Still navigate to OTP page even if API fails
      await Future.delayed(Duration(milliseconds: 300));
      Utils.showToast('Opening OTP screen...');
      Navigator.push(context, Utils.createRoute(OtpPage(),),);
    }
  }
}