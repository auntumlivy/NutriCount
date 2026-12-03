import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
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
    apiKey: 'AIzaSyDksA0c7GaKpfT6h2V3CzMt-x0CMP9snBE',
    appId: '1:1040354716499:android:a4be62cd2c8fcdc9820fa6',
    messagingSenderId: '1040354716499',
    projectId: 'nutricount-b9141',
    storageBucket: 'nutricount-b9141.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAK1rNJNfnz4r85NsEvxq3iww3yyHevBK0',
    appId: '1:1040354716499:ios:24df281a38f7dfa1820fa6',
    messagingSenderId: '1040354716499',
    projectId: 'nutricount-b9141',
    storageBucket: 'nutricount-b9141.firebasestorage.app',
    iosClientId: '1040354716499-luabqh3r2qf7peut9fcmr5cnls2dumc6.apps.googleusercontent.com',
    iosBundleId: 'com.example.testt',
  );
  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyAK1rNJNfnz4r85NsEvxq3iww3yyHevBK0',
    appId: '1:1040354716499:ios:24df281a38f7dfa1820fa6',
    messagingSenderId: '1040354716499',
    projectId: 'nutricount-b9141',
    storageBucket: 'nutricount-b9141.firebasestorage.app',
    iosClientId: '1040354716499-luabqh3r2qf7peut9fcmr5cnls2dumc6.apps.googleusercontent.com',
    iosBundleId: 'com.example.testt',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBYt76zeXPcJdC9W5kweiaA8jkoguVp0K0',
    appId: '1:1040354716499:web:9205af907530c425820fa6',
    messagingSenderId: '1040354716499',
    projectId: 'nutricount-b9141',
    authDomain: 'nutricount-b9141.firebaseapp.com',
    storageBucket: 'nutricount-b9141.firebasestorage.app',
  );
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBYt76zeXPcJdC9W5kweiaA8jkoguVp0K0',
    appId: '1:1040354716499:web:9205af907530c425820fa6',
    messagingSenderId: '1040354716499',
    projectId: 'nutricount-b9141',
    authDomain: 'nutricount-b9141.firebaseapp.com',
    storageBucket: 'nutricount-b9141.firebasestorage.app',
  );
}
