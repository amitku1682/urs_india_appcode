class PageId{
  String categoryName;
  String subCategoryName;
  String title;
  String description;

  String fileLink1;
  String fileTitle1;
  String fileLink2;
  String fileTitle2;
  String fileLink3;
  String fileTitle3;
  String fileLink4;
  String fileTitle4;
  String fileLink5;
  String fileTitle5;
  String viewMore;


  PageId({
    required this.categoryName,
    required this.subCategoryName,
    required this.title,
    required this.description,
    required this.fileLink1,
    required this.fileTitle1,
    required this.fileLink2,
    required this.fileTitle2,
    required this.fileLink3,
    required this.fileTitle3,
    required this.fileLink4,
    required this.fileTitle4,
    required this.fileLink5,
    required this.fileTitle5,
    this.viewMore=""
  });

  Map<String, dynamic> toMap() {
    var map = new Map<String, dynamic>();
    map["TITLE"] = title;
    map["CATEGORY"] = categoryName;
    map["SUB_CATEGORY"] = subCategoryName;
    map["DESCRIPTION"] = description;
    map["FILE1_LINK"] = fileLink1;
    map["FILE1_TITLE"] = fileTitle1;
    map["FILE2_LINK"] = fileLink2;
    map["FILE2_TITLE"] = fileTitle2;
    map["FILE3_LINK"] = fileLink3;
    map["FILE3_TITLE"] = fileTitle3;
    map["FILE4_LINK"] = fileLink4;
    map["FILE4_TITLE"] = fileTitle4;
    map["FILE5_LINK"] = fileLink5;
    map["FILE5_TITLE"] = fileTitle5;
    map["VIEW_MORE"] = viewMore;
    return map;
  }

}