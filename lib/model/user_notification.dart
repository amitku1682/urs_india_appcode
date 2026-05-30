class UserNotification{
  String title;
  String message;
  String image;
  String timesTamp;
  String notificationId;
  int isRead;

  UserNotification({
    required this.image,
    required this.message,
    required this.title,
    required this.timesTamp,
    required this.notificationId,
    required this.isRead
});

  Map<String, dynamic> toMap() {
    var map = new Map<String, dynamic>();
    map["IMAGE"] = image;
    map["CONTENT"] = message;
    map["TITLE"] = title;
    map["TIME"] =timesTamp;
    map["FCMID"] =notificationId;
    map["READ"] = isRead;
    return map;
  }

}