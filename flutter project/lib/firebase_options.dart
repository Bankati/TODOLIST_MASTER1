// Fichier généré pour la configuration Firebase (Android + Web).
// Projet : todolist-4803d
// Si l'app Web ne fonctionne pas, exécute "flutterfire configure" après "firebase login".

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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for fuchsia - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDh17gCoUL1pi2im0dXcbb-3ceDmZPceJw',
    appId: '1:280236014593:web:2916a10321494743145400',
    messagingSenderId: '280236014593',
    projectId: 'todolist-4803d',
    authDomain: 'todolist-4803d.firebaseapp.com',
    storageBucket: 'todolist-4803d.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDh17gCoUL1pi2im0dXcbb-3ceDmZPceJw',
    appId: '1:280236014593:android:2fada4b889492ba8145400',
    messagingSenderId: '280236014593',
    projectId: 'todolist-4803d',
    storageBucket: 'todolist-4803d.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDh17gCoUL1pi2im0dXcbb-3ceDmZPceJw',
    appId: '1:280236014593:ios:0',
    messagingSenderId: '280236014593',
    projectId: 'todolist-4803d',
    storageBucket: 'todolist-4803d.firebasestorage.app',
    iosBundleId: 'com.todolist.todolistApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDh17gCoUL1pi2im0dXcbb-3ceDmZPceJw',
    appId: '1:280236014593:ios:0',
    messagingSenderId: '280236014593',
    projectId: 'todolist-4803d',
    storageBucket: 'todolist-4803d.firebasestorage.app',
    iosBundleId: 'com.todolist.todolistApp',
  );
}
