import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shopies/splashscreen.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'src/navigation_controls.dart';
import 'src/web_view_stack.dart';

void main() {
  runApp(
     MaterialApp(

      home: SplashScreen(),
    ),
  );
  Future<void> launchUrl() async {}
}

class WebViewApp extends StatefulWidget {
  const WebViewApp({super.key});





  @override
  State<WebViewApp> createState() => _WebViewAppState();

}

class _WebViewAppState extends State<WebViewApp> {
  late StreamSubscription subscription;
  late final WebViewController controller;

  var isDeviceConnected = false;
  bool isAlertSet = false;



  @override
  getConnectivity() =>
      subscription = Connectivity().onConnectivityChanged.listen(
            (ConnectivityResult result) async {
          isDeviceConnected = await InternetConnectionChecker().hasConnection;
          if (!isDeviceConnected && isAlertSet == false) {
            showDialogBox();
            setState(() => isAlertSet = true);
          }
        },
      );

  @override
  void dispose() {
    super.dispose();
  }


  @override
  void initState() {
    getConnectivity();
    super.initState();
    super.initState();
    controller = WebViewController()
      ..loadRequest(
        Uri.parse('https://shopies.pk'),
      );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          final value = await showDialog<bool>(
              context: context, builder: (context) {
            return AlertDialog(
              title: const Text("Alert"),
              content: const Text("Do you want to Exit?"),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('No'),),
                ElevatedButton(onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Exit'),),
              ],
            );
          });
          if (value != null) {
            return Future.value(value);
          } else {
            return Future.value(false);
          }
        },
        child: Scaffold(
            appBar: AppBar(
              title: const Text('Shopies.pk'),
              actions: [
                NavigationControls(controller: controller),
                // ADD menu
              ],
            ),
            body: WebViewStack(controller: controller),
          floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
          floatingActionButton: FloatingActionButton(
            backgroundColor: Colors.green,
            onPressed: (){

              String url =
                  "https://wa.me/+923094414991/?text=Is this product still Available?";
              launch(url);

            },
            child: FaIcon(FontAwesomeIcons.whatsapp),


          )
        ),

    );


  }

  void showDialogBox() => showCupertinoDialog<String>(
    context: context,
    builder: (BuildContext context) => CupertinoAlertDialog(
      title: const Text('No Connection'),
      content: const Text('Please check your internet connectivity'),
      actions: <Widget>
      [
        TextButton(
          onPressed: () async {
            Navigator.pop(context, 'cancel');
            setState(()=> isAlertSet = false);
            isDeviceConnected =
            await InternetConnectionChecker().hasConnection;
            if(!isDeviceConnected){
              showDialogBox();
              setState(()=> isAlertSet = true);
            }
          },
          child: const Text('OK'),
        )
      ],

    ),
  );
}
