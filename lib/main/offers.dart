import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:ursapp/constant/config.dart';
import 'package:ursapp/constant/custom_color.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/main/web_view.dart';
import 'package:ursapp/model/offer_model.dart';

class OffersPage extends StatefulWidget {
  @override
  _OfferPageState createState() => _OfferPageState();
}

class _OfferPageState extends State<OffersPage> {
  List<OfferModel> _offerList = [];

  String stripHtmlTags(String htmlString) {
    RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
    return htmlString.replaceAll(exp, '').replaceAll('&nbsp;', ' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Scheme"),
        centerTitle: true,
      ),
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.grey[300]!, CustomColor.holoGreen500],
            tileMode: TileMode.clamp,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: FutureBuilder<List<OfferModel>>(
              future: fetchOffers(),
              builder: (context, snapshot) {
                if (snapshot.hasError)
                  return _errorWidget(
                      snapshot.error.toString().replaceAll("Exception:", ""));

                return snapshot.hasData
                    ? ListItem(snapshot.data!)
                    : Center(
                        child: CircularProgressIndicator(
                        backgroundColor: CustomColor.colorOrange,
                      ));
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<List<OfferModel>> fetchOffers() async {
    Map<String, String> headers = {"Content-type": "application/json"};
    final response = await http
        .get(Uri.parse(Config.getOfferApi), headers: headers)
        .timeout(Duration(seconds: 15));

    if (response.statusCode == 200) {
      _offerList.clear();
      var data = json.decode(response.body)['offer'] as List;
      print(data);
      for (int i = 0; i < data.length; i++) {
        String id = data[i]["id"];
        String title = data[i]["title"];
        String subCategoryId = data[i]["sub_category_id"];
        String subCategoryName = data[i]["sub_category_name"];
        String image = data[i]["image"];
        String description = data[i]["description"];
        String status = data[i]["status"];
        String updatedAt = data[i]["updated_at"];
        _offerList.add(
          OfferModel(id, title, subCategoryId, subCategoryName, image,
              description, status, updatedAt),
        );
      }
      return _offerList;
    } else {
      throw (response.statusCode == 502)
          ? Exception('No offer available')
          : Exception('Unable to fetch offers');
    }
  }

  // ignore: non_constant_identifier_names
  Widget ListItem(List<OfferModel> itemList) {
    return ListView.builder(
      itemCount: itemList.length,
      itemBuilder: (context, index) {
        return myCard(itemList[index]);
      },
    );
  }

  Widget myCard(OfferModel offer) {
    return Card(
      child: InkWell(
        onTap: () {
          if (offer.subCategoryName != null) {
            Navigator.push(
                context, Utils.createRoute(MyWebView(offer.subCategoryName)));
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (offer.image != null && offer.image.contains("http"))
                Image.network(
                  offer.image,
                  errorBuilder: (context, error, stackTrace) {
                    print('Image load error: $error');
                    return Container(
                      height: 200,
                      color: Colors.grey[300],
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, size: 50, color: Colors.grey[600]),
                            SizedBox(height: 8),
                            Text('Image not available', style: TextStyle(color: Colors.grey[600])),
                            Text('URL: ${offer.image}', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                          ],
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                ),
              SizedBox(height: 5),
              if (offer.updated_at != null && offer.updated_at.isNotEmpty)
                _buildHtmlWidget(
                  '<span style="font-size:12px;color:#FF6347;font-weight:bold">${offer.updated_at}</span>',
                  30,
                ),
              SizedBox(height: 5),
              if (offer.title != null && offer.title.isNotEmpty)
                _buildHtmlWidget(
                  '<div style="font-size:14px">${offer.title}</div>',
                  50,
                ),
              SizedBox(height: 10),
              Text(
                'Description:',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              SizedBox(height: 5),
              if (offer.description != null && offer.description.isNotEmpty)
                _buildHtmlWidget(
                  '<div style="font-size:10px">${offer.description}</div>',
                  100,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHtmlWidget(String htmlContent, double height) {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            // If it's a link click (not the initial data load)
            if (request.url.startsWith('http://') || request.url.startsWith('https://')) {
              // Open link in full webview
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyWebView(request.url),
                ),
              );
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.dataFromString(
          htmlContent,
          mimeType: 'text/html',
          encoding: Encoding.getByName('utf-8'),
        ),
      );

    return SizedBox(
      height: height,
      child: WebViewWidget(controller: controller),
    );
  }

  Widget _errorWidget(String msg) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Align(
            alignment: Alignment.center,
            child: Text(
              msg,
              style: TextStyle(
                  fontSize: 20,
                  color: CustomColor.colorWhite,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
        )
      ],
    );
  }
}
