import 'dart:io';

import 'package:broadcast_events/broadcast_events.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/model/user_download.dart';
import 'package:ursapp/model/user_notification.dart';

class PushNotificationsManager {

  PushNotificationsManager._();
  factory PushNotificationsManager() => _instance;

  static final PushNotificationsManager _instance = PushNotificationsManager._();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  bool _initialized = false;
  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  Future<void> init() async {
    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    var initializationSettingsAndroid =
        AndroidInitializationSettings('mipmap/ic_launcher');
    var initializationSettingsIOS = DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS);
    await flutterLocalNotificationsPlugin.initialize(initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) async {
      String? payload = response.payload;
      if (payload != null) {
       // BroadcastEvents().publish<String>('MYQS_ROUTE', arguments: payload);
      }
    });

    if (!_initialized || Utils.prefs.getString(SharedPrefs.firebaseToken)==null ||
        (Utils.prefs.getString(SharedPrefs.firebaseToken)?.isEmpty ?? true)) {
      // Request permission for notifications
      await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      // Get Firebase Messaging token
      String? token = await _firebaseMessaging.getToken();
      String? previousToken = Utils.prefs.getString(SharedPrefs.firebaseToken);
      if (token != null && token != previousToken) {
        Utils.prefs.setString(SharedPrefs.firebaseToken, token);
      }

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        print("onMessage: ${message.data}");
        saveNotification(message.data, true);
      });

      // Handle when app is opened from terminated state
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        print("onMessageOpenedApp: ${message.data}");
        saveNotification(message.data, false);
      });

      _initialized = true;
    }
  }

  void saveNotification(Map<String, dynamic> message,bool isForground){
  //  String currentDate = DateFormat('dd-MMM-yyyy').format(DateTime.now());
    String title="";
    String body="";
    String type="";
    String timestamp='';
    String userType='';
    String notificationId='';
    String url='';
    if(Platform.isAndroid){
      if(message.containsKey("data")){
        try{
           title = message['data']['title'];
           body = message['data']['body'];
           userType = message['data']['usertype'];
           type = message['data']['type'];
           timestamp =  message['data']['timestamp'];
           notificationId = message['data']['notification_id'];
           if(type=="Download"){
             url = message['data']['subject'];
           }
           if(isForground){
             _showLocalNotification(title, body);
           }
           saveDetails(title, body, type, timestamp, userType, notificationId, url,0);
        }catch(e){}
      }
    }else if(Platform.isIOS){
      try{
        title = message['title'];
        body = message['body'];
        userType = message['usertype'];
        timestamp =  message['timestamp'];
        type = message['type'];
        notificationId = message['notification_id'];
        if(type=="Download"){
          url = message['subject'];
        }

        if(isForground){
          _showLocalNotification(title, body);
        }
        saveDetails(title, body, type, timestamp, userType, notificationId, url,0);
      }catch(e){
        print(e.toString());
      }
    }
  }

  void saveDetails( String title, String body, String type, String timestamp, String userType, String notificationId, String url, int isRead){
    if(type=="Notification"){
      DatabaseHelper().saveNotificationDetails(UserNotification(
          image:'',
          message: body,
          title:  title,
          timesTamp: timestamp,
          notificationId: notificationId,
          isRead:isRead
      ));
    }else if(type=="Download"){
      if(userType=='Bussiness'){
        userType = 'Business';
      }
      DatabaseHelper().saveDownloadDetails(UserDownload(
          image:'',
          message: body,
          title:  title,
          timesTamp: timestamp,
          notificationId: notificationId,
          userType:userType ,
          url: url,
          isRead: isRead
      ));
    }
    BroadcastEvents().publish<String>('UPDATE_URS_NOTIFICATION',arguments: type);
  }

  Future<void> _showLocalNotification(String title, String body) async {
    var androidPlatformChannelSpecifics =
        AndroidNotificationDetails('1', 'URS India',
            channelDescription: 'URS India notifications');
    var iOSPlatformChannelSpecifics = DarwinNotificationDetails();
    var platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics);
    await flutterLocalNotificationsPlugin.show(
        10, title, body, platformChannelSpecifics, payload: '');
  }

}
