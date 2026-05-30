import 'package:flutter/material.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/main/edit_profile.dart';
import 'package:ursapp/model/user_details.dart';

class Profile extends StatefulWidget{
  @override
  _ProfileState createState() =>_ProfileState();
}

class _ProfileState extends State<Profile>{
  late Future<UserDetails>userAllDetails;
  var db = DatabaseHelper();
  String _profilePic='';
  late TextEditingController emailController;
  late TextEditingController addressController;
  late TextEditingController professionController;

  @override
  void initState() {
    super.initState();
    _profilePic = Utils.prefs.getString(SharedPrefs.userProfileKey) ?? "";
    userAllDetails = db.getUserDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
            tileMode: TileMode.clamp,
          ),
        ),
        child: SingleChildScrollView(
            child:  FutureBuilder<UserDetails>(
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
      ),
    );
  }
  Widget getBody(UserDetails userDetails){
    emailController = TextEditingController(text: userDetails.email);
    professionController = TextEditingController(text: userDetails.profession);
    addressController = TextEditingController(text: userDetails.address+', '+userDetails.city+', '+userDetails.state+', '+userDetails.country);

    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 0, 25, 0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          SizedBox(height: 25,),
          ClipOval(
            child: getProfileWidget(_profilePic),
          ),
          Text(userDetails.name,style: TextStyle(color: CustomColor.colorAccent,fontSize: 16,fontWeight: FontWeight.bold),),
          Text(userDetails.email,style: TextStyle(color: CustomColor.colorAccent,fontSize: 12,fontWeight: FontWeight.bold),),
          Align(
            alignment: Alignment.centerRight,
            child:InkWell(
              splashColor: CustomColor.colorAccent,
              onTap: () async{
                final result = await Navigator.push(context, Utils.createRoute(EditProfile()));
                if(result!=null &&  result.toString().length>1){
                //  print('result '+result);
                  setState(() {
                     List<String> updatedValue =  result.toString().split("~!@~");
                     userDetails.userType = 'Business';
                     userDetails.address = updatedValue[0];
                     userDetails.city = updatedValue[1];
                     userDetails.state = updatedValue[2];
                     userDetails.country = updatedValue[3];
                     userDetails.email = updatedValue[4];
                     userDetails.profession = updatedValue[5];
                     _profilePic = updatedValue[6].trim();
                  });
                }
              },
              child: Image.asset('assets/profile_setting.png',height: 35,width: 35,),
            ),
          ),
          TextFormField(
            initialValue: userDetails.name,
            showCursor: false,
            decoration: InputDecoration(labelText: 'Name',icon:Icon(Icons.perm_identity),labelStyle: TextStyle(fontWeight: FontWeight.bold), ),
            readOnly: true,
          ),
          TextFormField(
           initialValue: userDetails.mob,
            showCursor: false,
            decoration: InputDecoration(labelText: 'Mobile',icon:Icon(Icons.phone_iphone),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
            readOnly: true,
          ),
          TextFormField(
            controller: emailController,
            showCursor: false,
            decoration: InputDecoration(labelText: 'Email',icon:Icon(Icons.email),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
            readOnly: true,
          ),
          TextFormField(
            controller: addressController,
            showCursor: false,
            decoration: InputDecoration(labelText: 'Address',icon:Icon(Icons.add_location),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
            readOnly: true,
          ),
          TextFormField(
            controller: professionController,
            showCursor: false,
            decoration: InputDecoration(labelText: 'Profession',icon:Icon(Icons.work),labelStyle: TextStyle(fontWeight: FontWeight.bold),),
            readOnly: true,
          ),
          SizedBox(height: 20,),
          Visibility(
            visible: userDetails.userType =='General'? true:false,
            child: ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push(context, Utils.createRoute(EditProfile()));
                print('result '+result);
                if(result.toString().length>1){
                  setState(() {
                    userDetails.userType = 'Business';
                    List<String> updatedValue =  result.toString().split("~!@~");
                    userDetails.address = updatedValue[0];
                    userDetails.city = updatedValue[1];
                    userDetails.state = updatedValue[2];
                    userDetails.country = updatedValue[3];
                    userDetails.email = updatedValue[4];
                    userDetails.profession = updatedValue[5];
                    _profilePic = updatedValue[6].trim();
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: CustomColor.colorAccent,
              ),
              child: Text('BE A BUSINESS USER',style: TextStyle(color: CustomColor.colorWhite),),
            ),
          )
        ],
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

  @override
  void didUpdateWidget(Profile oldWidget) {
    super.didUpdateWidget(oldWidget);
  }

  void editProfile() async{
    final result = await Navigator.push(context, Utils.createRoute(EditProfile()));
    print(result);
    if(result.toString().length>1){
      setState(() {
        _profilePic = "https://myqs-user-picture.s3-us-west-2.amazonaws.com/avatar-general.jpeg";
      });
    }
  }
}