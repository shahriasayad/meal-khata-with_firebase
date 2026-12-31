import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../firebase_options.dart';
import 'app_firebase_service.dart';

class FirebaseInitializer {
  static const int _firestoreCacheSizeBytes = 40 * 1024 * 1024; // 40 MB

  static Future<FirebaseApp> initialize() async {
    final FirebaseApp app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          )
        : Firebase.app();
    AppFirebaseService.instance.init(app: app);

    // Enable local Firestore persistence with a bounded cache so repeated
    // launches and reconnects reuse cached docs and preserve Spark read quota.
    try {
      AppFirebaseService.instance.firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: _firestoreCacheSizeBytes,
      );
    } catch (_) {
      // Ignore if Firestore settings were already locked or unsupported.
    }

    return app;
  }

  FirebaseInitializer._();
}
