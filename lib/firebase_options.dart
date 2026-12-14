import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Loads Firebase configuration values from `.env` so API keys and project IDs
/// are not committed directly in source code.
class DefaultFirebaseOptions {
  static String _requireEnv(String key) {
    final value = dotenv.env[key]?.trim();
    if (value == null || value.isEmpty) {
      throw StateError(
        'Missing "$key" in .env. Copy .env.example to .env and fill in your Firebase credentials.',
      );
    }
    return value;
  }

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
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: _requireEnv('FIREBASE_WEB_API_KEY'),
        appId: _requireEnv('FIREBASE_WEB_APP_ID'),
        messagingSenderId: _requireEnv('FIREBASE_MESSAGING_SENDER_ID'),
        projectId: _requireEnv('FIREBASE_PROJECT_ID'),
        authDomain: _requireEnv('FIREBASE_WEB_AUTH_DOMAIN'),
        storageBucket: _requireEnv('FIREBASE_STORAGE_BUCKET'),
      );

  static FirebaseOptions get android => FirebaseOptions(
        apiKey: _requireEnv('FIREBASE_ANDROID_API_KEY'),
        appId: _requireEnv('FIREBASE_ANDROID_APP_ID'),
        messagingSenderId: _requireEnv('FIREBASE_MESSAGING_SENDER_ID'),
        projectId: _requireEnv('FIREBASE_PROJECT_ID'),
        storageBucket: _requireEnv('FIREBASE_STORAGE_BUCKET'),
      );

  static FirebaseOptions get ios => FirebaseOptions(
        apiKey: _requireEnv('FIREBASE_IOS_API_KEY'),
        appId: _requireEnv('FIREBASE_IOS_APP_ID'),
        messagingSenderId: _requireEnv('FIREBASE_MESSAGING_SENDER_ID'),
        projectId: _requireEnv('FIREBASE_PROJECT_ID'),
        storageBucket: _requireEnv('FIREBASE_STORAGE_BUCKET'),
        iosBundleId: _requireEnv('FIREBASE_IOS_BUNDLE_ID'),
      );

  static FirebaseOptions get macos => FirebaseOptions(
        apiKey: _requireEnv('FIREBASE_MACOS_API_KEY'),
        appId: _requireEnv('FIREBASE_MACOS_APP_ID'),
        messagingSenderId: _requireEnv('FIREBASE_MESSAGING_SENDER_ID'),
        projectId: _requireEnv('FIREBASE_PROJECT_ID'),
        storageBucket: _requireEnv('FIREBASE_STORAGE_BUCKET'),
        iosBundleId: _requireEnv('FIREBASE_MACOS_BUNDLE_ID'),
      );
}
