
import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:ursapp/model/page_id.dart';
import 'package:ursapp/model/user_all_details.dart';
import 'package:ursapp/model/user_child.dart';
import 'package:ursapp/model/user_details.dart';
import 'package:ursapp/model/user_download.dart';
import 'package:ursapp/model/user_notification.dart';
import 'package:intl/intl.dart';


class DatabaseHelper {
  static final DatabaseHelper _instance = new DatabaseHelper.internal();
  factory DatabaseHelper() => _instance;
  static Database? _db;
  String mainMaster ="MainMaster";
  String userMaster ="UserMaster";
  String childMaster ="ChildMaster";
  String notificationMaster ="NotificationMaster";
  String downloadMaster ="DownloadMaster";

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  DatabaseHelper.internal();

  initDb() async {
    String databasesPath = await getDatabasesPath();
    String dbPath = join(databasesPath, 'urs.db');
    var database = await openDatabase(dbPath, version: 2, onCreate: _onCreate, onUpgrade: _onUpgrade);
    return database;
  }

  void _onCreate(Database db, int version) async {
    await db.execute("CREATE TABLE $mainMaster ( _id INTEGER PRIMARY KEY AUTOINCREMENT, CATEGORY TEXT, DESCRIPTION TEXT, FILE1_LINK TEXT, FILE1_TITLE TEXT, FILE2_LINK TEXT, FILE2_TITLE TEXT, FILE3_LINK TEXT, FILE3_TITLE TEXT, FILE4_LINK TEXT, FILE4_TITLE TEXT, FILE5_LINK TEXT, FILE5_TITLE TEXT, SUB_CATEGORY TEXT, TITLE TEXT, VIEW_MORE TEXT)");
    await db.execute("CREATE TABLE $childMaster ( _id INTEGER PRIMARY KEY AUTOINCREMENT, AGE TEXT, NAME TEXT, PHONE TEXT)");
    await db.execute("CREATE TABLE $downloadMaster ( _id INTEGER PRIMARY KEY AUTOINCREMENT, CONTENT TEXT, FCMID TEXT, IMAGE TEXT, TIME TEXT, TITLE TEXT, READ INTEGER , URL TEXT, USERTYPE TEXT)");
    await db.execute("CREATE TABLE $notificationMaster ( _id INTEGER PRIMARY KEY AUTOINCREMENT, CONTENT TEXT, FCMID TEXT, IMAGE TEXT, READ INTEGER , TIME TEXT, TITLE TEXT)");
    await db.execute("CREATE TABLE $userMaster ( _id INTEGER PRIMARY KEY AUTOINCREMENT, ADDRESS TEXT, CITY TEXT, COUNTRY TEXT, EMAIL TEXT, MOBILE TEXT, NAME TEXT, NATURE TEXT, PASSWORD TEXT, PROFESSION TEXT, PROFILE TEXT, SPOUSE_NAME TEXT, SPOUSE_PHONE TEXT, STATE TEXT, USERTYPE TEXT)");

  }

  void _onUpgrade(Database db, int oldVersion, int newVersion) async{
    if (oldVersion < newVersion) {
      await  db.execute("ALTER TABLE $mainMaster ADD COLUMN VIEW_MORE TEXT");
    }
  }

  Future<int?> emptyTable(String tableName) async {
    var dbClient = await db;
    var id;
    await dbClient?.transaction((txn) async {
      await txn.rawUpdate("DELETE FROM '"+tableName+"'");
    });
    return id ?? 0;
  }

  Future<int?> getCount() async{
    var dbClient = await db;
    int? count = Sqflite.firstIntValue( await dbClient.rawQuery('SELECT COUNT(*) FROM $childMaster'));
    return count ?? 0;
  }

  Future<int?> getUnreadNotificationCount() async{
    var dbClient = await db;
    int? count = Sqflite.firstIntValue( await dbClient.rawQuery('SELECT COUNT(*) FROM $notificationMaster where READ = 0'));
    return count ?? 0;
  }

  Future<int?> updateNotificationCount() async{
    int? id;
    var dbClient = await db;
    await dbClient?.transaction((txn) async {
      id = await txn.rawUpdate('Update $notificationMaster SET READ = 1 where READ = 0 ');
    });
    return id ?? 0;
  }

  Future<int?> getUnreadDownloadCount() async{
    var dbClient = await db;
    int? count = Sqflite.firstIntValue( await dbClient.rawQuery('SELECT COUNT(*) FROM $downloadMaster where READ = 0 and USERTYPE != "Business" '));
    return count ?? 0;
  }

  Future<int?> updateDownloadCount() async{
    int? id;
    var dbClient = await db;
    await dbClient?.transaction((txn) async {
      id = await txn.rawUpdate('Update $downloadMaster SET READ = 1 where READ = 0 and USERTYPE != "Business"');
    });
    return id ?? 0;
  }

  Future<int?> getUnreadDocumentCount() async{
    var dbClient = await db;
    int? count = Sqflite.firstIntValue( await dbClient.rawQuery('SELECT COUNT(*) FROM $downloadMaster where READ = 0 and USERTYPE = "Business" '));
    return count ?? 0;
  }

  Future<int?> updateDocumentCount() async{
    int? id;
    var dbClient = await db;
    await dbClient?.transaction((txn) async {
      id = await txn.rawUpdate('Update $downloadMaster SET READ = 1 where READ = 0 and USERTYPE = "Business" ');
    });
    return id ?? 0;
  }

  Future<int?> saveUserDetails(UserDetails userDetails) async {
    var dbClient = await db;
    var id;
    await dbClient?.transaction((txn) async {
      id = await txn.insert(userMaster, userDetails.toMap());
    });
    return id ?? 0;
  }

  Future<int?> saveNotificationDetails(UserNotification userNotification) async {
    var dbClient = await db;
    var id;
    await dbClient?.transaction((txn) async {
      id = await txn.insert(notificationMaster, userNotification.toMap());
    });
    return id ?? 0;
  }

  Future<int?> saveDownloadDetails(UserDownload userDownload) async {
    var dbClient = await db;
    var id;
    await dbClient?.transaction((txn) async {
      id = await txn.insert(downloadMaster, userDownload.toMap());
    });
    return id ?? 0;
  }

  Future<int?> saveChildDetails(UserChild userChild) async {
    var dbClient = await db;
    var id;
    await dbClient?.transaction((txn) async {
      id = await txn.insert(childMaster, userChild.toMap());
    });
    return id ?? 0;
  }

  Future<int?> saveDataMain(PageId pageId) async {
    var dbClient = await db;
    var id;
    await dbClient?.transaction((txn) async {
      id = await txn.insert(mainMaster, pageId.toMap());
    });
    return id ?? 0;
  }

  Future<List<String>> getSubCategory(String category) async {
    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $mainMaster where CATEGORY = '$category'");
    List<String> subCategoryList = [];
    for (int i = 0; i < list.length; i++) {
      subCategoryList.add(list[i]['SUB_CATEGORY'] as String);
    }
    return subCategoryList;
  }

  Future<List<PageId>> getSubCategoryDetails(String subCategory) async {
    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $mainMaster where SUB_CATEGORY = '$subCategory'");
    List<PageId> dataList = [];
    for (int i = 0; i < list.length; i++) {
      dataList.add(PageId(
          title: list[i]['TITLE'] as String,
          categoryName: list[i]['CATEGORY'] as String,
          subCategoryName: list[i]['SUB_CATEGORY'] as String,
          description: list[i]['DESCRIPTION'] as String,
          fileLink1: list[i]['FILE1_LINK'] as String,
          fileTitle1: list[i]['FILE1_TITLE'] as String,
          fileLink2: list[i]['FILE2_LINK'] as String,
          fileTitle2: list[i]['FILE2_TITLE'] as String,
          fileLink3: list[i]['FILE3_LINK'] as String,
          fileTitle3: list[i]['FILE3_TITLE'] as String,
          fileLink4: list[i]['FILE4_LINK'] as String,
          fileTitle4: list[i]['FILE4_TITLE'] as String,
          fileLink5: list[i]['FILE5_LINK'] as String,
          fileTitle5: list[i]['FILE5_TITLE'] as String,
          viewMore: list[i]['VIEW_MORE'] as String
      ),);
    }
    return dataList;
  }

  Future<UserAllDetails> getUserAllDetails() async {
    UserAllDetails allDetails;
    List<UserChild>userChild=[];
    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $userMaster");
    allDetails = UserAllDetails(
        userDetails: UserDetails(
          name:list[0]['NAME'] as String,
          mob:list[0]['MOBILE'] as String,
          email:list[0]['EMAIL'] as String,
          profilePic:list[0]['PROFILE'] as String,
          address:list[0]['ADDRESS'] as String,
          city:list[0]['CITY'] as String,
          state:list[0]['STATE'] as String,
          country:list[0]['COUNTRY'] as String,
          userType:list[0]['USERTYPE'] as String,
          profession:list[0]['PROFESSION'] as String,
          natureOfBusiness:list[0]['NATURE'] as String,
          spouse:list[0]['SPOUSE_NAME'] as String,
          spousePhone:list[0]['SPOUSE_PHONE'] as String,
        ),
        userChild: userChild
    );
    List<Map<String, Object?>> listChild = await dbClient.rawQuery("SELECT * FROM $childMaster");
    listChild.forEach((element) {
      userChild.add(
        UserChild(
          name: element['NAME'] as String,
          mobile: element['PHONE'] as String,
          age: element['AGE'] as String,
        ),
      );
    });
    getCount();
    return allDetails;
  }

  Future<UserDetails> getUserDetails() async {
    UserDetails allDetails;
    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $userMaster");
    allDetails = UserDetails(
      name:list[0]['NAME'] as String,
      mob:list[0]['MOBILE'] as String,
      email:list[0]['EMAIL'] as String,
      profilePic:list[0]['PROFILE'] as String,
      address:list[0]['ADDRESS'] as String,
      city:list[0]['CITY'] as String,
      state:list[0]['STATE'] as String,
      country:list[0]['COUNTRY'] as String,
      userType:list[0]['USERTYPE'] as String,
      profession:list[0]['PROFESSION'] as String,
      natureOfBusiness:list[0]['NATURE'] as String,
      spouse:list[0]['SPOUSE_NAME'] as String,
      spousePhone:list[0]['SPOUSE_PHONE'] as String,
    );
    return allDetails;
  }

  Future<int?> updateProfileDetails(UserAllDetails userAllDetails) async {
    var dbClient = await db;
    var id;
    emptyTable('ChildMaster');
    await dbClient?.transaction((txn) async {
      id = await txn.update(userMaster, userAllDetails.userDetails.toMap());
    });

    await dbClient?.transaction((txn2) async {
      userAllDetails.userChild.forEach((element) async{
        try{
          var id2 = await txn2.insert(childMaster, element.toMap());
          print('User child updated: $id2');
        }catch(e){
          print(e);
        }
      });
      getCount();
    });
    return id ?? 0;
  }

  Future<List<UserDownload>> getDownload() async {
    List<UserDownload> userDownload=[];
    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $downloadMaster where USERTYPE != 'Business' ORDER By _id DESC");
    for (int i = 0; i < list.length; i++) {
      userDownload.add(UserDownload(
        title: list[i]['TITLE'] as String,
        message: list[i]['CONTENT'] as String,
        image: list[i]['IMAGE'] as String,
        timesTamp: list[i]['TIME'] as String,
        url: list[i]['URL'] as String,
        userType: list[i]['USERTYPE'] as String,
        notificationId: list[i]['FCMID'] as String,
        isRead:  list[i]['READ'] as int,
      ));
    }
    return userDownload;
  }

  Future<List<UserDownload>> getDocument() async {
    List<UserDownload> userDownload=[];
    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $downloadMaster where USERTYPE == 'Business' ORDER By _id DESC");
    for (int i = 0; i < list.length; i++) {
      userDownload.add(UserDownload(
        title: list[i]['TITLE'] as String,
        message: list[i]['CONTENT'] as String,
        image: list[i]['IMAGE'] as String,
        timesTamp: list[i]['TIME'] as String,
        url: list[i]['URL'] as String,
        userType: list[i]['USERTYPE'] as String,
        notificationId: list[i]['FCMID'] as String,
        isRead: list[i]['READ'] as int,
      ));
    }
    return userDownload;
  }

  Future<List<UserNotification>> getNotification() async {
    List<UserNotification> userNotification=[];

    var dbClient = await db;
    List<Map<String, Object?>> list = await dbClient.rawQuery("SELECT * FROM $notificationMaster ORDER By _id DESC");
    for (int i = 0; i < list.length; i++) {
      String date = DateFormat('dd MMM HH:mm aa').format(DateTime.parse(list[i]['TIME'] as String));
      userNotification.add(UserNotification(
        title: list[i]['TITLE'] as String,
        message: list[i]['CONTENT'] as String,
        image: list[i]['IMAGE'] as String,
        timesTamp: date,
        notificationId: list[i]['FCMID'] as String,
        isRead: list[i]['READ'] as int
      ));
    }
    return userNotification;
  }

}
