import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class Messanger_notification {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> initLocal () async{
    AndroidInitializationSettings androidSetting = AndroidInitializationSettings('@mipmap/ic_launcher');
    InitializationSettings settings = InitializationSettings(android: androidSetting);
    await _localNotificationsPlugin.initialize(settings: settings,
    onDidReceiveNotificationResponse: (response) {
      print('notification clicked');
    }
    );

  }
  //Request Permission
Future<void> requestPermission()async {
  NotificationSettings settings = await _firebaseMessaging.requestPermission(
    alert: true,
    badge: true,
    sound: true,
    announcement: true,
    providesAppNotificationSettings: true,
    provisional: true,
    carPlay: true,
    criticalAlert: true,

  );
  print('permission ${settings.authorizationStatus}');
}

    Future<void> getToken() async {
      String? token = await _firebaseMessaging.getToken();
      print('FCM token : $token');
      final user = FirebaseAuth.instance.currentUser;

      if(user !=null  && token !=null){
        await FirebaseFirestore.instance.collection('users').doc(user.uid).update({'fcmToken':token});
      }

    }

    Future<void> showNotification(RemoteMessage msg ) async {
      AndroidNotificationDetails androidDetails = AndroidNotificationDetails('channelId', 'channelName',importance:Importance.max,priority: Priority.high  );
      NotificationDetails details = NotificationDetails(android: androidDetails);

      await _localNotificationsPlugin.show(
          id: 0,
          title: msg.notification?.title ?? 'new message',
          body: msg.notification?.body ?? "",
        notificationDetails: details,
        payload: msg.data['chatId']
      );



    }
    void ListenTomsg() {
      FirebaseMessaging.onMessage.listen((RemoteMessage msg){
        print('foreground message: ${msg.notification?.title}');
        print('body of the notification: ${msg.notification?.body}');

        showNotification(msg);

      });
    }
}

