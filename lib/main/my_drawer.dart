import 'package:flutter/material.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/utils.dart';

import '../constant/shared_pref.dart';

class MyDrawer extends StatelessWidget{
  @override
  Widget build(BuildContext context) {
    const List<String> menuItemList = const <String>[
      "Logout",
    ];
   return  Scaffold(
      appBar: AppBar(
        title: Text("Home"),
        leading: Builder(
          builder: (context) => IconButton(
            icon: new Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: Image.asset('assets/help.png'),
            onPressed: (){},
          ),
          PopupMenuButton<String>(
            onSelected: (value) {},
            itemBuilder: (BuildContext context) {
              return menuItemList.map((String menuItem) {
                return PopupMenuItem<String>(
                  value: menuItem,
                  child: Text(menuItem,),
                );
              }).toList();
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: getDrawer(context),
      ),
    );
  }
  Widget getDrawer(BuildContext context){
    return ListView(
      children: [
        DrawerHeader(
          child: getDrawerChild(),
          decoration: BoxDecoration(
            color: CustomColor.colorPrimary,
          ),
        ),
        getDrawerItem(
          title:"Home",
          icons:"assets/home.png",
          onTap: (){
            Utils.showToast("Home");
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"Profile",
          icons:"assets/profile_setting.png",
          onTap: (){
            Utils.showToast("profile");
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"Change Location",
          icons:"assets/change_locality.png",
          onTap: (){
            Utils.showToast("Change Location");
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"Reward Point",
          icons:"assets/rewards.png",
          onTap: (){
            Utils.showToast("Reward Point");
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"Download",
          icons:"assets/downloadicon.png",
          onTap: (){
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"My Download",
          icons:"assets/downloadicon.png",
          onTap: (){
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"Notification",
          icons:"assets/notifications.png",
          onTap: (){
            Navigator.pop(context);
          },
        ),
        getDrawerItem(
          title:"Feedback",
          icons:"assets/dfeedback.png",
          onTap: (){
            Navigator.pop(context);
          },
        ),
        SizedBox(width: MediaQuery.of(context).size.width,height: 1,child: Container(color: Colors.grey[300]!,),),
        ListTile(
          title: Text('Others', style: TextStyle(color: Colors.grey[600]),),
        ),
        ListTile(
          title: Text('About URS'),
          onTap: (){},
        ),
        ListTile(
          title: Text('Privacy Policy'),
          onTap: (){},
        ),
        ListTile(
          title: Text('Quick Contact'),
          onTap: (){},
        ),
        ListTile(
          title: Align(alignment: Alignment.center,child: Text('(version-1.0.0)')),
          onTap: (){},
        ),
        SizedBox(height: 10,),
      ],
    );
  }

  // 'required' keyword null safety errors ko solve karega
// 'VoidCallback' use karne se onTap assignment error solve ho jayega
  ListTile getDrawerItem({
    required String title,
    required String icons,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(title),
      leading: Image.asset(
        icons,
        height: 25,
        width: 25,
      ),
      onTap: onTap,
    );
  }



  // ListTile getDrawerItem({String title, String icons,Function onTap}){
  //   return  ListTile(
  //     title: Text(title),
  //     leading: Image.asset(icons,height: 25,width: 25,),
  //     onTap: onTap,
  //   );
  // }

  // Widget getDrawerChild(){
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //     children: [
  //       Column(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Row(
  //             mainAxisAlignment: MainAxisAlignment.center,
  //             children: [
  //               Text("Harish",style: TextStyle(fontSize: 16,color: Colors.white),),
  //               SizedBox(width: 5,),
  //               Text("(General/Business)",style: TextStyle(fontSize: 10,color: Colors.grey[400]),),
  //             ],
  //           ),
  //           SizedBox(height: 10,),
  //           Text('+917291063527',style: TextStyle(fontSize: 14,color: Colors.grey[400])),
  //           SizedBox(height: 10,),
  //           GestureDetector(
  //             onTap: (){
  //               Utils.showToast("Become Business user");
  //             },
  //             child: Card(
  //               color: CustomColor.colorPrimaryDark,
  //               child: Padding(
  //                 padding: const EdgeInsets.fromLTRB(10,2,10,2),
  //                 child: Text('Be a Business User',style: TextStyle(fontSize: 10,color: Colors.white,fontWeight: FontWeight.bold),),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       Column(
  //         children: [
  //           Image.asset("assets/graphic.png",height: 75,width: 75,)
  //         ],
  //       )
  //     ],
  //   );
  // }
  Widget getDrawerChild() {
    // SharedPreferences se user type nikal kar normalize karna
    String rawType = Utils.prefs.getString(SharedPrefs.userTypeKey) ?? 'General';
    String userType = rawType.toLowerCase().trim();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Harish",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
                SizedBox(width: 5),
                // Brackets ke andar dynamic coloring logic
                Row(
                  children: [
                    Text("(", style: TextStyle(fontSize: 10, color: Colors.white70)),
                    Text(
                      "General",
                      style: TextStyle(
                        fontSize: 10,
                        // Agar user general hai toh Green, nahi toh Grey
                        color: userType.contains('gen')
                            ? Colors.greenAccent
                            : Colors.grey[400],
                        fontWeight: userType.contains('gen')
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    Text("/", style: TextStyle(fontSize: 10, color: Colors.white70)),
                    Text(
                      "Business",
                      style: TextStyle(
                        fontSize: 10,
                        // Agar user business hai toh Green, nahi toh Grey
                        color: userType.contains('bus')
                            ? Colors.greenAccent
                            : Colors.grey[400],
                        fontWeight: userType.contains('bus')
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    Text(")", style: TextStyle(fontSize: 10, color: Colors.white70)),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10),
            Text(
              '+917291063527',
              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            ),
            SizedBox(height: 10),
            // Sirf tabhi button dikhana jab user business na ho
            if (!userType.contains('bus'))
              GestureDetector(
                onTap: () {
                  Utils.showToast("Become Business user");
                },
                child: Card(
                  color: CustomColor.colorPrimaryDark,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 2, 10, 2),
                    child: Text(
                      'Be a Business User',
                      style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Column(
          children: [
            Image.asset("assets/graphic.png", height: 75, width: 75)
          ],
        )
      ],
    );
  }
}