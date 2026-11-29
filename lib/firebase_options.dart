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
      default:
        return web;
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCLlr490NuMmtokjiKlkjEIWxHxVRzAAdQ',
    appId: '1:604276728474:web:bb2c1c334d84c36bf27523',
    messagingSenderId: '604276728474',
    projectId: 'unti1-4dadd',
    authDomain: 'unti1-4dadd.firebaseapp.com',
    storageBucket: 'unti1-4dadd.firebasestorage.app',
    measurementId: 'G-7TVN116JGY',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCZPRr7NSYpk1JygJqaIYuY60lzI1nK_YA',
    appId: '1:604276728474:android:12cf29b7953756d8f27523',
    messagingSenderId: '604276728474',
    projectId: 'unti1-4dadd',
    storageBucket: 'unti1-4dadd.firebasestorage.app',
  );
}
