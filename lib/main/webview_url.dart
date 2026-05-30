import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';

class WebViewWithUrl extends StatefulWidget {
  final String title;
  final String param;

  WebViewWithUrl(this.title, this.param);

  @override
  _WebViewWithUrlState createState() => _WebViewWithUrlState();
}

class _WebViewWithUrlState extends State<WebViewWithUrl> {
  late Future<String> getData;
  late WebViewController controller;

  @override
  void initState() {
    super.initState();
    getData = getDocumentData(widget.param);

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (Utils.prefs.getString(SharedPrefs.userTypeKey) == 'General') {
              Utils.showBusinessDialog(context);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {},
          onWebResourceError: (WebResourceError error) {},
        ),
      );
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
      body: FutureBuilder<String>(
        future: getData,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            controller.loadRequest(
              Uri.dataFromString(
                snapshot.data!,
                mimeType: 'text/html',
                encoding: Encoding.getByName('utf-8'),
              ),
            );
            return WebViewWidget(controller: controller);
          } else {
            return Center(
              child: CircularProgressIndicator(
                backgroundColor: CustomColor.colorOrange,
              ),
            );
          }
        },
      ),
    );
  }

  Future<String> getDocumentData(String name) async {
    String desc = '';
    try {
      Map<String, String> body = {name: name};
      final res = await http.post(
          Uri.parse(Config.host + widget.param + '.php'),
          body: body);
      if (res.statusCode == 200) {
        var data = json.decode(res.body);
        desc = data[name];
      } else {
        Utils.showToast('Error while loading page');
      }
      return desc;
    } catch (e) {
      throw e.toString();
    }
  }
}
