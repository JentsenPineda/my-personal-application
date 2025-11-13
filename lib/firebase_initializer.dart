import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'firebase_options.dart';

class FirebaseInitializer {
  static FirebaseApp? _defaultApp;
  static FirebaseApp? _customApp;
  static FirebaseDatabase? _database;

  static Future<void> initialize() async {
    try {
      // ✅ Initialize DEFAULT app if not yet initialized
      if (Firebase.apps.isEmpty) {
        _defaultApp = await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } else {
        _defaultApp = Firebase.apps.firstWhere(
          (app) => app.name == '[DEFAULT]',
          orElse: () => Firebase.apps.first,
        );
      }

      // ✅ Check if custom app exists
      final existingCustomApp = Firebase.apps
          .where((app) => app.name == 'customApp')
          .toList();

      if (existingCustomApp.isEmpty) {
        _customApp = await Firebase.initializeApp(
          name: 'customApp',
          options: DefaultFirebaseOptions.currentPlatform.copyWith(
            databaseURL:
                'https://personal-app-reanze-default-rtdb.asia-southeast1.firebasedatabase.app',
          ),
        );
      } else {
        _customApp = existingCustomApp.first;
      }

      // ✅ Initialize Firebase Database for custom app
      _database = FirebaseDatabase.instanceFor(app: _customApp!);

      print('✅ Firebase initialized safely (default + custom ready)');
    } catch (e) {
      print('❌ Firebase initialization error: $e');
      rethrow;
    }
  }

  static FirebaseApp get defaultApp => _defaultApp!;
  static FirebaseDatabase get database => _database!;
}
