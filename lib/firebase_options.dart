import 'package:firebase_core/firebase_core.dart';

/// Use the SAME Firebase project as the Customer App, but register this
/// Admin app as its own Android app (package: com.usmankahotel.admin).
/// Replace the YOUR_... placeholders (see README step 3). These values
/// identify your project; they are not secrets.
class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_API_KEY',
    appId: 'YOUR_ADMIN_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
  );

  static FirebaseOptions get currentPlatform => android;

  static bool get isConfigured =>
      !android.apiKey.startsWith('YOUR_') &&
      !android.appId.startsWith('YOUR_') &&
      !android.projectId.startsWith('YOUR_');
}
