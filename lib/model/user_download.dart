
class UserDownload{
  String title;
  String message;
  String image;
  String timesTamp;
  String url;
  String userType;
  String notificationId;
  int isRead;

  UserDownload({
    required this.image,
    required this.message,
    required this.title,
    required this.timesTamp,
    required this.url,
    required this.userType,
    required this.notificationId,
    required this.isRead
  });

  Map<String, dynamic> toMap() {
    var map = new Map<String, dynamic>();
    map["IMAGE"] = image;
    map["CONTENT"] = message;
    map["TITLE"] = title;
    map["URL"] = url;
    map["USERTYPE"] = userType;
    map["TIME"] =timesTamp;
    map["FCMID"] =notificationId;
    map["READ"] =isRead;
    return map;
  }

}