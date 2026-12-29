import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/app.dart';
import 'package:meal_khata/data/local/hive/hive_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final Directory tempDir = await Directory.systemTemp.createTemp(
      'meal_khata_test',
    );
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Unauthenticated launch shows sign-in screen and blocks dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MessApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Meal Khata'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Dashboard'), findsNothing);
    expect(find.text('Meals'), findsNothing);
    expect(find.text('Expenses'), findsNothing);
  });
}
