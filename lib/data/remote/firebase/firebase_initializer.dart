import 'package:firebase_core/firebase_core.dart';

import '../../../firebase_options.dart';
import 'app_firebase_service.dart';

class FirebaseInitializer {
  static Future<FirebaseApp> initialize() async {
    final FirebaseApp app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          )
        : Firebase.app();
    AppFirebaseService.instance.init(app: app);
    return app;
  }

  FirebaseInitializer._();
}
