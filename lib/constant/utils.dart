import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
import 'package:ursapp/constant/connection.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/main/edit_profile.dart';

class Utils {

  static bool isDialogShowing = false;

  static late SharedPreferences prefs;

  static checkInternetConnection(BuildContext context){
    ConnectionStatusSingleton connectionStatus = ConnectionStatusSingleton.getInstance();
    connectionStatus.connectionChange.listen((event) {
      if(!event){
        if(!isDialogShowing){
          //  Utils.showToast("No internet connectivity, please check your internet connection!!!");
          _showInternetAlert(context);
          isDialogShowing =true;
        }
      }else{
        if(isDialogShowing){
          Navigator.of(context, rootNavigator: true).pop();
        }
        isDialogShowing = false;
      }
    });
  }

  // Check if user is Business user, show dialog if not
  // Returns true if Business user, false if General user (and shows dialog)
  // static bool checkBusinessUser(BuildContext context) {
  //   String userType = prefs.getString(SharedPrefs.userTypeKey) ?? 'General';
  //   // UPDATED: Now allows both Business and General users to return true
  //   if (userType == 'Business' || userType == 'General') {
  //     return true; // User can proceed
  //   } else {
  //     showBusinessDialog(context); // Show registration dialog for any other types
  //     return false; // Block access
  //   }
  // }
  static bool checkBusinessUser(BuildContext context) {
    // Get the user type from preferences
    String userType = prefs.getString(SharedPrefs.userTypeKey) ?? 'General';

    // ONLY 'Business' returns true. 'General' will now fall into the 'else' block.
    if (userType == 'Business') {
      return true;
    } else {
      // This will now trigger for your General user
      showBusinessDialog(context);
      return false;
    }
  }

  static showBusinessDialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (_) => new AlertDialog(
          title: new Text("Alert!!!",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
          content: new Text("Hey! You are not registered as business user.", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Register',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorPrimary),),
              onPressed: () {
                Navigator.of(context).pop(); // Close alert
                Navigator.push(context, createRoute(EditProfile()));
              },
            )
          ],
        ));
  }

  static showAlertDialog({required BuildContext context, required String title, required String message, required String okButton, required void Function() onOkPress}) {
    showDialog(
        context: context,
        builder: (_) => new AlertDialog(
          title: new Text(title,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
          content: new Text(message, style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(okButton,style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorPrimary),),
              onPressed: onOkPress,
            )
          ],
        ));
  }


  static _showInternetAlert(BuildContext context){
    // set up the AlertDialog
    AlertDialog alert = AlertDialog(
      title: Text("Alert",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
      content: Text("We are having problems connecting to internet.",
        style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
    );

    // show the dialog
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return WillPopScope(child: alert, onWillPop: (){ return Future.value(false);});
        });
  }

  static showToast(String _msg) {
    Fluttertoast.showToast(
        msg: _msg,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 2,
        backgroundColor: CustomColor.colorPrimary,
        textColor: Colors.white,
        fontSize: 16);
  }

  static showToastWithGravity(String _msg, int _gravity) {
    ToastGravity toastGravity;
    if (_gravity == 1) {
      toastGravity = ToastGravity.CENTER;
    } else if (_gravity == 2) {
      toastGravity = ToastGravity.TOP;
    } else {
      toastGravity = ToastGravity.BOTTOM;
    }
    Fluttertoast.showToast(
        msg: _msg,
        toastLength: Toast.LENGTH_SHORT,
        gravity: toastGravity,
        timeInSecForIosWeb: 2,
        backgroundColor: CustomColor.colorPrimary,
        textColor: Colors.white,
        fontSize: 16);
  }

  static ProgressDialog getProgressDialog(BuildContext context, String _message){
    ProgressDialog _progressDialog = new ProgressDialog(context, isDismissible: false, showLogs: true);
    _progressDialog.style(
      message: _message,
      borderRadius: 5.0,
      progressWidget: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircularProgressIndicator(backgroundColor: CustomColor.colorOrange),
      ),
      insetAnimCurve: Curves.easeInOut,
      messageTextStyle: TextStyle(color: Colors.white, fontSize: 19.0, fontWeight: FontWeight.bold),
      backgroundColor: CustomColor.colorPrimary,
    );
    return _progressDialog;
  }

  static Route createRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          transformHitTests: false,
          position: new Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(animation),
          child: new SlideTransition(
            position: new Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-1.0, 0.0),
            ).animate(secondaryAnimation),
            child: child,
          ),
        );
      },
    );
  }

  // New helper to ensure India/USA mobile numbers are formatted correctly for your API
  static String formatMobileForApi(String countryCode, String phoneNumber) {
    String cleanCode = countryCode.replaceAll("+", "").trim();
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'\D'), "").trim();
    return cleanCode + cleanNumber;
  }
}




// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
// import 'package:ursapp/constant/connection.dart';
// import 'package:ursapp/constant/custom_color.dart';
// import 'package:ursapp/constant/shared_pref.dart';
// import 'package:ursapp/main/edit_profile.dart';
//
// class Utils {
//
//   static bool isDialogShowing = false;
//
//   static late SharedPreferences prefs;
//
//   static checkInternetConnection(BuildContext context){
//     ConnectionStatusSingleton connectionStatus = ConnectionStatusSingleton.getInstance();
//     connectionStatus.connectionChange.listen((event) {
//       if(!event){
//         if(!isDialogShowing){
//           //  Utils.showToast("No internet connectivity, please check your internet connection!!!");
//           _showInternetAlert(context);
//           isDialogShowing =true;
//         }
//       }else{
//         if(isDialogShowing){
//           Navigator.of(context, rootNavigator: true).pop();
//         }
//         isDialogShowing = false;
//       }
//     });
//   }
//
//   // Check if user is Business user, show dialog if not
//   // Returns true if Business user, false if General user (and shows dialog)
//   static bool checkBusinessUser(BuildContext context) {
//     String userType = prefs.getString(SharedPrefs.userTypeKey) ?? 'General';
//     // UPDATED: Now allows both Business and General users to return true
//     if (userType == 'Business' || userType == 'General') {
//       return true; // User can proceed
//     } else {
//       showBusinessDialog(context); // Show registration dialog for any other types
//       return false; // Block access
//     }
//   }
//
//   static showBusinessDialog(BuildContext context) {
//     showDialog(
//         context: context,
//         builder: (_) => new AlertDialog(
//           title: new Text("Alert!!!",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
//           content: new Text("Hey! You are not registered as business user.", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
//           actions: <Widget>[
//             TextButton(
//               child: Text('Cancel'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: Text('Register',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorPrimary),),
//               onPressed: () {
//                 Navigator.of(context).pop(); // Close alert
//                 Navigator.push(context, createRoute(EditProfile()));
//               },
//             )
//           ],
//         ));
//   }
//
//   static showAlertDialog({required BuildContext context, required String title, required String message, required String okButton, required void Function() onOkPress}) {
//     showDialog(
//         context: context,
//         builder: (_) => new AlertDialog(
//           title: new Text(title,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
//           content: new Text(message, style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
//           actions: <Widget>[
//             TextButton(
//               child: Text('Cancel'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: Text(okButton,style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorPrimary),),
//               onPressed: onOkPress,
//             )
//           ],
//         ));
//   }
//
//
//   static _showInternetAlert(BuildContext context){
//     // set up the AlertDialog
//     AlertDialog alert = AlertDialog(
//       title: Text("Alert",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
//       content: Text("We are having problems connecting to internet.",
//         style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
//     );
//
//     // show the dialog
//     showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (BuildContext context) {
//           return WillPopScope(child: alert, onWillPop: (){ return Future.value(false);});
//         });
//   }
//
//   static showToast(String _msg) {
//     Fluttertoast.showToast(
//         msg: _msg,
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.BOTTOM,
//         timeInSecForIosWeb: 2,
//         backgroundColor: CustomColor.colorPrimary,
//         textColor: Colors.white,
//         fontSize: 16);
//   }
//
//   static showToastWithGravity(String _msg, int _gravity) {
//     ToastGravity toastGravity;
//     if (_gravity == 1) {
//       toastGravity = ToastGravity.CENTER;
//     } else if (_gravity == 2) {
//       toastGravity = ToastGravity.TOP;
//     } else {
//       toastGravity = ToastGravity.BOTTOM;
//     }
//     Fluttertoast.showToast(
//         msg: _msg,
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: toastGravity,
//         timeInSecForIosWeb: 2,
//         backgroundColor: CustomColor.colorPrimary,
//         textColor: Colors.white,
//         fontSize: 16);
//   }
//
//   static ProgressDialog getProgressDialog(BuildContext context, String _message){
//     ProgressDialog _progressDialog = new ProgressDialog(context, isDismissible: false, showLogs: true);
//     _progressDialog.style(
//       message: _message,
//       borderRadius: 5.0,
//       progressWidget: Padding(
//         padding: const EdgeInsets.all(8.0),
//         child: CircularProgressIndicator(backgroundColor: CustomColor.colorOrange),
//       ),
//       insetAnimCurve: Curves.easeInOut,
//       messageTextStyle: TextStyle(color: Colors.white, fontSize: 19.0, fontWeight: FontWeight.bold),
//       backgroundColor: CustomColor.colorPrimary,
//     );
//     return _progressDialog;
//   }
//
//   static Route createRoute(Widget page) {
//     return PageRouteBuilder(
//       pageBuilder: (context, animation, secondaryAnimation) => page,
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         return SlideTransition(
//           transformHitTests: false,
//           position: new Tween<Offset>(
//             begin: const Offset(1.0, 0.0),
//             end: Offset.zero,
//           ).animate(animation),
//           child: new SlideTransition(
//             position: new Tween<Offset>(
//               begin: Offset.zero,
//               end: const Offset(-1.0, 0.0),
//             ).animate(secondaryAnimation),
//             child: child,
//           ),
//         );
//       },
//     );
//   }
//
//   // New helper to ensure India/USA mobile numbers are formatted correctly for your API
//   static String formatMobileForApi(String countryCode, String phoneNumber) {
//     String cleanCode = countryCode.replaceAll("+", "").trim();
//     String cleanNumber = phoneNumber.replaceAll(RegExp(r'\D'), "").trim();
//     return cleanCode + cleanNumber;
//   }
// }
//
//
//
// //
// // import 'package:flutter/material.dart';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:progress_dialog_null_safe/progress_dialog_null_safe.dart';
// // import 'package:ursapp/constant/connection.dart';
// // import 'package:ursapp/constant/custom_color.dart';
// // import 'package:ursapp/constant/shared_pref.dart';
// // import 'package:ursapp/main/edit_profile.dart';
// //
// // class Utils {
// //
// //   static bool isDialogShowing = false;
// //
// //   static late SharedPreferences prefs;
// //
// //   static checkInternetConnection(BuildContext context){
// //     ConnectionStatusSingleton connectionStatus = ConnectionStatusSingleton.getInstance();
// //     connectionStatus.connectionChange.listen((event) {
// //       if(!event){
// //         if(!isDialogShowing){
// //         //  Utils.showToast("No internet connectivity, please check your internet connection!!!");
// //           _showInternetAlert(context);
// //           isDialogShowing =true;
// //         }
// //       }else{
// //        if(isDialogShowing){
// //          Navigator.of(context, rootNavigator: true).pop();
// //        }
// //        isDialogShowing = false;
// //       }
// //     });
// //   }
// //
// //   // Check if user is Business user, show dialog if not
// //   // Returns true if Business user, false if General user (and shows dialog)
// //   static bool checkBusinessUser(BuildContext context) {
// //     String userType = prefs.getString(SharedPrefs.userTypeKey) ?? 'General';
// //     if (userType == 'Business') {
// //       return true; // User is Business, can proceed
// //     } else {
// //       showBusinessDialog(context); // Show registration dialog
// //       return false; // User is General, block access
// //     }
// //   }
// //
// //   static showBusinessDialog(BuildContext context) {
// //     showDialog(
// //         context: context,
// //         builder: (_) => new AlertDialog(
// //           title: new Text("Alert!!!",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
// //           content: new Text("Hey! You are not registered as business user.", style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
// //           actions: <Widget>[
// //             TextButton(
// //               child: Text('Cancel'),
// //               onPressed: () {
// //                 Navigator.of(context).pop();
// //               },
// //             ),
// //             TextButton(
// //               child: Text('Register',style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorPrimary),),
// //               onPressed: () {
// //                 Navigator.of(context).pop(); // Close alert
// //                 Navigator.push(context, createRoute(EditProfile()));
// //               },
// //             )
// //           ],
// //         ));
// //   }
// //
// //   static showAlertDialog({required BuildContext context, required String title, required String message, required String okButton, required void Function() onOkPress}) {
// //     showDialog(
// //         context: context,
// //         builder: (_) => new AlertDialog(
// //           title: new Text(title,style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
// //           content: new Text(message, style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
// //           actions: <Widget>[
// //             TextButton(
// //               child: Text('Cancel'),
// //               onPressed: () {
// //                 Navigator.of(context).pop();
// //               },
// //             ),
// //             TextButton(
// //               child: Text(okButton,style: TextStyle(fontWeight: FontWeight.bold,color: CustomColor.colorPrimary),),
// //               onPressed: onOkPress,
// //             )
// //           ],
// //         ));
// //   }
// //
// //
// //   static _showInternetAlert(BuildContext context){
// //     // set up the AlertDialog
// //     AlertDialog alert = AlertDialog(
// //       title: Text("Alert",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 18,color: CustomColor.colorPrimary),),
// //       content: Text("We are having problems connecting to internet.",
// //         style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14,color: CustomColor.colorPrimaryDark),),
// //     );
// //
// //     // show the dialog
// //     showDialog(
// //         context: context,
// //         barrierDismissible: false,
// //         builder: (BuildContext context) {
// //           return WillPopScope(child: alert, onWillPop: (){ return Future.value(false);});
// //         });
// //   }
// //
// //   static showToast(String _msg) {
// //     Fluttertoast.showToast(
// //         msg: _msg,
// //         toastLength: Toast.LENGTH_SHORT,
// //         gravity: ToastGravity.BOTTOM,
// //         timeInSecForIosWeb: 2,
// //         backgroundColor: CustomColor.colorPrimary,
// //         textColor: Colors.white,
// //         fontSize: 16);
// //   }
// //
// //   static showToastWithGravity(String _msg, int _gravity) {
// //     ToastGravity toastGravity;
// //     if (_gravity == 1) {
// //       toastGravity = ToastGravity.CENTER;
// //     } else if (_gravity == 2) {
// //       toastGravity = ToastGravity.TOP;
// //     } else {
// //       toastGravity = ToastGravity.BOTTOM;
// //     }
// //     Fluttertoast.showToast(
// //         msg: _msg,
// //         toastLength: Toast.LENGTH_SHORT,
// //         gravity: toastGravity,
// //         timeInSecForIosWeb: 2,
// //         backgroundColor: CustomColor.colorPrimary,
// //         textColor: Colors.white,
// //         fontSize: 16);
// //   }
// //
// //   static ProgressDialog getProgressDialog(BuildContext context, String _message){
// //     ProgressDialog _progressDialog = new ProgressDialog(context, isDismissible: false, showLogs: true);
// //     _progressDialog.style(
// //       message: _message,
// //       borderRadius: 5.0,
// //       progressWidget: Padding(
// //         padding: const EdgeInsets.all(8.0),
// //         child: CircularProgressIndicator(backgroundColor: CustomColor.colorOrange),
// //       ),
// //       insetAnimCurve: Curves.easeInOut,
// //       messageTextStyle: TextStyle(color: Colors.white, fontSize: 19.0, fontWeight: FontWeight.bold),
// //       backgroundColor: CustomColor.colorPrimary,
// //     );
// //     return _progressDialog;
// //   }
// //
// //   static Route createRoute(Widget page) {
// //     return PageRouteBuilder(
// //       pageBuilder: (context, animation, secondaryAnimation) => page,
// //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
// //         return SlideTransition(
// //           transformHitTests: false,
// //           position: new Tween<Offset>(
// //             begin: const Offset(1.0, 0.0),
// //             end: Offset.zero,
// //           ).animate(animation),
// //           child: new SlideTransition(
// //             position: new Tween<Offset>(
// //               begin: Offset.zero,
// //               end: const Offset(-1.0, 0.0),
// //             ).animate(secondaryAnimation),
// //             child: child,
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }
