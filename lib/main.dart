import 'package:chat_app/screens/chat_page.dart';
import 'package:chat_app/screens/home_page.dart';
import 'package:chat_app/screens/login_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_animated_splash/flutter_animated_splash.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'package:firebase_core/firebase_core.dart';
import 'model/notification_handler.dart';
 void main()async{
   WidgetsFlutterBinding.ensureInitialized();
   await Firebase.initializeApp();
   final notification = Messanger_notification();
   await notification.initLocal();
   await notification.requestPermission();
   await notification.getToken();
   notification.ListenTomsg();

   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg){
     handleNotification(msg);


   });
   FirebaseMessaging.instance.getInitialMessage().then((msg){
     if(msg != null ){
       handleNotification(msg);
     }
   });
   runApp(MyApp());
 }
 final GlobalKey<NavigatorState> navigatorkey = GlobalKey<NavigatorState>();
//final GlobalKey<NavigatorState> navigatorkey = GlobalKey<NavigatorState>();
void handleNotification(RemoteMessage msg)async{
  final senderId = msg.data['senderId'];
  final chatId = msg.data['chatId'];

  if(senderId != null && chatId != null){
    navigatorkey.currentState!.push(MaterialPageRoute(builder: (context)=>ChatPage(user: senderId, name: chatId)));
  }

}
 
 class MyApp extends StatelessWidget {
   const MyApp({super.key});
 
   @override
   Widget build(BuildContext context) {

     return MaterialApp(
       navigatorKey: navigatorkey,
      // home: HomePage(),
       home: FirebaseAuth.instance.currentUser != null ? HomePage() :LoginScreen(),
       debugShowCheckedModeBanner: false,
     );
   }
 }




 