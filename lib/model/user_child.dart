class UserChild{
  String name;
  String age;
  String mobile;

  UserChild({
    required this.name,
    required this.age,
    required this.mobile,
});

  Map<String, dynamic> toMap() {
    var map = new Map<String, dynamic>();
    map["NAME"] = name;
    map["AGE"] = age;
    map["PHONE"] = mobile;
    return map;
  }

}