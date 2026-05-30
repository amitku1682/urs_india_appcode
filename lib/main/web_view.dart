import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/databases/database_helper.dart';
import 'package:ursapp/model/page_id.dart';

class MyWebView extends StatefulWidget {
  final String title;

  MyWebView(this.title);
  @override
  _WebViewState createState() => _WebViewState();
}

class _WebViewState extends State<MyWebView> {
  late Future<List<PageId>> itemList;
  int _time = 0;
  late Timer _timer;
  bool showMore = false;
  late WebViewController mainController;
  late WebViewController moreController;

  @override
  void initState() {
    super.initState();
    setTimer();
    itemList = DatabaseHelper().getSubCategoryDetails(widget.title);

    // Initialize controllers
    mainController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(_createNavigationDelegate());

    moreController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(_createNavigationDelegate());
  }

  NavigationDelegate _createNavigationDelegate() {
    return NavigationDelegate(
      onNavigationRequest: (NavigationRequest request) {
        if (request.url.startsWith('http')) {
          // ADD THIS CHECK HERE:
          if (!Utils.checkBusinessUser(context)) {
            return NavigationDecision.prevent; // Stops the link and shows the dialog
          }
          _launchInBrowser(request.url);
          return NavigationDecision.prevent;
        }
        return NavigationDecision.navigate;
      }, // Fixed: Added the missing comma here
      onProgress: (int progress) {},
      onPageStarted: (String url) {
        print('Page started: $url');
      },
      onPageFinished: (String url) {
        print('Page finished: $url');
      },
      onWebResourceError: (WebResourceError error) {
        print('WebView error: ${error.description}');
      },
    );
  }

  void setTimer() {
    const oneDecimal = const Duration(seconds: 1);
    _timer = new Timer.periodic(oneDecimal, (Timer timer) => {_time = _time + 1});
  }

  @override
  void dispose() {
    _timer.cancel();
    updateTime();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
            icon: Platform.isAndroid
                ? Icon(Icons.arrow_back)
                : Icon(Icons.arrow_back_ios),
            onPressed: () {
              Navigator.of(context).pop();
            }),
      ),
      body: FutureBuilder<List<PageId>>(
        future: itemList,
        builder: (context, snapshot) {
          if (snapshot.data != null && snapshot.data!.isEmpty) {
            return Center(
              child: Text("NO Data Found!!!"),
            );
          }
          return snapshot.hasData
              ? getWebView2(snapshot.data!)
              : Center(
              child: CircularProgressIndicator(
                backgroundColor: CustomColor.colorOrange,
              ));
        },
      ),
    );
  }

  Future<void> updateTime() async {
    try {
      Map<String, String> body = {
        'category_name': widget.title,
        'viewtime': _time.toString()
      };
      final res =
      await http.post(Uri.parse(Config.getPageAnalysisApi), body: body);
      if (res.statusCode == 200) {
        print(res.body.toString());
      }
    } catch (e) {
      print(e.toString());
    }
  }

  Widget getWebView2(List<PageId> page) {
    if (page.isNotEmpty) {
      // Load HTML content into controllers
      mainController.loadRequest(
        Uri.dataFromString(
          page[0].description ?? "",
          mimeType: 'text/html',
          encoding: Encoding.getByName('utf-8'),
        ),
      );

      if (page[0].viewMore != null && page[0].viewMore!.isNotEmpty) {
        moreController.loadRequest(
          Uri.dataFromString(
            page[0].viewMore ?? "",
            mimeType: 'text/html',
            encoding: Encoding.getByName('utf-8'),
          ),
        );
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Expanded(
                flex: showMore ? 1 : 2,
                child: WebViewWidget(controller: mainController),
              ),
              if (page[0].viewMore != null && page[0].viewMore!.isNotEmpty)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      if (Utils.prefs.getString(SharedPrefs.userTypeKey) ==
                          'General') {
                        Utils.showBusinessDialog(context);
                      } else {
                        setState(() {
                          showMore = !showMore;
                        });
                      }
                    },
                    icon:
                    Icon(showMore ? Icons.expand_less : Icons.expand_more),
                    label: Text(
                      showMore ? 'View Less' : 'View More',
                      style: TextStyle(
                          color: CustomColor.colorAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),
                ),
              if (showMore && page[0].viewMore != null)
                Expanded(
                  flex: 1,
                  child: WebViewWidget(controller: moreController),
                ),
            ],
          ),
        ),
      );
    } else {
      return Center(
        child: Text("NO Data Found!!!"),
      );
    }
  }

  Future<void> _launchInBrowser(String url) async {
    try {
      print('Attempting to launch URL in browser: $url');
      final Uri uri = Uri.parse(url);

      // Try to launch without checking canLaunchUrl (it often returns false incorrectly)
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (launched) {
        print('Successfully launched URL: $url');
      } else {
        print('Failed to launch URL: $url');
        Utils.showToast('Could not open link');
      }
    } catch (e) {
      print('Error launching URL: $e');
      Utils.showToast('Error opening link: ${e.toString()}');
    }
  }
}



// import 'dart:async';
// import 'dart:convert';
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
// import 'package:http/http.dart' as http;
// import 'package:url_launcher/url_launcher.dart';
// import 'package:ursapp/constant/config.dart';
// import 'package:ursapp/constant/custom_color.dart';
// import 'package:ursapp/constant/shared_pref.dart';
// import 'package:ursapp/constant/utils.dart';
// import 'package:ursapp/databases/database_helper.dart';
// import 'package:ursapp/model/page_id.dart';
//
// class MyWebView extends StatefulWidget {
//   final String title;
//
//   MyWebView(this.title);
//   @override
//   _WebViewState createState() => _WebViewState();
// }
//
// class _WebViewState extends State<MyWebView> {
//   late Future<List<PageId>> itemList;
//   int _time = 0;
//   late Timer _timer;
//   bool showMore = false;
//   late WebViewController mainController;
//   late WebViewController moreController;
//
//   @override
//   void initState() {
//     super.initState();
//     setTimer();
//     itemList = DatabaseHelper().getSubCategoryDetails(widget.title);
//
//     // Initialize controllers
//     mainController = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(const Color(0x00000000))
//       ..setNavigationDelegate(_createNavigationDelegate());
//
//     moreController = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setBackgroundColor(const Color(0x00000000))
//       ..setNavigationDelegate(_createNavigationDelegate());
//   }
//
//   NavigationDelegate _createNavigationDelegate() {
//     return NavigationDelegate(
//         onNavigationRequest: (NavigationRequest request) {
//           if (request.url.startsWith('http')) {
//             // ADD THIS CHECK HERE:
//             if (!Utils.checkBusinessUser(context)) {
//               return NavigationDecision.prevent; // Stops the link and shows the dialog
//             }
//             _launchInBrowser(request.url);
//             return NavigationDecision.prevent;
//           }
//           return NavigationDecision.navigate;
//         }
//       // onNavigationRequest: (NavigationRequest request) {
//       //   print('Navigation request: ${request.url}');
//       //   // Open HTTP/HTTPS links in external browser
//       //   if (request.url.startsWith('http://') || request.url.startsWith('https://')) {
//       //     _launchInBrowser(request.url);
//       //     return NavigationDecision.prevent;
//       //   }
//       //   // Allow other navigation (like data URLs for HTML content)
//       //   return NavigationDecision.navigate;
//       // },
//       onProgress: (int progress) {},
//       onPageStarted: (String url) {
//         print('Page started: $url');
//       },
//       onPageFinished: (String url) {
//         print('Page finished: $url');
//       },
//       onWebResourceError: (WebResourceError error) {
//         print('WebView error: ${error.description}');
//       },
//     );
//   }
//
//   void setTimer() {
//     const oneDecimal = const Duration(seconds: 1);
//     _timer = new Timer.periodic(oneDecimal, (Timer timer) => {_time = _time + 1});
//   }
//
//   @override
//   void dispose() {
//     _timer.cancel();
//     updateTime();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.title),
//         leading: IconButton(
//             icon: Platform.isAndroid
//                 ? Icon(Icons.arrow_back)
//                 : Icon(Icons.arrow_back_ios),
//             onPressed: () {
//               Navigator.of(context).pop();
//             }),
//       ),
//       body: FutureBuilder<List<PageId>>(
//         future: itemList,
//         builder: (context, snapshot) {
//           if (snapshot.data != null && snapshot.data!.length < 0) {
//             return Center(
//               child: Text("NO Data Found!!!"),
//             );
//           }
//           return snapshot.hasData
//               ? getWebView2(snapshot.data!)
//               : Center(
//                   child: CircularProgressIndicator(
//                   backgroundColor: CustomColor.colorOrange,
//                 ));
//         },
//       ),
//     );
//   }
//
//   Future<void> updateTime() async {
//     try {
//       Map<String, String> body = {
//         'category_name': widget.title,
//         'viewtime': _time.toString()
//       };
//       final res =
//           await http.post(Uri.parse(Config.getPageAnalysisApi), body: body);
//       if (res.statusCode == 200) {
//         print(res.body.toString());
//       }
//     } catch (e) {
//       print(e.toString());
//     }
//   }
//
//   Widget getWebView2(List<PageId> page) {
//     if (page.length > 0) {
//       // Load HTML content into controllers
//       mainController.loadRequest(
//         Uri.dataFromString(
//           page[0].description ?? "",
//           mimeType: 'text/html',
//           encoding: Encoding.getByName('utf-8'),
//         ),
//       );
//
//       if (page[0].viewMore != null && page[0].viewMore!.isNotEmpty) {
//         moreController.loadRequest(
//           Uri.dataFromString(
//             page[0].viewMore ?? "",
//             mimeType: 'text/html',
//             encoding: Encoding.getByName('utf-8'),
//           ),
//         );
//       }
//
//       return SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: Column(
//             children: [
//               Expanded(
//                 flex: showMore ? 1 : 2,
//                 child: WebViewWidget(controller: mainController),
//               ),
//               if (page[0].viewMore != null && page[0].viewMore!.isNotEmpty)
//                 Align(
//                   alignment: Alignment.centerRight,
//                   child: TextButton.icon(
//                     onPressed: () {
//                       if (Utils.prefs.getString(SharedPrefs.userTypeKey) ==
//                           'General') {
//                         Utils.showBusinessDialog(context);
//                       } else {
//                         setState(() {
//                           showMore = !showMore;
//                         });
//                       }
//                     },
//                     icon:
//                         Icon(showMore ? Icons.expand_less : Icons.expand_more),
//                     label: Text(
//                       showMore ? 'View Less' : 'View More',
//                       style: TextStyle(
//                           color: CustomColor.colorAccent,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16),
//                     ),
//                   ),
//                 ),
//               if (showMore && page[0].viewMore != null)
//                 Expanded(
//                   flex: 1,
//                   child: WebViewWidget(controller: moreController),
//                 ),
//             ],
//           ),
//         ),
//       );
//     } else {
//       return Center(
//         child: Text("NO Data Found!!!"),
//       );
//     }
//   }
//
//   Future<void> _launchInBrowser(String url) async {
//     try {
//       print('Attempting to launch URL in browser: $url');
//       final Uri uri = Uri.parse(url);
//
//       // Try to launch without checking canLaunchUrl (it often returns false incorrectly)
//       final bool launched = await launchUrl(
//         uri,
//         mode: LaunchMode.externalApplication,
//       );
//
//       if (launched) {
//         print('Successfully launched URL: $url');
//       } else {
//         print('Failed to launch URL: $url');
//         Utils.showToast('Could not open link');
//       }
//     } catch (e) {
//       print('Error launching URL: $e');
//       Utils.showToast('Error opening link: ${e.toString()}');
//     }
//   }
// }
