import 'package:flutter/material.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/main/web_view.dart';

class MainChild extends StatefulWidget{
  final String category;

  MainChild(this.category);

  @override
  _MainChildState createState() =>_MainChildState();
}

class _MainChildState extends State<MainChild>{
  late DatabaseHelper  db;
  late Future<List<String>>itemList;
  @override
  void initState() {
    super.initState();
    db = DatabaseHelper();
    itemList = db.getSubCategory(widget.category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
      ),
      body: FutureBuilder<List<String>>(
        future: itemList,
        builder: (context, snapshot) {
          return snapshot.hasData
              ? _buildListView(snapshot.data!)
              : Center(
                  child: CircularProgressIndicator(
                  backgroundColor: CustomColor.colorOrange,
                ));
        },
      ),
    );
  }

  Widget _buildListView(List<String>itemList){
    return Container(
      height: MediaQuery.of(context).size.height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
          tileMode: TileMode.clamp,
        ),
      ),
      child: ListView.builder(
          itemCount: itemList.length,
          padding: EdgeInsets.zero,
          shrinkWrap: false ,
          itemBuilder: (context, index){
            return Card(
              margin: EdgeInsets.fromLTRB(35, 5, 35, 5),
              child: ListTile(
                visualDensity: VisualDensity(horizontal: 0, vertical: -4),
                contentPadding: EdgeInsets.zero,
                onTap: (){
                  Navigator.push(context, Utils.createRoute(MyWebView(itemList[index])));
                  },
                title: Text(itemList[index],textAlign: TextAlign.center,style: TextStyle(fontWeight: FontWeight.bold),),
              ),
            );
          }),
    );
  }
}