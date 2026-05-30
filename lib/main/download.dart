import 'package:flutter/material.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/model/user_download.dart';
import 'package:url_launcher/url_launcher.dart';

class Download extends StatefulWidget{
  @override
  _DownloadState createState() => _DownloadState();
}

class _DownloadState extends State<Download>{
  late Future<List<UserDownload>>downloadList;

  @override
  void initState() {
    super.initState();

    downloadList = DatabaseHelper().getDownload();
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
        child: SafeArea(child:FutureBuilder<List<UserDownload>>(
          future:downloadList,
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

  Widget getBody(List<UserDownload> downloadList){
    return ListView.builder(
        itemCount: downloadList.length,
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
              title: Text(downloadList[index].title,textAlign: TextAlign.start,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14),),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 2,),
                  Text(downloadList[index].message,style: TextStyle(fontSize: 12),),
                  SizedBox(height: 2,),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      height: 25,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CustomColor.colorPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
                        ),
                        onPressed: (){
                          if(Utils.prefs.getString(SharedPrefs.userTypeKey)=='General'){
                            Utils.showBusinessDialog(context);
                          }else{
                            _launchInBrowser(downloadList[index].url);
                          }
                        },
                        child: Text("Download",style:TextStyle(color:CustomColor.colorWhite,fontSize: 12),),
                      ),
                    ),
                  )
                ],
              ),
              leading: Image.asset('assets/graphic.png',width: 75,height: 75,),
            ),
          );
        });
  }

  Future<void> _launchInBrowser(String url) async {
    if (await canLaunch(url)) {
      await launch(
        url,
        forceSafariVC: false,
        forceWebView: false,
        headers: <String, String>{'header_key': 'header_value'},
      );
    } else {
      throw 'Could not launch $url';
    }
  }

}