import 'dart:io';

import 'package:flutter/material.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:flutter/cupertino.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
class Consultant extends StatefulWidget{

  final String title;
  Consultant(this.title);
  @override
  _ConsultantState createState() =>_ConsultantState();
}

class _ConsultantState extends State<Consultant>{
  ProgressDialog? _progressDialog;
  bool _autoValidate=false;
  final _formKey = GlobalKey<FormState>();
  String? _service;
  String? _credentials;
  String? desc1;
  String? desc2;
  String? desc3;
  String? desc4;
  String? desc5;
  File? image1;
  File? image2;
  File? image3;
  File? image4;
  File? image5;
  TextEditingController _nameController = TextEditingController();
  TextEditingController _mobileController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    _progressDialog = Utils.getProgressDialog(context, "Please wait...");
     _nameController = TextEditingController(text: Utils.prefs.getString(SharedPrefs.nameKey));
     _mobileController = TextEditingController(text: Utils.prefs.getString(SharedPrefs.mobileKey));
     _emailController = TextEditingController(text: Utils.prefs.getString(SharedPrefs.emailKey));
    return Scaffold(
     appBar: AppBar(
       title: Text(widget.title),
       leading: IconButton(icon: Platform.isAndroid? Icon(Icons.arrow_back):Icon(Icons.arrow_back_ios), onPressed: (){
         Navigator.of(context).pop();
       }),
     ),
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
      padding: const EdgeInsets.fromLTRB(5, 0,5, 10),
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 5,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(3, 0, 3, 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
              child: TextFormField(
                controller: _nameController,
                validator: (value){
                  if(value == null || value.isEmpty){
                    return 'Please enter name';
                  }
                  return "";
                },
                decoration: InputDecoration(labelText: 'Name',labelStyle: TextStyle(fontWeight: FontWeight.bold) ),
              ),
            ),
            SizedBox(height: 5,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(3, 2, 3, 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
              child: TextFormField(
                controller: _mobileController,
                validator: (value){
                  if(value == null || value.isEmpty){
                    return 'Please enter mobile';
                  }
                  return "";
                },
                decoration: InputDecoration(labelText: 'Mobile',labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
            ),
            SizedBox(height: 5,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(3, 2, 3, 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
              child: TextFormField(
                controller: _emailController,
                validator: (value){
                 return value != null ? validateEmail(value) : "Email is required";
                },
                decoration: InputDecoration(labelText: 'Email',labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
            ),
            SizedBox(height: 5,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(3, 2, 3, 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
              child: TextFormField(
                initialValue: _service,
                validator: (value){
                  if(value == null || value.isEmpty){
                    return "Please enter service";
                  }
                  return "";
                },
                onChanged: (value){
                  _service=value;
                },
                decoration: InputDecoration(labelText: 'Service',labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
            ),
            SizedBox(height: 5,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(3, 2, 3, 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
              child: TextFormField(
                initialValue: _credentials,
                validator: (value){
                  if(value == null || value.isEmpty){
                    return "Please enter credentials";
                  }
                  return "";
                },
                onChanged: (value){
                  _credentials=value;
                },
                decoration: InputDecoration(labelText: 'Credentials',labelStyle: TextStyle(fontWeight: FontWeight.bold),),
              ),
            ),
            SizedBox(height: 5,),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(3, 2, 3, 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: CustomColor.colorAccent,width: 3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Upload Documents',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorAccent),),
                  SizedBox(height: 5,),
                  Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: CustomColor.colorPrimary,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: CustomColor.colorPrimaryDark,width: 3),
                    ),
                    child: GestureDetector(
                      onTap: (){
                        _getImage(1);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.camera_alt),
                          SizedBox(width: 3,),
                          Text('BROWSE FILE',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorWhite),),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: image1!=null,
                    child: Text(image1!=null ? _basename(image1!.path):''),
                  ),
                  TextFormField(
                    initialValue: '',
                    onChanged: (value){
                      desc1=value;
                    },
                    decoration: InputDecoration(hintText: 'Enter Description Here...'),
                  ),
                  SizedBox(height: 2,),
                  Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: CustomColor.colorPrimary,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: CustomColor.colorPrimaryDark,width: 3),
                    ),
                    child: GestureDetector(
                      onTap: (){
                        _getImage(2);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.camera_alt),
                          SizedBox(width: 3,),
                          Text('BROWSE FILE',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorWhite),),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: image2!=null,
                    child: Text(image2!=null ? _basename(image2!.path):''),
                  ),
                  TextFormField(
                    initialValue: '',
                    onChanged: (value){
                      desc2=value;
                    },
                    decoration: InputDecoration(hintText: 'Enter Description Here...'),
                  ),
                  SizedBox(height: 2,),
                  Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: CustomColor.colorPrimary,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: CustomColor.colorPrimaryDark,width: 3),
                    ),
                    child: GestureDetector(
                      onTap: (){
                        _getImage(3);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.camera_alt),
                          SizedBox(width: 3,),
                          Text('BROWSE FILE',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorWhite),),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: image3!=null,
                    child: Text(image3!=null ? _basename(image3!.path):''),
                  ),
                  TextFormField(
                    initialValue: '',
                    onChanged: (value){
                      desc3=value;
                    },
                    decoration: InputDecoration(hintText: 'Enter Description Here...'),
                  ),
                  SizedBox(height: 2,),
                  Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: CustomColor.colorPrimary,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: CustomColor.colorPrimaryDark,width: 3),
                    ),
                    child: GestureDetector(
                      onTap: (){
                        _getImage(4);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.camera_alt),
                          SizedBox(width: 3,),
                          Text('BROWSE FILE',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorWhite),),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: image4!=null,
                    child: Text(image4!=null ? _basename(image4!.path):''),
                  ),
                  TextFormField(
                    initialValue: '',
                    onChanged: (value){
                      desc4=value;
                    },
                    decoration: InputDecoration(hintText: 'Enter Description Here...'),
                  ),
                  SizedBox(height: 2,),
                  Container(
                    width: 150,
                    decoration: BoxDecoration(
                      color: CustomColor.colorPrimary,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: CustomColor.colorPrimaryDark,width: 3),
                    ),
                    child: GestureDetector(
                      onTap: (){
                        _getImage(5);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.camera_alt),
                          SizedBox(width: 3,),
                          Text('BROWSE FILE',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorWhite),),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: image5!=null,
                    child: Text(image5!=null ? _basename(image5!.path):''),
                  ),
                  TextFormField(
                    initialValue: '',
                    onChanged: (value){
                      desc5=value;
                    },
                    decoration: InputDecoration(hintText: 'Enter Description Here...'),
                  ),
                  SizedBox(height: 2,),
                ],
              ),
            ),

            SizedBox(height: 15,),
            ElevatedButton(
              onPressed: (){
                if(_formKey.currentState?.validate() ?? false){
                  uploadFileFromDio();
                }else{
                  setState(() {
                    _autoValidate =true;
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.fromLTRB(20,12,20,12),
                backgroundColor: CustomColor.colorPrimaryDark,
              ),
              child: Text("SUBMIT",style: TextStyle(color: CustomColor.colorWhite,fontWeight: FontWeight.bold),),
            )
          ],
        ),
      ),
    );
  }

  String validateEmail(String value) {
    bool emailValid = RegExp(
        r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(value);
    if ((value.isEmpty || !emailValid)) {
      return "Email address is not valid";
    }
    return "";
  }

  Future _getImage(int index) async {
    try {
      var image = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (image == null) return;
      Directory tempDir = await getApplicationDocumentsDirectory();
      String tempPath = tempDir.path;
      var result = await FlutterImageCompress.compressAndGetFile(
        image.path,
        tempPath + "/" + _basename(image.path),
        minWidth: 300,
        minHeight: 400,
        quality: 85,
      );
      if (result != null) {
        File file = File(result.path);
        switch (index) {
          case 1:
            setState(() {
              image1 = file;
            });
            break;
          case 2:
            setState(() {
              image2 = file;
            });
            break;
          case 3:
            setState(() {
              image3 = file;
            });
            break;
          case 4:
            setState(() {
              image4 = file;
            });
            break;
          case 5:
            setState(() {
              image5 = file;
            });
            break;
        }
      }
        //  uploadFileFromDio(result);
    } catch (e) {
      print(e.toString());
    }
  }

  void uploadFileFromDio() async {
    try{
      var dio = new Dio();
      double totalSend =0;
      dio.options.baseUrl = Config.host;
      dio.options.connectTimeout = Duration(milliseconds: 5000); //5s
      dio.options.receiveTimeout = Duration(milliseconds: 5000);
      _progressDialog?.show();
      _progressDialog?.update(message: 'Uploading...$totalSend%');

      Map<String,dynamic>body = Map();
      body.putIfAbsent("name", () => _nameController.text);
      body.putIfAbsent("mobile", () => _mobileController.text);
      body.putIfAbsent("email", () => _emailController.text);
      body.putIfAbsent("services", () => _service);
      body.putIfAbsent("credential", () => _credentials);

      body.putIfAbsent("description_1", () =>  desc1);
      body.putIfAbsent("description_2", () =>  desc2);
      body.putIfAbsent("description_3", () =>  desc3);
      body.putIfAbsent("description_4", () =>  desc4);
      body.putIfAbsent("description_5", () =>  desc5);

      if (image1 != null && image1!.path.isNotEmpty){
        body.putIfAbsent("attachment_1", () async =>  await MultipartFile.fromFile(image1!.path,filename:_basename(image1!.path)),);
      }
      if (image2 != null && image2!.path.isNotEmpty){
        body.putIfAbsent("attachment_2", () async =>  await MultipartFile.fromFile(image2!.path,filename:_basename(image2!.path)),);
      }

      if (image3 != null && image3!.path.isNotEmpty){
        body.putIfAbsent("attachment_3", () async =>  await MultipartFile.fromFile(image3!.path,filename:_basename(image3!.path)),);
      }

      if (image4 != null && image4!.path.isNotEmpty){
        body.putIfAbsent("attachment_4", () async =>  await MultipartFile.fromFile(image4!.path,filename:_basename(image4!.path)),);
      }

      if (image5 != null && image5!.path.isNotEmpty){
        body.putIfAbsent("attachment_5", () async =>  await MultipartFile.fromFile(image5!.path,filename:_basename(image5!.path)),);
      }

      FormData formData = new FormData.fromMap(body);
      var response = await dio.post(widget.title=='Trainers' ? 'trainer.php':"consultant.php",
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
        Utils.showToast("Submit detail successfully");
        _progressDialog?.hide();
      }else{
        Utils.showToast("Error in sending details");
        _progressDialog?.hide();
      }
    }catch(e){
      _progressDialog?.hide();
    }
  }

  String _basename(String path) {
    return path.substring(path.lastIndexOf("/") + 1, path.length);
  }

}