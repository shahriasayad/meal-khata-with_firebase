import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:meal_khata/app.dart';
import 'package:meal_khata/data/local/hive/hive_initializer.dart';
import 'package:meal_khata/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await HiveInitializer.initialize();
  runApp(const MessApp());
}
