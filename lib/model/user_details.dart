
class UserDetails{
  String name;
  String mob;
  String email;
  String profilePic;


  String address;
  String city;
  String state;
  String country;

  String userType;
  String profession;
  String natureOfBusiness;
  String spouse;
  String spousePhone;


  UserDetails({required this.name,
    required this.mob,
    required this.email,
    required this.address,
    required this.profilePic,
    required this.city,
    required this.state,
    required this.country,
    required this.userType,
    required this.profession,
    required this.natureOfBusiness,
    required this.spouse,
    required this.spousePhone});

  Map<String, dynamic> toMap() {
    var map = new Map<String, dynamic>();
    map["NAME"] = name;
    map["MOBILE"] = mob;
    map["EMAIL"] = email;
    map["PROFILE"] = profilePic;
    map["ADDRESS"] =address;
    map["CITY"] =city;
    map["STATE"] = state;
    map["COUNTRY"] = country;
    map["USERTYPE"] =userType;
    map["PROFESSION"] =profession;
    map["NATURE"] =natureOfBusiness;
    map["SPOUSE_NAME"] =spouse;
    map["SPOUSE_PHONE"] =spousePhone;
    return map;
  }


}