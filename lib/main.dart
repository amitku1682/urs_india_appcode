import 'package:flutter/material.dart';
import 'package:ursapp/constant/push_nofitications.dart';
import 'package:ursapp/constant/shared_pref.dart';
import 'package:ursapp/constant/utils.dart';
import 'package:ursapp/main/main_page.dart';
import 'package:ursapp/login/login_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    Map<int, Color> color = {
      50: Color.fromRGBO(0, 52, 47, .1),
      100: Color.fromRGBO(0, 52, 47, .2),
      200: Color.fromRGBO(0, 52, 47, .3),
      300: Color.fromRGBO(0, 52, 47, .4),
      400: Color.fromRGBO(0, 52, 47, .5),
      500: Color.fromRGBO(0, 52, 47, .6),
      600: Color.fromRGBO(0, 52, 47, .7),
      700: Color.fromRGBO(0, 52, 47, .8),
      800: Color.fromRGBO(0, 52, 47, .9),
      900: Color.fromRGBO(0, 52, 47, 1),
    };
   final MaterialColor colorCustom = MaterialColor(0xFF008577, color);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'URS INDIA',
      theme: ThemeData(
        primarySwatch: colorCustom,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home:CheckLogin(),
    );
  }
}

class CheckLogin extends StatefulWidget {
  @override
  _CheckLoginState createState() => _CheckLoginState();
}

class _CheckLoginState extends State<CheckLogin> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() async {
    await Future.delayed(Duration(seconds: 2));

    // Ensure SharedPreferences is initialized no matter what
    try {
      Utils.prefs = await SharedPreferences.getInstance();
      print('SharedPreferences initialized successfully');
    } catch (e) {
      print('First attempt failed: $e, retrying...');
      await Future.delayed(Duration(seconds: 1));
      try {
        Utils.prefs = await SharedPreferences.getInstance();
        print('SharedPreferences initialized on retry');
      } catch (e2) {
        print('Retry also failed: $e2');
      }
    }

    // Check login status
    bool isLogin = false;
    if (Utils.prefs != null) {
      isLogin = Utils.prefs.getBool(SharedPrefs.loginKey) ?? false;
    }

    // Navigate
    if (mounted) {
      if (isLogin) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MainPage()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset('assets/graphic.png', width: 100, height: 100),
      ),
    );
  }
}
