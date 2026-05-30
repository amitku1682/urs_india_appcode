import 'dart:convert';
import 'dart:io';

import 'package:badges/badges.dart' as badges;
import 'package:broadcast_events/broadcast_events.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/login/login_page.dart';
import 'package:ursapp/main/document.dart';
import 'package:ursapp/main/download.dart';
import 'package:ursapp/main/edit_profile.dart';
import 'package:ursapp/main/home_page.dart';
import 'package:ursapp/main/my_notification.dart';
import 'package:ursapp/main/profile.dart';
import 'package:ursapp/main/quick_contact.dart';
import 'package:ursapp/main/training_calender.dart';
import 'package:ursapp/model/page_id.dart';
import 'package:store_redirect/store_redirect.dart';


class MainPage extends StatefulWidget{
  @override
  _MainPageState createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>{
  late Widget currentWidget;
  String currentTitle='Home';
  String appVersion= '3.1.4';
  List<DrawerItem>drawerItemLIst = [];
  int _unreadNotification =0;
  int _unreadDownload =0;
  int _unreadDocument =0;

  @override
  void initState() {
    PackageInfo.fromPlatform().then((PackageInfo packageInfo) {
      appVersion = packageInfo.version;
    });

    drawerItemLIst.add(DrawerItem( title:"Home", icons:"assets/home.png", index: 1,isActive: true));
    drawerItemLIst.add(DrawerItem( title:"Profile", icons:"assets/profile_setting.png", index: 2,isActive: false));
    drawerItemLIst.add(DrawerItem( title:"Downloads", icons:"assets/downloadicon.png", index: 3,isActive: false));
    drawerItemLIst.add(DrawerItem( title:"My Documents", icons:"assets/downloadicon.png", index: 4,isActive: false));
    drawerItemLIst.add(DrawerItem( title:"Notifications", icons:"assets/notifications.png", index: 5,isActive: false));
    drawerItemLIst.add(DrawerItem( title:"Feedback", icons:"assets/dfeedback.png",index: 6,isActive: false));

    currentWidget = getCurrentPage(1);
    onUpdateNotification();
    super.initState();
    loggedUser();
    BroadcastEvents().subscribe<String>('updateProfile', (message) {
      setState(() {});
    });

    BroadcastEvents().subscribe<String>('UPDATE_URS_NOTIFICATION', (message) {
      setState(() {
        onUpdateNotification();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const List<String> menuItemList = const <String>[
      "Logout",
    ];
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(currentTitle),
          leading: Builder(
            builder: (context) => IconButton(
              icon: new Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
          actions: [
            IconButton(
              icon: Image.asset(
                'assets/quick_contact.png',
              ),
              onPressed: () {
                Navigator.push(
                    context, Utils.createRoute(QuickContact('Quick Contact')));
              },
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                DatabaseHelper().emptyTable('UserMaster');
                DatabaseHelper().emptyTable('ChildMaster');
                DatabaseHelper().emptyTable('NotificationMaster');
                DatabaseHelper().emptyTable('DownloadMaster');
                Utils.prefs.clear();
                Navigator.pushReplacement(context,Utils.createRoute( LoginPage()));
              },
              itemBuilder: (BuildContext context) {
                return menuItemList.map((String menuItem) {
                  return PopupMenuItem<String>(
                    value: menuItem,
                    child: Text(menuItem,),
                  );
                }).toList();
              },
            ),
          ],
        ),
        drawer: SafeArea(
          child: Drawer(
            child: getDrawer(),
          ),
        ),
        drawerEnableOpenDragGesture: true,
        body: currentWidget,
      ),
    );
  }

  Future<bool> _onWillPop() {
    if(currentTitle=='Home'){
      exit(0);
    }else{
      setState(() {
        drawerItemLIst.forEach((element) {
          if(element.title=="Home"){
            element.isActive=true;
          }else{
            element.isActive=false;
          }
        });
        currentWidget = getCurrentPage(0);
        currentTitle = "Home";
      });
    }
    return Future.value(false);
  }

  void onUpdateNotification(){
    DatabaseHelper().getUnreadNotificationCount().then((value) {
      setState(() {
        print('notification  $value');
        _unreadNotification = value ?? 0;
      });
    });
    DatabaseHelper().getUnreadDocumentCount().then((value) {
      setState(() {
        _unreadDocument = value ?? 0;
      });
    });
    DatabaseHelper().getUnreadDownloadCount().then((value) {
      setState(() {
        _unreadDownload = value ?? 0;
      });
    });
  }

  Widget getDrawer(){
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        DrawerHeader(
          child: getDrawerChild(),
          decoration: BoxDecoration(
            color: CustomColor.colorPrimary,
          ),
        ),
        getDrawerItem(
          title:drawerItemLIst[0].title,
          icons:drawerItemLIst[0].icons,
          index: drawerItemLIst[0].index,
          isActive: drawerItemLIst[0].isActive,
          hasBadge: false
        ),
        getDrawerItem(
          title:drawerItemLIst[1].title,
          icons:drawerItemLIst[1].icons,
          index: drawerItemLIst[1].index,
          isActive: drawerItemLIst[1].isActive,
          hasBadge: false,
        ),
        getDrawerItem(
          title:drawerItemLIst[2].title,
          icons:drawerItemLIst[2].icons,
          index: drawerItemLIst[2].index,
          hasBadge: true,
          isActive: drawerItemLIst[2].isActive,
        ),
        getDrawerItem(
          title:drawerItemLIst[3].title,
          icons:drawerItemLIst[3].icons,
          index: drawerItemLIst[3].index,
          hasBadge: true,
          isActive: drawerItemLIst[3].isActive,
        ),
        getDrawerItem(
          title:drawerItemLIst[4].title,
          icons:drawerItemLIst[4].icons,
          index: drawerItemLIst[4].index,
          hasBadge: true,
          isActive: drawerItemLIst[4].isActive,
        ),
        getDrawerItem(
          title:drawerItemLIst[5].title,
          icons:drawerItemLIst[5].icons,
          index: drawerItemLIst[5].index,
          isActive: drawerItemLIst[5].isActive,
          hasBadge: false,
        ),
        SizedBox(width: MediaQuery.of(context).size.width,height: 1,child: Container(color: Colors.grey[300]!,),),
        ListTile(
          title: Text('Others', style: TextStyle(color: Colors.grey[600]),),
        ),
        ListTile(
          title: Text('Share'),
          onTap: (){
              getShareMessage();
            },
        ),
        ListTile(
          title: Text('About URS'),
          onTap: (){
            Navigator.pop(context);
            Navigator.push(
                context,
                Utils.createRoute(TrainingCalender(
                    'About URS', 'https://ursindia.in/about.php', true)));
          },
        ),
        ListTile(
          title: Text('Privacy Policy'),
          onTap: (){
            Navigator.pop(context);
            Navigator.push(context, Utils.createRoute(TrainingCalender(
                'Privacy Policy', 'https://ursindia.in/privacy-policy.php',
                true)));
          },
        ),
        ListTile(
          title: Text('Quick Contact'),
          onTap: (){
            Navigator.pop(context);
            Navigator.push(context, Utils.createRoute(QuickContact('Quick Contact')));
          },
        ),
        ListTile(
          title: Align(alignment: Alignment.center,child: Text('(Version $appVersion)')),
          onTap: (){},
        ),
        SizedBox(height: 10,),
      ],
    );
  }

  ListTile getDrawerItem({required String title, required String icons, required bool isActive, required int index, required bool hasBadge}){
    int count=0;
    if(title.contains('Notification')){
      count = _unreadNotification;
    }else if(title.contains('Download')){
      count = _unreadDownload;
    } else if(title.contains('My Document')){
      count = _unreadDocument;
    }

    Widget leadingIcon = badges.Badge(
      badgeStyle: badges.BadgeStyle(badgeColor: CustomColor.colorPrimary),
      showBadge: hasBadge && count>0,
      badgeContent: Text(count.toString(),style: TextStyle(color: CustomColor.colorWhite,fontSize: 10),),
      child: Image.asset(icons,height: 25,width: 25,color: isActive? CustomColor.colorPrimary:CustomColor.colorBlack),
    );

    return  ListTile(
      title: Text(title,style: TextStyle(color: isActive? CustomColor.colorPrimary:CustomColor.colorBlack),),
      leading:leadingIcon,
       onTap: (){
        setState(() {
          if(title.contains('Notification') && count>0){
            count = 0;
            _unreadNotification=0;
            DatabaseHelper().updateNotificationCount();
          }else if(title.contains('Download') && count>0){
            DatabaseHelper().updateDownloadCount();
            _unreadDownload=0;
            count = 0;
          } else if(title.contains('My Document') && count>0){
            _unreadDocument=0;
            DatabaseHelper().updateDocumentCount();
            count = 0;
          }

          drawerItemLIst.forEach((element) {
            if(element.index==index){
              element.isActive=true;
            }else{
              element.isActive=false;
            }
          });
          currentWidget =getCurrentPage(index);
          currentTitle = title;
        });
        Navigator.pop(context);
      },
    );
  }

  Widget getDrawerChild(){
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: Utils.prefs.getString(SharedPrefs.userTypeKey)=='General'?0:15,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(Utils.prefs.getString(SharedPrefs.nameKey) ?? '',style: TextStyle(fontSize: 16,color: Colors.white),),
                SizedBox(width: 5,),
                Text(
                  getUserType(),
                  style:  TextStyle(fontSize: 10,color: Colors.grey[400]),
                ),
               // Text("(General/Business)",style: TextStyle(fontSize: 10,color: Colors.grey[400]),),
              ],
            ),
            SizedBox(height: 10,),
            Text('+'+(Utils.prefs.getString(SharedPrefs.mobileKey) ?? ''),style: TextStyle(fontSize: 14,color: Colors.grey[400])),
            SizedBox(height: 10,),
            Visibility(
              visible: Utils.prefs.getString(SharedPrefs.userTypeKey)=='General'?true:false,
              child: GestureDetector(
                onTap: (){
                  Navigator.push(context, Utils.createRoute(EditProfile()));
                },
                child: Card(
                  color: CustomColor.colorPrimaryDark,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10,2,10,2),
                    child: Text('Be a Business User',style: TextStyle(fontSize: 10,color: Colors.white,fontWeight: FontWeight.bold),),
                  ),
                ),
              ),
            ),
          ],
        ),
        Column(
          children: [
            ClipOval(
              child:  getProfileWidget(Utils.prefs.getString(SharedPrefs.userProfileKey) ?? ''),
            )
          ],
        )
      ],
    );
  }

  Widget getProfileWidget(String url){
    if(url.isEmpty){ url= '';}
    return url.length>5 ? CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: 80,
      height: 80,
      filterQuality: FilterQuality.low,
      placeholder: (context, url) => CircularProgressIndicator(),
      errorWidget: (context, url, error) {
        print('Profile image error: $error, URL: $url');
        return Image.asset("assets/graphic.png",height: 80,width: 80,);
      },
    ): Image.asset("assets/graphic.png",height: 80,width: 80,);
  }

  String getUserType(){
    if(Utils.prefs.getString(SharedPrefs.userTypeKey)=='General'){
      return '(General/Business)';
    }else{
      return '(General/Business)';
    }
  }

  Widget getCurrentPage(int index){
    Widget widget;
    switch(index) {
      case 1:
        widget = HomePage();
        break;

      case 2:
        widget = Profile();
        break;

      case 3:
        widget = Download();
        break;

      case 4:
        widget = Documents();
        break;

      case 5:
        widget = MyNotification();
        break;

      case 6:
        widget = QuickContact('Feedback');
        break;

      default:
        widget = HomePage();
        break;
    }
    return widget;
  }

  Future<void> getShareMessage() async {
    ProgressDialog progressDialog = Utils.getProgressDialog(context, "Please wait...");
    try {
      final res = await http.get(Uri.parse(Config.getShareApi)).timeout(Duration(seconds: 10));
      if (res.statusCode == 200) {
        print(res.body.toString());
        progressDialog.hide();
        String msg  = jsonDecode(res.body)['sharemsg'];
        if(Platform.isIOS){
          Share.share(msg+ "\n\nhttps://play.google.com/store/apps/details?id=com.ursindia.ursapp&hl=e");
        }else{
          Share.share(msg+ "\n\nhttps://play.google.com/store/apps/details?id=com.ursindia.ursapp&hl=e");
        }
      } else {
        progressDialog.hide();
      }
    } catch (e) {
      progressDialog.hide();
      print(e.toString());
    }finally{
      if(progressDialog.isShowing()) progressDialog.hide();
    }
  }

  Future<void>loggedUser() async {
    try {
      Map<String, String> body = {'userid': Utils.prefs.getString(SharedPrefs.mobileKey) ?? ''};
      final res = await http.post(Uri.parse(Config.getLoggedApi), body: body).timeout(Duration(seconds: 10));
      if (res.statusCode == 200) {
        updateUser();
        if(Platform.isIOS){
          checkAppUpdate(jsonDecode(res.body)["appver"]);
        }
      }
    } catch (e) {
      print('loggedUser error: $e');
      print(e.toString());
    }
  }

  Future<void>updateUser() async {
    try {
      Map<String, String> body = {'mob': Utils.prefs.getString(SharedPrefs.mobileKey) ?? '', 'signup':'5'};
      final res = await http.post(Uri.parse(Config.createAccount), body: body).timeout(Duration(seconds: 15));
      if (res.statusCode == 200) {
        print(res.body.toString());
        DateTime saveDate = DateTime.parse(Utils.prefs.getString(SharedPrefs.dateKey) ?? '');
        DateTime dbUpdateDate = DateTime.parse(jsonDecode(res.body)["lastupdate_db"]);
        String verified = jsonDecode(res.body)["userstatus"];
        if(verified=='true' && saveDate.isBefore(dbUpdateDate)){
          Utils.prefs.setString(SharedPrefs.dateKey, DateFormat('yyyy-MM-dd hh:mm:ss').format(DateTime.now()));
          getData();
        }
      }
    } catch (e) {
      print(e.toString());
    }
  }

  Future<void> getData() async {
    ProgressDialog _progressDialog = Utils.getProgressDialog(context, "Updating Data...");
    try {
      var db  = DatabaseHelper();
      _progressDialog?.show();
      db.emptyTable('MainMaster');
      Map<String, String> body = {"username":Utils.prefs.getString(SharedPrefs.nameKey) ?? ''};
      final res = await http.post(Uri.parse(Config.getData), body: body).timeout(Duration(seconds: 15));
      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        var dataMain = data['pageid']as List;
        dataMain.forEach((mainData) {
          String categoryName = mainData['category_name'];
          var list = categoryName.split(',');
          list.forEach((category) {
            db.saveDataMain(PageId(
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
        _progressDialog?.hide();
      } else {
        _progressDialog?.hide();
      }
    } catch (e) {
      _progressDialog?.hide();
      print(e.toString());
    }finally{
      if( _progressDialog.isShowing())  _progressDialog?.hide();
    }
  }

  void checkAppUpdate(String storeVersion){
    if(appVersion!=storeVersion.trim()){
      Utils.showAlertDialog(
        context: context,
        title: 'App Update Alert!',
        message: 'You are not using updated version of app, Please update your app to better experience',
        okButton: 'UPDATE',
        onOkPress: (){
          Navigator.of(context).pop();
          StoreRedirect.redirect(iOSAppId: "1538055309");
          print('update your app');
        }
      );
    }
  }

}

class DrawerItem{
  String title;
  String icons;
  int index;
  bool isActive;
  DrawerItem({required this.title, required this.icons, required this.index, required this.isActive});
}