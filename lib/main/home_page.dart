import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/main/consultant.dart';
import 'package:ursapp/main/main_child.dart';
import 'package:ursapp/main/offers.dart';
import 'package:ursapp/main/training_calender.dart';
import 'package:ursapp/main/webview_url.dart';
import 'package:ursapp/model/grid_item.dart';

class HomePage extends StatefulWidget{
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>{

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
            tileMode: TileMode.clamp,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              getCardItem(title: "Certification", icon: 'certificate.png'),
              getCardItem(title: "Training", icon: 'training.png'),
              getCardItem(title: "Social Compliance", icon: 'system.png'),
              getCardItem(title: "Energy Efficiency", icon: 'energy_efficiency.png'),
              getCardItem(title: "Testing", icon: 'certificate.png'),
              getCardItem(title: "Product Certification", icon: 'product_certificate.png'),
              getCardItem(title: "Client Reference", icon: 'product_certificate.png'),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      // REMOVED: checkBusinessUser gate to allow General users to see Offers
                      Navigator.of(context).push(
                        Utils.createRoute(
                          OffersPage(),
                        ),
                      );
                    },
                    child: TextFormField(
                      readOnly: true,
                      initialValue: "Click here to check new Scheme",
                      style: TextStyle(
                          fontSize: 18,
                          color: Colors.red,
                          fontWeight: FontWeight.w700),
                      enabled: false,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Image.asset(
                            'assets/offers.png',
                            height: 35,
                            width: 35,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              /*Padding(
                padding: const EdgeInsets.fromLTRB(10,5,10,0),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: (){
                      Navigator.of(context).push(Utils.createRoute(OffersPage(),),);
                    },
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0,5,0,5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                         Image.asset('assets/offers.png',height: 35,width: 35,),
                         SizedBox(width: 10,),
                         Expanded(
                           flex: 1,
                           child: Text(
                             'Click here to check new Scheme',
                             style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.w700),
                           ),
                         ),
                        ],),
                    ),
                  ),
                ),
              ),*/
              getGridItem(),
            ],
          ),
        ),
      ),
    );
  }

  Widget getCardItem({required String title, required String icon, Function? onTap}){
    return GestureDetector(
      onTap: (){
        // REMOVED: checkBusinessUser gate to allow General users to open categories
        if(title=='Client Reference') {
          Navigator.push(
              context,
              Utils.createRoute(TrainingCalender(
                  title, 'https://ursindia.in/client-ref.php', true)));
        } else{
          Navigator.push(context, Utils.createRoute(MainChild(title)));
        }
      },
      child: Card(
        elevation: 5,
        margin: EdgeInsets.fromLTRB(10, 5, 10, 0),
        child: Container(
          height: 45,
          padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [ Colors.grey[400]!,CustomColor.holoGreen500], // whitish to gray
            ),
          ),
          child: Row(
            children: [
              Image.asset('assets/$icon',width: 40,height: 40,),
              SizedBox(width: 10,),
              Text(title,style: TextStyle(fontSize: 16),),
              Expanded(child: Align(alignment: Alignment.centerRight,child: Image.asset('assets/right_arrow.png',width: 20,height: 20,))),
            ],
          ),
        ),
      ),
    );
  }

  Widget getGridItem(){
    List<GridItem>gridList= [];
    gridList.add(GridItem("quality.png", "Quality"));
    gridList.add(GridItem("environment.png", "Environment"));
    gridList.add(GridItem("food_safety.png", "Food Safety"));
    gridList.add(GridItem("automotive.png", "Automotive"));

    gridList.add(GridItem("medical_device.png", "Health Care"));
    gridList.add(GridItem("it_service.png", "IT Services"));
    gridList.add(GridItem("training.png", "Training Calendar"));
    gridList.add(GridItem("ce_marking.png", "CE Marking"));

    gridList.add(GridItem("consultant.png", "Consultants"));
    gridList.add(GridItem("trainer.png", "Trainers"));
    gridList.add(GridItem("cbs.png", "WASH"));
    gridList.add(GridItem("forum.png", "Recognition"));


    return  GridView.count(
      primary: false,
      padding: const EdgeInsets.fromLTRB(20,10,20,10),
      crossAxisSpacing: 1,
      mainAxisSpacing: 1,
      crossAxisCount: 4,
      shrinkWrap: true,
      children: gridList.map((e) => (
          _creteGridItem(e.itemText,e.imageUrl)
      ),
      ).toList(),
    );
  }

  Widget _creteGridItem(String title, String imageUrl){
    return Material(
      color: Colors.transparent,
      child: InkWell(
        splashColor: Colors.green[100],
        onTap: (){
          if(title == 'Training Calendar'){
            Navigator.push(context, Utils.createRoute(TrainingCalender(title,'https://www.ursindia.com/trainingapp.aspx',true)));
          }else if(title == 'WASH'){
            Navigator.push(context, Utils.createRoute(WebViewWithUrl(title,'cbs')));
          }else if(title == 'Recognition'){
            Navigator.push(context, Utils.createRoute(TrainingCalender(
                title, 'https://ursindia.in/Recognition.php', true)));
          }else if(title == 'Consultants'){
            Navigator.push(context, Utils.createRoute(Consultant(title)));
          }else if(title == 'Trainers'){
            Navigator.push(context, Utils.createRoute(Consultant(title)));
          }else if(title == 'Health Care'){
            Navigator.push(context, Utils.createRoute(MainChild("Healthcare")));
          }else{
            Navigator.push(context, Utils.createRoute(MainChild(title)));
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Image.asset('assets/$imageUrl',width: 40,height: 40,),
            SizedBox(height: 5,),
            Text(title,textAlign:TextAlign.center,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal),)
          ],
        ),
      ),
    );
  }

}



// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:ursapp/constant/custom_color.dart';
// import 'package:ursapp/constant/shared_pref.dart';
// import 'package:ursapp/constant/utils.dart';
// import 'package:ursapp/main/consultant.dart';
// import 'package:ursapp/main/main_child.dart';
// import 'package:ursapp/main/offers.dart';
// import 'package:ursapp/main/training_calender.dart';
// import 'package:ursapp/main/webview_url.dart';
// import 'package:ursapp/model/grid_item.dart';
//
// class HomePage extends StatefulWidget{
//   @override
//   _HomePageState createState() => _HomePageState();
// }
//
// class _HomePageState extends State<HomePage>{
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         height: MediaQuery.of(context).size.height,
//         decoration: BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.bottomCenter,
//               end: Alignment.topCenter,
//               colors: [ Colors.grey[300]!,CustomColor.holoGreen500], // whitish to gray
//               tileMode: TileMode.clamp,
//             ),
//           ),
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               getCardItem(title: "Certification", icon: 'certificate.png'),
//               getCardItem(title: "Training", icon: 'training.png'),
//               getCardItem(title: "Social Compliance", icon: 'system.png'),
//               getCardItem(title: "Energy Efficiency", icon: 'energy_efficiency.png'),
//               getCardItem(title: "Testing", icon: 'certificate.png'),
//               getCardItem(title: "Product Certification", icon: 'product_certificate.png'),
//               getCardItem(title: "Client Reference", icon: 'product_certificate.png'),
//               Padding(
//                 padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
//                 child: Material(
//                   color: Colors.transparent,
//                   child: InkWell(
//                     onTap: () {
//                       // Check if user is Business user before opening Scheme/Offers
//                       if (!Utils.checkBusinessUser(context)) {
//                         return; // User is not Business, dialog shown, block navigation
//                       }
//
//                       // User is Business, open Offers page
//                       Navigator.of(context).push(
//                         Utils.createRoute(
//                           OffersPage(),
//                         ),
//                       );
//                     },
//                     child: TextFormField(
//                       readOnly: true,
//                       initialValue: "Click here to check new Scheme",
//                       style: TextStyle(
//                           fontSize: 18,
//                           color: Colors.red,
//                           fontWeight: FontWeight.w700),
//                       enabled: false,
//                       decoration: InputDecoration(
//                         border: InputBorder.none,
//                         prefixIcon: Padding(
//                           padding: EdgeInsets.symmetric(horizontal: 10),
//                           child: Image.asset(
//                             'assets/offers.png',
//                             height: 35,
//                             width: 35,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               /*Padding(
//                 padding: const EdgeInsets.fromLTRB(10,5,10,0),
//                 child: Material(
//                   color: Colors.transparent,
//                   child: InkWell(
//                     onTap: (){
//                       Navigator.of(context).push(Utils.createRoute(OffersPage(),),);
//                     },
//                     child: Padding(
//                       padding: const EdgeInsets.fromLTRB(0,5,0,5),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                          Image.asset('assets/offers.png',height: 35,width: 35,),
//                          SizedBox(width: 10,),
//                          Expanded(
//                            flex: 1,
//                            child: Text(
//                              'Click here to check new Scheme',
//                              style: TextStyle(fontSize: 18, color: Colors.red, fontWeight: FontWeight.w700),
//                            ),
//                          ),
//                         ],),
//                     ),
//                   ),
//                 ),
//               ),*/
//               getGridItem(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget getCardItem({required String title, required String icon, Function? onTap}){
//     return GestureDetector(
//       onTap: (){
//         // Check if user is Business user before allowing navigation
//         if (!Utils.checkBusinessUser(context)) {
//           return; // User is not Business, dialog shown, block navigation
//         }
//
//         // User is Business, proceed with navigation
//         if(title=='Client Reference') {
//           Navigator.push(
//               context,
//               Utils.createRoute(TrainingCalender(
//                   title, 'https://ursindia.in/client-ref.php', true)));
//           // Navigator.push(context, Utils.createRoute(WebViewWithUrl(title,'client_ref')));
//         } else{
//           Navigator.push(context, Utils.createRoute(MainChild(title)));
//         }
//       },
//       child: Card(
//         elevation: 5,
//         margin: EdgeInsets.fromLTRB(10, 5, 10, 0),
//         child: Container(
//           height: 45,
//           padding: EdgeInsets.fromLTRB(10, 5, 10, 5),
//           decoration: BoxDecoration(
//               gradient: LinearGradient(
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//               colors: [ Colors.grey[400]!,CustomColor.holoGreen500], // whitish to gray
//               ),
//           ),
//           child: Row(
//             children: [
//               Image.asset('assets/$icon',width: 40,height: 40,),
//               SizedBox(width: 10,),
//               Text(title,style: TextStyle(fontSize: 16),),
//               Expanded(child: Align(alignment: Alignment.centerRight,child: Image.asset('assets/right_arrow.png',width: 20,height: 20,))),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget getGridItem(){
//     List<GridItem>gridList= [];
//     gridList.add(GridItem("quality.png", "Quality"));
//     gridList.add(GridItem("environment.png", "Environment"));
//     gridList.add(GridItem("food_safety.png", "Food Safety"));
//     gridList.add(GridItem("automotive.png", "Automotive"));
//
//     gridList.add(GridItem("medical_device.png", "Health Care"));
//     gridList.add(GridItem("it_service.png", "IT Services"));
//     gridList.add(GridItem("training.png", "Training Calendar"));
//     gridList.add(GridItem("ce_marking.png", "CE Marking"));
//
//     gridList.add(GridItem("consultant.png", "Consultants"));
//     gridList.add(GridItem("trainer.png", "Trainers"));
//     gridList.add(GridItem("cbs.png", "WASH"));
//     gridList.add(GridItem("forum.png", "Recognition"));
//
//
//     return  GridView.count(
//       primary: false,
//       padding: const EdgeInsets.fromLTRB(20,10,20,10),
//       crossAxisSpacing: 1,
//       mainAxisSpacing: 1,
//       crossAxisCount: 4,
//       shrinkWrap: true,
//       children: gridList.map((e) => (
//           _creteGridItem(e.itemText,e.imageUrl)
//       ),
//       ).toList(),
//     );
//   }
//
//   Widget _creteGridItem(String title, String imageUrl){
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         splashColor: Colors.green[100],
//         onTap: (){
//             if(title == 'Training Calendar'){
//               Navigator.push(context, Utils.createRoute(TrainingCalender(title,'https://www.ursindia.com/trainingapp.aspx',true)));
//             }else if(title == 'WASH'){
//               Navigator.push(context, Utils.createRoute(WebViewWithUrl(title,'cbs')));
//             }else if(title == 'Recognition'){
//               Navigator.push(context, Utils.createRoute(TrainingCalender(
//                   title, 'https://ursindia.in/Recognition.php', true)));
//             }else if(title == 'Consultants'){
//                Navigator.push(context, Utils.createRoute(Consultant(title)));
//             }else if(title == 'Trainers'){
//               Navigator.push(context, Utils.createRoute(Consultant(title)));
//             }else if(title == 'Health Care'){
//               Navigator.push(context, Utils.createRoute(MainChild("Healthcare")));
//             }else{
//               Navigator.push(context, Utils.createRoute(MainChild(title)));
//             }
//           },
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: <Widget>[
//             Image.asset('assets/$imageUrl',width: 40,height: 40,),
//             SizedBox(height: 5,),
//             Text(title,textAlign:TextAlign.center,style: TextStyle(fontSize: 12,fontWeight: FontWeight.normal),)
//           ],
//         ),
//       ),
//     );
//   }
//
// }
