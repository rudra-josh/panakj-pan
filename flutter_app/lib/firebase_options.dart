import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
      default:
        return android;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyA_device_streaming_key',
    appId: '1:116202207506831981230:web:1cce51be',
    messagingSenderId: '116202207506831981230',
    projectId: 'device-streaming-1cce51be',
    authDomain: 'device-streaming-1cce51be.firebaseapp.com',
    storageBucket: 'device-streaming-1cce51be.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA_device_streaming_key',
    appId: '1:116202207506831981230:android:1cce51be',
    messagingSenderId: '116202207506831981230',
    projectId: 'device-streaming-1cce51be',
    storageBucket: 'device-streaming-1cce51be.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyA_device_streaming_key',
    appId: '1:116202207506831981230:ios:1cce51be',
    messagingSenderId: '116202207506831981230',
    projectId: 'device-streaming-1cce51be',
    storageBucket: 'device-streaming-1cce51be.firebasestorage.app',
    iosBundleId: 'com.example.paanParlourApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyA_device_streaming_key',
    appId: '1:116202207506831981230:ios:1cce51be',
    messagingSenderId: '116202207506831981230',
    projectId: 'device-streaming-1cce51be',
    storageBucket: 'device-streaming-1cce51be.firebasestorage.app',
    iosBundleId: 'com.example.paanParlourApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyA_device_streaming_key',
    appId: '1:116202207506831981230:web:1cce51be',
    messagingSenderId: '116202207506831981230',
    projectId: 'device-streaming-1cce51be',
    authDomain: 'device-streaming-1cce51be.firebaseapp.com',
    storageBucket: 'device-streaming-1cce51be.firebasestorage.app',
  );
}
