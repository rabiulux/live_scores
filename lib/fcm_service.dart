import 'package:firebase_messaging/firebase_messaging.dart';

class FcmService {
  static Future<void> initialize() async{
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: true,
        sound: true
    );
    //Foreground notification
    FirebaseMessaging.onMessage.listen(_handleRemoteMessage);
    //Background notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessage);

    //Terminated app notification
    FirebaseMessaging.onBackgroundMessage(onBackgroundNotification);

  }

  static void _handleRemoteMessage(RemoteMessage message){
    print(message.notification?.title);
    print(message.notification?.body);
    print(message.data);
  }

  static Future<String?> getToken() async{
    return FirebaseMessaging.instance.getToken();
  }

  static void listenTokenOnChange(){
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print(newToken);
      //send to server;
    });
  }

}

//TOP level function
Future<void> onBackgroundNotification(RemoteMessage message) async{
  print(message.notification?.title);
  print(message.notification?.body);
  print(message.data);
}

