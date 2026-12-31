import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:meal_khata/core/localization/khata_formatters.dart';
import 'package:meal_khata/core/localization/l10n_extensions.dart';
import 'package:meal_khata/core/localization/locale_controller.dart';
import 'package:meal_khata/core/theme/app_theme.dart';
import 'package:meal_khata/data/local/hive/hive_constants.dart';
import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/group_model.dart';
import 'package:meal_khata/data/models/invitation_model.dart';
import 'package:meal_khata/data/models/membership_model.dart';
import 'package:meal_khata/data/models/mess_models.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/remote/firebase/firebase_auth_error_mapper.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';
import 'package:meal_khata/features/auth/forgot_password_screen/screen/forgot_password_screen.dart';
import 'package:meal_khata/features/auth/login_screen/screen/login_screen.dart';
import 'package:meal_khata/features/auth/member_onboarding_screen/screen/member_onboarding_screen.dart';
import 'package:meal_khata/features/auth/register_screen/screen/register_screen.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/categories_screen/screen/categories_screen.dart';
import 'package:meal_khata/features/mess/contribution_history/screen/contribution_history_screen.dart';
import 'package:meal_khata/features/mess/dashboard_screen/screen/dashboard_screen.dart';
import 'package:meal_khata/features/mess/expense_screen/screen/expense_screen.dart';
import 'package:meal_khata/features/mess/home_screen/screen/home_screen.dart';
import 'package:meal_khata/features/mess/invitations_screen/screen/invitations_screen.dart';
import 'package:meal_khata/features/mess/meal_entry_screen/screen/meal_entry_screen.dart';
import 'package:meal_khata/features/mess/meal_history_report/screen/meal_history_report_screen.dart';
import 'package:meal_khata/features/mess/members_screen/screen/members_screen.dart';
import 'package:meal_khata/features/mess/menu_screen/screen/menu_screen.dart';
import 'package:meal_khata/features/mess/payment_screen/screen/payment_screen.dart';
import 'package:meal_khata/features/mess/settings_screen/screen/settings_screen.dart';
import 'package:meal_khata/features/mess/summary_screen/screen/summary_screen.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';
import 'package:meal_khata/features/notes/screen/notes_screen.dart';
import 'package:meal_khata/l10n/app_localizations.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('meal_khata_l10n_test_');
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() {
    Get.testMode = true;
    Get.reset();
    HiveService.instance.languageCode = 'en';
    HiveService.instance.rawMembers = <Member>[];
    HiveService.instance.rawMeals = <MealEntry>[];
    HiveService.instance.rawExpenses = <Expense>[];
    HiveService.instance.rawPayments = <Payment>[];
    HiveService.instance.rawCategories = List<String>.from(
      HiveConstants.defaultCategories,
    );
    HiveService.instance.rawNotes = const [];
  });

  tearDown(() {
    Get.reset();
  });

  Future<void> seedSignedInManager() async {
    final localeCtrl = Get.put(LocaleController(), permanent: true);
    final authVm = Get.put(
      AuthViewModel(repository: AuthRepository()),
      permanent: true,
    );
    await Future<void>.delayed(Duration.zero);

    final now = DateTime(2026, 12, 15);
    const uid = 'mgr-1';
    const groupId = 'grp-707';
    authVm.currentUser.value = const AuthSessionUser(
      uid: uid,
      email: 'manager@example.com',
      displayName: 'Shahria',
    );
    authVm.userProfile.value = UserModel(
      uid: uid,
      displayName: 'Shahria',
      email: 'manager@example.com',
      role: MemberRole.manager,
      activeGroupId: groupId,
      groupIds: const [groupId],
      createdAt: now,
      updatedAt: now,
    );
    authVm.activeGroup.value = GroupModel(
      id: groupId,
      name: 'Mess 707',
      managerUid: uid,
      createdBy: uid,
      status: GroupStatus.active,
      memberCount: 2,
      createdAt: now,
      updatedAt: now,
    );
    authVm.activeMembership.value = MembershipModel(
      id: uid,
      groupId: groupId,
      userId: uid,
      displayName: 'Shahria',
      email: 'manager@example.com',
      role: MemberRole.manager,
      status: MembershipStatus.active,
      joinedAt: now,
      updatedAt: now,
    );
    authVm.activeGroupSettings.value = GroupSettingsModel.defaults(
      groupId: groupId,
      managerUid: uid,
    );
    authVm.isInitializing.value = false;

    final messVm = Get.put(MessViewModel(), permanent: true);
    messVm.members.assignAll([
      Member(id: 'mgr-1', name: 'Shahria'),
      Member(id: 'mem-2', name: 'Arefin'),
    ]);
    messVm.selectedMonth.value = '2026-12';
    messVm.mealEntries.assignAll([
      MealEntry(memberId: 'mgr-1', date: '2026-12-15', meals: 2.5),
      MealEntry(memberId: 'mem-2', date: '2026-12-15', meals: 2.0),
    ]);
    messVm.expenses.assignAll([
      Expense(
        id: 'exp-1',
        date: '2026-12-15',
        amount: 900,
        category: 'Groceries',
        memberId: 'mgr-1',
        note: 'Fish & rice',
      ),
    ]);
    messVm.payments.assignAll([
      Payment(
        id: 'pay-1',
        memberId: 'mgr-1',
        month: '2026-12',
        amount: 1000,
        note: 'bKash',
        depositDate: DateTime(2026, 12, 15, 10, 30),
      ),
    ]);

    expect(localeCtrl.languageCode, 'en');
  }

  Widget buildLocalizedHost({
    required Widget home,
    required LocaleController localeController,
    bool dark = false,
    double textScale = 1.0,
  }) {
    return Obx(() {
      final activeLocale = localeController.locale.value;
      final isBangla = activeLocale.languageCode == 'bn';
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        locale: activeLocale,
        fallbackLocale: LocaleController.englishLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: dark
            ? AppTheme.dark(isBangla: isBangla)
            : AppTheme.light(isBangla: isBangla),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: home,
      );
    });
  }

  group('Bangla & English Localization Persistence and Formatting', () {
    test('LocaleController defaults to English and persists Bangla across restarts', () async {
      final first = Get.put(LocaleController());
      expect(first.locale.value, const Locale('en'));
      expect(HiveService.instance.languageCode, 'en');

      await first.setLocale(const Locale('bn'));
      expect(first.locale.value, const Locale('bn'));
      expect(first.isBangla, isTrue);
      expect(HiveService.instance.languageCode, 'bn');

      // Simulate app restart with fresh GetX state
      Get.reset();
      final restarted = Get.put(LocaleController());
      expect(restarted.locale.value, const Locale('bn'));
      expect(restarted.isBangla, isTrue);

      await restarted.setLocale(const Locale('en'));
      expect(HiveService.instance.languageCode, 'en');
    });

    test('Firebase enums, stored category keys, and error codes remain unchanged while presentation translates cleanly', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final bn = lookupAppLocalizations(const Locale('bn'));

      // Underlying database values must never be mutated
      expect(MemberRole.manager.value, 'manager');
      expect(MemberRole.member.value, 'member');
      expect(GroupStatus.active.value, 'active');
      expect(InvitationStatus.active.value, 'active');
      expect(HiveConstants.defaultCategories, const [
        'Groceries',
        'Gas',
        'Utilities',
        'Miscellaneous',
      ]);

      // Presentation labels translate cleanly
      expect(MemberRole.manager.localizedLabel(bn), 'ম্যানেজার');
      expect(MemberRole.member.localizedLabel(bn), 'সদস্য');
      expect(GroupStatus.active.localizedLabel(bn), 'সক্রিয়');
      expect(InvitationStatus.revoked.localizedLabel(bn), 'বাতিল');
      expect(KhataL10nMapper.categoryLabel('Groceries', en), 'Groceries');
      expect(KhataL10nMapper.categoryLabel('Groceries', bn), 'বাজার ও মুদি');
      expect(KhataL10nMapper.categoryLabel('Custom Fish', bn), 'Custom Fish');

      // Auth & role exception codes localize cleanly without changing exception codes
      const authErr = AppAuthException(
        code: 'wrong-password',
        message: 'Incorrect email or password. Please try again.',
      );
      expect(
        KhataL10nMapper.errorMessage(authErr, bn),
        bn.errWrongCredentials,
      );
      const roleErr = RoleAuthorizationException(
        code: 'invitation-expired',
        message: 'This invitation code has expired.',
      );
      expect(
        KhataL10nMapper.errorMessage(roleErr, bn),
        bn.errInvitationExpired,
      );

      // Dates, weekdays, and digits format consistently in Bangla
      expect(
        KhataFormatters.formatMonthKey('2026-12', const Locale('bn'), bn),
        'ডিসেম্বর ২০২৬',
      );
      expect(
        KhataFormatters.formatCurrency(43.48, '৳', const Locale('bn'), fractionDigits: 2),
        '৳৪৩.৪৮',
      );
      expect(
        KhataFormatters.formatWeekdayRibbon(DateTime(2026, 12, 31), const Locale('bn')),
        'বৃহ',
      );
    });
  });

  group('Settings Language Switcher & Full-App Bangla Layout Verification', () {
    testWidgets('Settings language switcher toggles live between English and Bangla and persists', (tester) async {
      await seedSignedInManager();
      final localeCtrl = LocaleController.instance;

      await tester.pumpWidget(
        buildLocalizedHost(
          home: const SettingsScreen(),
          localeController: localeCtrl,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('বাংলা'), findsOneWidget);

      await tester.tap(find.text('বাংলা'));
      await tester.pumpAndSettle();

      expect(localeCtrl.languageCode, 'bn');
      expect(HiveService.instance.languageCode, 'bn');
      expect(find.text('সেটিংস'), findsOneWidget);
      expect(find.text('ভাষা'), findsOneWidget);
      expect(find.text('সাইন আউট'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();

      expect(localeCtrl.languageCode, 'en');
      expect(HiveService.instance.languageCode, 'en');
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('All auth and main screens render cleanly in Bangla across light/dark and 375px/900px without overflow', (tester) async {
      await seedSignedInManager();
      final localeCtrl = LocaleController.instance;
      await localeCtrl.setLocale(const Locale('bn'));

      final screens = <Widget>[
        const LoginScreen(),
        const RegisterScreen(),
        const ForgotPasswordScreen(),
        const MemberOnboardingScreen(),
        const HomeScreen(),
        const DashboardScreen(),
        const MealEntryScreen(),
        const ExpenseScreen(),
        const PaymentScreen(),
        const MenuScreen(),
        const SummaryScreen(),
        const MealHistoryReportScreen(),
        const ContributionHistoryScreen(),
        const MembersScreen(),
        const CategoriesScreen(),
        const InvitationsScreen(),
        const NotesScreen(),
        const SettingsScreen(),
      ];

      final viewports = <(Size, bool, double)>[
        (const Size(375, 812), false, 1.2),
        (const Size(900, 700), true, 1.0),
      ];

      for (final (size, isDark, scale) in viewports) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        for (final screen in screens) {
          await tester.pumpWidget(
            buildLocalizedHost(
              home: screen,
              localeController: localeCtrl,
              dark: isDark,
              textScale: scale,
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 150));

          expect(
            tester.takeException(),
            isNull,
            reason:
                '${screen.runtimeType} threw an exception in Bangla (${isDark ? 'dark' : 'light'} @ ${size.width}x${size.height})',
          );
        }
      }

      // Verify key Bangla strings on Dashboard & Menu render cleanly
      tester.view.physicalSize = const Size(375, 812);
      await tester.pumpWidget(
        buildLocalizedHost(
          home: const HomeScreen(),
          localeController: localeCtrl,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ড্যাশবোর্ড'), findsOneWidget);
      expect(find.text('মিল'), findsOneWidget);
      expect(find.text('খরচ'), findsWidgets);
      expect(find.text('মেনু'), findsOneWidget);
      expect(find.text('ডিসেম্বর ২০২৬'), findsOneWidget);
      expect(find.text('বর্তমান মিল রেট'), findsOneWidget);
      expect(find.text('বাজার ও মুদি'), findsOneWidget);

      addTearDown(tester.view.reset);
    });
  });
}
