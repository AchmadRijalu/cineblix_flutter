import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC3RTCQ8rvqIBVlCvwXmw76HnrWoh0Ob2Y',
    appId: '1:539941000049:android:6f98a23e02cc1789735cd0',
    messagingSenderId: '539941000049',
    projectId: 'cineblix-flutter-d69c7',
    storageBucket: 'cineblix-flutter-d69c7.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDY0RANSOTkJ_Ji62YLrPSeC-afoyBtbXM',
    appId: '1:539941000049:ios:4ea4c079e71eafa8735cd0',
    messagingSenderId: '539941000049',
    projectId: 'cineblix-flutter-d69c7',
    storageBucket: 'cineblix-flutter-d69c7.firebasestorage.app',
    iosBundleId: 'com.example.cineblixFlutter',
  );
}
