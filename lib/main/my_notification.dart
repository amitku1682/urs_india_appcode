import 'package:flutter/material.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/model/user_notification.dart';

class MyNotification extends StatefulWidget{
  @override
  _MyNotificationState createState() => _MyNotificationState();
}

class _MyNotificationState extends State<MyNotification>{
  late Future<List<UserNotification>>notificationList;

  @override
  void initState() {
    super.initState();
    notificationList = DatabaseHelper().getNotification();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.fromLTRB(1, 2, 1, 2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
            tileMode: TileMode.clamp,
          ),
        ),
        child: SafeArea(child:FutureBuilder<List<UserNotification>>(
          future:notificationList,
          builder: (context, snapshot) {
            return snapshot.hasData ? getBody(snapshot.data!) : Center(
                child: CircularProgressIndicator(
                  backgroundColor: CustomColor.colorOrange,
                )
            );
          },
        )),
      ),
    );
  }

  Widget getBody(List<UserNotification> notificationList){
    return ListView.builder(
        itemCount: notificationList.length,
        padding: EdgeInsets.zero,
        shrinkWrap: false ,
        itemBuilder: (context, index){
          return Card(
            child: ListTile(
              visualDensity: VisualDensity(horizontal: -4, vertical: -4),
              contentPadding: EdgeInsets.fromLTRB(0, 0, 5, 0),
              onTap: (){
               // Navigator.push(context, Utils.createRoute(MyWebView(itemList[index])));
              },
              title: Text(notificationList[index].title,textAlign: TextAlign.start,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14),),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 2,),
                  Text(notificationList[index].message,style: TextStyle(fontSize: 12),),
                  SizedBox(height: 2,),
                  Align(
                    alignment: Alignment.centerRight,
                    child:  Text(notificationList[index].timesTamp,style:TextStyle(fontSize: 12),),
                  )
                ],
              ),
              leading: Image.asset('assets/graphic.png',width: 75,height: 75,),
            ),
          );
        });
  }

}