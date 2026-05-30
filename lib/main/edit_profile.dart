
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/model/user_all_details.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:broadcast_events/broadcast_events.dart';
import 'package:cached_network_image/cached_network_image.dart';


class EditProfile extends StatefulWidget{
  EditProfile();

  @override
  _EditProfileState createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile>{
  ProgressDialog? _progressDialog;
  late Future<UserAllDetails>userAllDetails;
  late UserAllDetails _userDetails;
  final _formKey = GlobalKey<FormState>();
  bool _autoValidate=false;
  String _profileImage = '';
  List <String> spinnerItems = ['Teacher', 'Physician', 'Engineer', 'Lawyer', 'Doctor', 'Health Professional',
    'Professor', 'Accountant', 'Other\'s'] ;

  @override
  void initState() {
    super.initState();
    _profileImage=Utils.prefs.getString(SharedPrefs.userProfileKey) ?? "";
    if(_profileImage.isEmpty) _profileImage='';
    userAllDetails = DatabaseHelper().getUserAllDetails();
  }

  @override
  Widget build(BuildContext context) {
    _progressDialog = Utils.getProgressDialog(context, "Updating Profile...");
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Profile"),
        backgroundColor: CustomColor.holoGreen500,
      ),

      body: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
            tileMode: TileMode.clamp,
          ),
        ),
        child:  FutureBuilder<UserAllDetails>(
          future:userAllDetails,
          builder: (context, snapshot) {
            return snapshot.hasData ? getBody(snapshot.data!) : Center(
                child: CircularProgressIndicator(
                  backgroundColor: CustomColor.colorOrange,
                )
            );
          },
        ),
      ),
    );
  }

  Widget getBody(UserAllDetails userAllDetails){
   //  print(_profileImage);
    _userDetails = userAllDetails;
    return SafeArea(
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
          child: Column(
            children: [
              SizedBox(height: 25,),
              Stack(
                children: [
                  ClipOval(
                    child: getProfileWidget(_userDetails.userDetails.profilePic),
                  ),
                  Positioned(
                    bottom: -10,
                    right: 0,
                    child:IconButton(
                        icon: Icon(Icons.camera_alt,),
                        onPressed: (){
                          _getImage();
                        }
                        ),
                  ),
                ],
              ),
              TextFormField(
                initialValue: userAllDetails.userDetails.name,
                validator: (value){
                  if(value != null && value.length<1){
                    return 'Please enter name';
                  }
                  return null;
                },
                onChanged: (value){
                  setState(() {
                    userAllDetails.userDetails.name=value;
                  });
                },
                decoration: InputDecoration(labelText: 'Name*',icon:Icon(Icons.perm_identity),labelStyle: TextStyle(fontWeight: FontWeight.bold), ),
              ),
              TextFormField(
                initialValue: userAllDetails.userDetails.email,
                validator: (value){
                  return validateEmail(value);
                },
                onChanged: (value){
                  setState(() {
                    userAllDetails.userDetails.email=value;
                  });
                },
                decoration: InputDecoration(labelText: 'Email*',icon:Icon(Icons.email),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
              TextFormField(
                initialValue: userAllDetails.userDetails.mob,
                decoration: InputDecoration(labelText: 'Mobile*',icon:Icon(Icons.phone_iphone),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
                readOnly: true,
              ),
              TextFormField(
                initialValue:userAllDetails.userDetails.address,
                validator: (value){
                  if(value != null && value.length<1){
                    return 'Please enter street address';
                  }
                  return null;
                },
                onChanged: (value){
                  setState(() {
                    userAllDetails.userDetails.address=value;
                  });
                },
                decoration: InputDecoration(labelText: 'Address*',icon:Icon(Icons.add_location),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
              TextFormField(
                initialValue:userAllDetails.userDetails.city,
                validator: (value){
                  if(value != null && value.length<1){
                    return 'Please enter city name';
                  }
                  return null;
                },
                onChanged: (value){
                  setState(() {
                    userAllDetails.userDetails.city=value;
                  });
                },
                decoration: InputDecoration(labelText: 'City*',icon:Icon(Icons.location_city),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
              TextFormField(
                initialValue: userAllDetails.userDetails.state,
                validator: (value){
                  if(value != null && value.length<1){
                    return 'Please enter state name';
                  }
                  return null;
                },
                onChanged: (value){
                  setState(() {
                    userAllDetails.userDetails.state=value;
                  });
                },
                decoration: InputDecoration(labelText: 'State*',icon:Icon(Icons.location_city),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
              TextFormField(
                initialValue: userAllDetails.userDetails.country,
                validator: (value){
                  if(value != null && value.length<1){
                    return 'Please enter country name';
                  }
                  return null;
                },
                onChanged: (value){
                  setState(() {
                    userAllDetails.userDetails.country=value;
                  });
                },
                decoration: InputDecoration(labelText: 'Country*',icon:Icon(Icons.my_location),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
              SizedBox(height: 5,),
              Container(
                padding: EdgeInsets.fromLTRB(5, 5, 5, 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: CustomColor.colorAccent, width: 3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.group_work, color: CustomColor.colorAccent),
                        SizedBox(width: 5,),
                        Text("Profession*",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                      ],
                    ),

                    DropdownButton<String>(
                      value: userAllDetails.userDetails.profession.isEmpty ? 'Teacher': userAllDetails.userDetails.profession,
                      isExpanded: true,
                      icon: Icon(Icons.group_work, color: CustomColor.colorAccent),
                      iconSize: 24,
                      elevation: 16,
                      style: TextStyle(color: Colors.black, fontSize: 18),
                      underline: Container(
                        height: 1,
                        color: CustomColor.colorAccent,
                      ),
                      onChanged: (String? data) {
                        setState(() {
                          userAllDetails.userDetails.profession=data ?? "";
                        });
                      },
                      items: spinnerItems.map<DropdownMenuItem<String>>((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                    ),

                    TextFormField(
                      initialValue: userAllDetails.userDetails.natureOfBusiness,
                      validator: (value){
                        if(value != null && value.length<1){
                          return 'Please enter nature of business';
                        }
                        return null;
                      },
                      onChanged: (value){
                        setState(() {
                          userAllDetails.userDetails.natureOfBusiness=value;
                        });
                      },
                      decoration: InputDecoration(hintText: 'Nature of business'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 5,),
              Container(
                padding: EdgeInsets.fromLTRB(5, 5, 5, 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: CustomColor.colorAccent, width: 3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.group_work, color: CustomColor.colorAccent),
                        SizedBox(width: 5,),
                        Text("Spouse*",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                      ],
                    ),
                   Row(
                     children: [
                       Flexible(
                         flex: 3,
                         fit: FlexFit.loose,
                         child: TextFormField(
                           initialValue: userAllDetails.userDetails.spouse,
                           validator: (value){
                             if(value != null && value.length<1){
                               return 'Please enter spouse name';
                             }
                             return null;
                           },
                           decoration: InputDecoration(hintText: 'Name',),
                           onChanged: (value){
                             setState(() {
                               userAllDetails.userDetails.spouse=value;
                             });
                           },
                         ),
                       ),
                       SizedBox(width: 5,),
                       Flexible(
                         flex: 2,
                         fit: FlexFit.loose,
                         child: TextFormField(
                           initialValue: userAllDetails.userDetails.spousePhone,
                           keyboardType: TextInputType.phone,
                           validator: (value){
                             if(value != null && value.length<1){
                               return 'Please enter spouse number';
                             }
                             return null;
                           },
                           decoration: InputDecoration(hintText: 'Mobile',),
                           onChanged: (value){
                             setState(() {
                               userAllDetails.userDetails.spousePhone=value;
                             });
                           },
                         ),
                       ),
                     ],
                   ),
                  ],
                ),
              ),
              SizedBox(height: 5,),
              Container(
                padding: EdgeInsets.fromLTRB(5, 5, 5, 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: CustomColor.colorAccent, width: 3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.group_work, color: CustomColor.colorAccent),
                        SizedBox(width: 5,),
                        Text("Children",style: TextStyle(color: CustomColor.colorAccent,fontWeight: FontWeight.bold),),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=0 ?
                            userAllDetails.userChild[0].name:'',
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[0].name=value;
                              });
                            },
                            decoration: InputDecoration(hintText: 'Name',),
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 1,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=0 ?
                            userAllDetails.userChild[0].age:"",
                            keyboardType: TextInputType.numberWithOptions(signed: false,decimal: false),
                            decoration: InputDecoration(hintText: 'Age',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[0].age=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 2,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue:  userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=0 ?
                            userAllDetails.userChild[0].mobile:"",
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(hintText: 'Mobile',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[0].mobile=value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=1 ?
                            userAllDetails.userChild[1].name:"",
                            decoration: InputDecoration(hintText: 'Name',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[1].name=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 1,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=1 ?
                            userAllDetails.userChild[1].age:"",
                            keyboardType: TextInputType.numberWithOptions(signed: false,decimal: false),
                            decoration: InputDecoration(hintText: 'Age',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[1].age=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 2,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue:  userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=1 ?
                            userAllDetails.userChild[1].mobile:"",
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(hintText: 'Mobile',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[1].mobile=value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=2 ?
                            userAllDetails.userChild[2].name:"",
                            decoration: InputDecoration(hintText: 'Name',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[2].name=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 1,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=2 ?
                            userAllDetails.userChild[2].age:"",
                            keyboardType: TextInputType.numberWithOptions(signed: false,decimal: false),
                            decoration: InputDecoration(hintText: 'Age',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[2].age=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 2,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue:  userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=2 ?
                            userAllDetails.userChild[2].mobile:"",
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(hintText: 'Mobile',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[2].mobile=value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=3 ?
                            userAllDetails.userChild[3].name:"",
                            decoration: InputDecoration(hintText: 'Name',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[3].name=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 1,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=3 ?
                            userAllDetails.userChild[3].age:"",
                            keyboardType: TextInputType.numberWithOptions(signed: false,decimal: false),
                            decoration: InputDecoration(hintText: 'Age',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[3].age=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 2,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue:  userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=3 ?
                            userAllDetails.userChild[3].mobile:"",
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(hintText: 'Mobile',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[3].mobile=value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=4 ?
                            userAllDetails.userChild[4].name:"",
                            decoration: InputDecoration(hintText: 'Name',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[4].name=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 1,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue: userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=4 ?
                            userAllDetails.userChild[4].age:"",
                            keyboardType: TextInputType.numberWithOptions(signed: false,decimal: false),
                            decoration: InputDecoration(hintText: 'Age',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[4].age=value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 5,),
                        Flexible(
                          flex: 2,
                          fit: FlexFit.loose,
                          child: TextFormField(
                            initialValue:  userAllDetails.userChild.isNotEmpty && userAllDetails.userChild.length>=4 ?
                            userAllDetails.userChild[4].mobile:"",
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(hintText: 'Mobile',),
                            onChanged: (value){
                              setState(() {
                                userAllDetails.userChild[4].mobile=value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15,),
              ElevatedButton(
                onPressed: (){
                  if(_formKey.currentState?.validate() ?? false){
                    getUpdateData(userAllDetails);
                  }else{
                    setState(() {
                      _autoValidate =true;
                    });
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: CustomColor.colorAccent),
                child: Text('UPDATE',style: TextStyle(color: CustomColor.colorWhite)),
              ),
              SizedBox(height: 5,),
            ],
          ),
        ),
      ),
    );
  }

  Widget getProfileWidget(String url){
    if(url==null){
      url='';
    }
    return url.length>5 ? CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: 100,
      height: 100,
      filterQuality: FilterQuality.low,
      placeholder: (context, url) => new CircularProgressIndicator(),
    ): Image.asset("assets/graphic.png",height: 100,width: 100,);
  }

  Future _getImage() async {
    try {
      var image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null) {
        _progressDialog?.hide();
      }
      Directory tempDir = await getApplicationDocumentsDirectory();
      String tempPath = tempDir.path;
      var result = await FlutterImageCompress.compressAndGetFile(
        image?.path ?? "",
        tempPath + "/" + _basename(image?.path ?? ""),
        minWidth: 100,
        minHeight: 100,
        quality: 85,
      );
      if (result != null) {
        uploadFileFromDio(File(result.path));
      }
    } catch (e) {
      if(_progressDialog!=null ){
        _progressDialog?.hide();
      }
    }
  }

  void uploadFileFromDio(File photoFile) async {
    try{
      var dio = new Dio();
      double totalSend =0;
      dio.options.baseUrl = 'https://ursindia.in/api';
      dio.options.connectTimeout = Duration(milliseconds: 5000); //5s
      dio.options.receiveTimeout = Duration(milliseconds: 5000);
      _progressDialog?.show();
      _progressDialog?.update(message: 'Uploading...$totalSend%');
      if (photoFile != null && photoFile.path != null && photoFile.path.isNotEmpty) {
        String fileName = _basename(photoFile.path);
        print("File Name : $fileName");
        print("File Size : ${photoFile.lengthSync()}");

        FormData formData = new FormData.fromMap({
          "mob": Utils.prefs.getString(SharedPrefs.mobileKey),
          "uploaded_file": await MultipartFile.fromFile(photoFile.path,filename:_basename(photoFile.path)),

        });
        var response = await dio.post("/photo_upload.php",
            data: formData,
            onSendProgress: (int sent, int total) {
              totalSend = (sent*100)/total;
              _progressDialog?.update(message: 'Uploading...$totalSend%');
              print("total sent $sent total value $total");
            },
            options: Options(
                method: 'POST',
                responseType: ResponseType.json // or ResponseType.JSON
            ));
        if(response.statusCode==200){
          var data = json.decode(response.data);
        //  print(data['profileimage']);
          Utils.showToast("Profile image uploaded");
          Utils.prefs.setString(SharedPrefs.userProfileKey,data['profileimage']);
          _progressDialog?.hide();
          setState(() {
            _userDetails.userDetails.profilePic= data['profileimage'];
            _profileImage = data['profileimage'];
          });
        }else{
          Utils.showToast("Error in profile image upload");
          _progressDialog?.hide();
        }
      }else{
        _progressDialog?.hide();
      }
    }catch(e){
      _progressDialog?.hide();
    }
  }

  String _basename(String path) {
    return path.substring(path.lastIndexOf("/") + 1, path.length);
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

  Future<void> getUpdateData(UserAllDetails userAllDetails) async {
    try {
      _progressDialog?.show();
      String child='';
      userAllDetails.userChild.forEach((element) {
        child=child+element.name+','+element.age+','+element.mobile+'!!!';
      });
      child = child.substring(0,child.lastIndexOf('!!!'));
      userAllDetails.userDetails.profilePic = _profileImage;
      Map<String, String> body = {
        "name":userAllDetails.userDetails.name,
        "mob":userAllDetails.userDetails.mob,
        "signup":'112',
        "email":userAllDetails.userDetails.email,

        "adress":userAllDetails.userDetails.address,
        "city":userAllDetails.userDetails.city,
        "state":userAllDetails.userDetails.state,
        "country":userAllDetails.userDetails.country,
        "professioon":userAllDetails.userDetails.profession,

        "natureOfBisness":userAllDetails.userDetails.natureOfBusiness,
        "spouse_name":userAllDetails.userDetails.spouse,
        "spouse_mob":userAllDetails.userDetails.spousePhone,
        "pass":'123456789',
        "ip_address":'111.2222.44.55',
        "lat":'27.897773',
        "long":'72.81628683216',
        "photo":_profileImage,
        "firstname":'',
        "lastname":'',
        "children":child,
      };
    //  print(body.toString());
      final res = await http.post(Uri.parse(Config.createAccount), body: body);
      if(res.statusCode==200){
    //    print(res.body.toString());
        userAllDetails.userDetails.userType = 'Business';
        Utils.prefs.setString(SharedPrefs.userTypeKey, "Business");
        DatabaseHelper().updateProfileDetails(userAllDetails);
        BroadcastEvents().publish<String>('updateProfile', arguments: _profileImage);
        Utils.showToast("Profile updated successfully!!!");
        _progressDialog?.hide();
        Navigator.pop(context,
            userAllDetails.userDetails.address+'~!@~'
                +userAllDetails.userDetails.city+'~!@~'
                +userAllDetails.userDetails.state+'~!@~'
                +userAllDetails.userDetails.country+'~!@~'
                +userAllDetails.userDetails.email+'~!@~'
                +userAllDetails.userDetails.profession+'~!@~'
                +userAllDetails.userDetails.profilePic+'~!@~'
        );

      }else{
        Utils.showToast("Please try again");
      }
    } catch (e) {
      _progressDialog?.hide();
    }
  }
}
