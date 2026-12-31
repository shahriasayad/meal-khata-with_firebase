// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'মিল খাতা';

  @override
  String get appTitleUpper => 'মিল খাতা';

  @override
  String get loading => 'লোড হচ্ছে...';

  @override
  String get cancel => 'বাতিল';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get add => 'যোগ করুন';

  @override
  String get edit => 'সম্পাদনা';

  @override
  String get delete => 'মুছুন';

  @override
  String get close => 'বন্ধ';

  @override
  String get ok => 'ঠিক আছে';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get refresh => 'রিফ্রেশ';

  @override
  String get reset => 'রিসেট';

  @override
  String get applyFilters => 'ফিল্টার প্রয়োগ করুন';

  @override
  String get clearFilter => 'ফিল্টার মুছুন';

  @override
  String get clearFilters => 'সব ফিল্টার মুছুন';

  @override
  String get create => 'তৈরি করুন';

  @override
  String get transfer => 'হস্তান্তর';

  @override
  String get approve => 'অনুমোদন';

  @override
  String get reject => 'প্রত্যাখ্যান';

  @override
  String get revoke => 'বাতিল করুন';

  @override
  String get generate => 'তৈরি করুন';

  @override
  String get copyCode => 'কোড কপি করুন';

  @override
  String get reply => 'উত্তর দিন';

  @override
  String replyWithCount(String count) {
    return 'উত্তর ($count)';
  }

  @override
  String get you => 'আপনি';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';

  @override
  String get all => 'সব';

  @override
  String get due => 'বাকি';

  @override
  String get advance => 'অগ্রিম';

  @override
  String get settled => 'পরিশোধিত';

  @override
  String dueWithAmount(String currency, String amount) {
    return 'বাকি $currency$amount';
  }

  @override
  String advanceWithAmount(String currency, String amount) {
    return 'অগ্রিম $currency$amount';
  }

  @override
  String get roleManager => 'ম্যানেজার';

  @override
  String get roleMember => 'সদস্য';

  @override
  String get signedInUser => 'লগইনকৃত ব্যবহারকারী';

  @override
  String get formerMember => 'প্রাক্তন সদস্য';

  @override
  String get messMember => 'মেস সদস্য';

  @override
  String get messGroupDefaultName => 'মেস গ্রুপ';

  @override
  String get mealKhataWorkspace => 'মিল খাতা ওয়ার্কস্পেস';

  @override
  String get statusActive => 'সক্রিয়';

  @override
  String get statusInactive => 'নিষ্ক্রিয়';

  @override
  String get statusArchived => 'সংরক্ষিত';

  @override
  String get statusPending => 'অপেক্ষমাণ';

  @override
  String get statusRedeemed => 'ব্যবহৃত';

  @override
  String get statusExpired => 'মেয়াদোত্তীর্ণ';

  @override
  String get statusRevoked => 'বাতিল';

  @override
  String get categoryGroceries => 'বাজার ও মুদি';

  @override
  String get categoryGas => 'গ্যাস';

  @override
  String get categoryUtilities => 'ইউটিলিটি ও বিল';

  @override
  String get categoryMiscellaneous => 'বিবিধ';

  @override
  String get previousMonthTooltip => 'আগের মাস';

  @override
  String get nextMonthTooltip => 'পরের মাস';

  @override
  String get invalidMonth => 'অবৈধ মাস';

  @override
  String get navDashboard => 'ড্যাশবোর্ড';

  @override
  String get navMeals => 'মিল';

  @override
  String get navExpenses => 'খরচ';

  @override
  String get navMenu => 'মেনু';

  @override
  String get languageTitle => 'ভাষা';

  @override
  String get languageSubtitle => 'আপনার পছন্দের ভাষা নির্বাচন করুন';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageEnglishSubtitle => 'ইংরেজি (ডিফল্ট)';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get languageBanglaSubtitle => 'বাংলা';

  @override
  String get languageChangedEnglish => 'Language switched to English.';

  @override
  String get languageChangedBangla => 'ভাষা বাংলায় পরিবর্তন করা হয়েছে।';

  @override
  String get welcomeTitle => 'মিল খাতায় স্বাগতম';

  @override
  String get welcomeSubtitle =>
      'আপনার মেসের মিল ও খরচ সহজে পরিচালনা করতে সাইন ইন করুন';

  @override
  String get emailLabel => 'ইমেইল';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'পাসওয়ার্ড';

  @override
  String get confirmPasswordLabel => 'পাসওয়ার্ড নিশ্চিত করুন';

  @override
  String get fullNameLabel => 'পূর্ণ নাম';

  @override
  String get showPasswordTooltip => 'পাসওয়ার্ড দেখুন';

  @override
  String get hidePasswordTooltip => 'পাসওয়ার্ড লুকান';

  @override
  String get forgotPasswordQuestion => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get signOut => 'সাইন আউট';

  @override
  String get dontHaveAccount => 'অ্যাকাউন্ট নেই?';

  @override
  String get alreadyHaveAccount => 'ইতিমধ্যে অ্যাকাউন্ট আছে?';

  @override
  String get createAccount => 'অ্যাকাউন্ট তৈরি করুন';

  @override
  String get createManagerAccount => 'ম্যানেজার অ্যাকাউন্ট তৈরি করুন';

  @override
  String get createMessGroup => 'মেস গ্রুপ তৈরি করুন';

  @override
  String get joinMealKhata => 'মিল খাতায় যোগ দিন';

  @override
  String get registerManagerSubtitle =>
      'নতুন মেস গ্রুপ তৈরি করতে ম্যানেজার হিসেবে নিবন্ধন করুন';

  @override
  String get registerMemberSubtitle =>
      'গ্রুপের আমন্ত্রণ কোড দিয়ে সদস্য হিসেবে নিবন্ধন করুন';

  @override
  String get messGroupNameLabel => 'মেস গ্রুপের নাম';

  @override
  String get messGroupNameHint => 'যেমন: নর্থ মেস';

  @override
  String get invitationCodeLabel => 'আমন্ত্রণ কোড';

  @override
  String get invitationCodeHint => '৪ সংখ্যার কোড (যেমন: 1234)';

  @override
  String get resetPasswordTitle => 'পাসওয়ার্ড রিসেট';

  @override
  String get forgotPasswordTitle => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get forgotPasswordSubtitle =>
      'আপনার ইমেইল ঠিকানা দিন, আমরা পাসওয়ার্ড রিসেট লিংক পাঠাব।';

  @override
  String get sendResetLink => 'রিসেট লিংক পাঠান';

  @override
  String get backToSignIn => 'সাইন ইন পেজে ফিরে যান';

  @override
  String get groupAccessTitle => 'গ্রুপ অ্যাক্সেস';

  @override
  String get awaitingApprovalTitle => 'ম্যানেজারের অনুমোদনের অপেক্ষায়';

  @override
  String get awaitingApprovalSubtitle =>
      'আপনার আমন্ত্রণ কোড গৃহীত হয়েছে এবং সদস্যপদের অনুরোধ ম্যানেজারের অনুমোদনের অপেক্ষায় রয়েছে।';

  @override
  String get pendingApprovalBadge => 'অনুমোদনের অপেক্ষায়';

  @override
  String get joinMessGroupTitle => 'মেস গ্রুপে যোগ দিন';

  @override
  String get joinMessGroupSubtitle =>
      'গ্রুপে যোগ দিতে আপনার মেস ম্যানেজারের দেওয়া ৪ সংখ্যার আমন্ত্রণ কোড লিখুন।';

  @override
  String get checkApprovalStatus => 'অনুমোদনের অবস্থা দেখুন';

  @override
  String get joinGroup => 'গ্রুপে যোগ দিন';

  @override
  String get validationNameRequired => 'অনুগ্রহ করে আপনার পূর্ণ নাম লিখুন।';

  @override
  String get validationNameMinLength => 'নাম কমপক্ষে ২ অক্ষরের হতে হবে।';

  @override
  String get validationEmailRequired => 'অনুগ্রহ করে আপনার ইমেইল ঠিকানা লিখুন।';

  @override
  String get validationEmailInvalid =>
      'অনুগ্রহ করে একটি সঠিক ইমেইল ঠিকানা লিখুন।';

  @override
  String get validationLoginPasswordRequired =>
      'অনুগ্রহ করে আপনার পাসওয়ার্ড লিখুন।';

  @override
  String get validationPasswordRequired => 'অনুগ্রহ করে একটি পাসওয়ার্ড লিখুন।';

  @override
  String get validationPasswordMinLength =>
      'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';

  @override
  String get validationConfirmPasswordRequired =>
      'অনুগ্রহ করে পাসওয়ার্ড পুনরায় লিখুন।';

  @override
  String get validationPasswordsDoNotMatch => 'পাসওয়ার্ড দুটি মেলেনি।';

  @override
  String get validationInviteCodeRequired =>
      'অনুগ্রহ করে একটি সঠিক আমন্ত্রণ কোড লিখুন।';

  @override
  String get validationInviteCodeFormat => 'সঠিক ৪ সংখ্যার আমন্ত্রণ কোড লিখুন।';

  @override
  String get validationGroupNameRequired => 'মেস গ্রুপের নাম আবশ্যক।';

  @override
  String get validationGroupNameMinLength =>
      'মেস গ্রুপের নাম কমপক্ষে ২ অক্ষরের হতে হবে।';

  @override
  String get validationCompleteRequiredFields =>
      'অনুগ্রহ করে সব আবশ্যক তথ্য পূরণ করুন।';

  @override
  String get validationCheckSignInDetails =>
      'অনুগ্রহ করে সাইন ইন তথ্য যাচাই করুন।';

  @override
  String get validationValidAmount => 'সঠিক পরিমাণ লিখুন';

  @override
  String get validationSelectCategory => 'একটি ক্যাটাগরি নির্বাচন করুন।';

  @override
  String get validationAddMembersFirst => 'প্রথমে সদস্য যোগ করুন।';

  @override
  String get validationAddMembersInMenuFirst =>
      'অনুগ্রহ করে প্রথমে মেনু থেকে সদস্য যোগ করুন।';

  @override
  String get validationSelectMember => 'একজন সদস্য নির্বাচন করুন।';

  @override
  String get validationEnterMemberName => 'অনুগ্রহ করে সদস্যের নাম লিখুন।';

  @override
  String get validationEnterCategoryName => 'অনুগ্রহ করে ক্যাটাগরির নাম লিখুন।';

  @override
  String get validationEnterHeadlineOrMessage =>
      'অনুগ্রহ করে শিরোনাম বা বিবরণ লিখুন।';

  @override
  String get validationWriteReplyFirst =>
      'অনুগ্রহ করে প্রথমে একটি উত্তর লিখুন।';

  @override
  String get msgSignedInSuccess => 'সফলভাবে সাইন ইন হয়েছে।';

  @override
  String get msgSignedOutSuccess => 'সফলভাবে সাইন আউট হয়েছে।';

  @override
  String get msgSignOutFailed =>
      'এই মুহূর্তে সাইন আউট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get msgSigningOut => 'সাইন আউট হচ্ছে...';

  @override
  String get msgManagerAccountCreated =>
      'ম্যানেজার অ্যাকাউন্ট ও মেস গ্রুপ তৈরি হয়েছে।';

  @override
  String get msgAccountCreatedPending =>
      'অ্যাকাউন্ট তৈরি হয়েছে। ম্যানেজারের অনুমোদনের অপেক্ষায়।';

  @override
  String get msgAccountCreatedSuccess => 'অ্যাকাউন্ট সফলভাবে তৈরি হয়েছে।';

  @override
  String get msgCreateAccountFailed =>
      'অ্যাকাউন্ট তৈরি করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String msgPasswordResetSent(String email) {
    return '$email ঠিকানায় পাসওয়ার্ড রিসেট নির্দেশনা পাঠানো হয়েছে।';
  }

  @override
  String get msgPasswordResetFailed =>
      'পাসওয়ার্ড রিসেট ইমেইল পাঠানো যায়নি। আবার চেষ্টা করুন।';

  @override
  String get msgInviteRedeemedPending =>
      'আমন্ত্রণ কোড গৃহীত হয়েছে। ম্যানেজারের অনুমোদনের অপেক্ষায়।';

  @override
  String get msgJoinedGroupSuccess => 'সফলভাবে মেস গ্রুপে যোগ দিয়েছেন।';

  @override
  String get msgRedeemInviteFailed =>
      'আমন্ত্রণ কোড ব্যবহার করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get msgMembershipApproved => 'সদস্যপদ অনুমোদিত হয়েছে!';

  @override
  String get msgStillAwaitingApproval =>
      'এখনও ম্যানেজারের অনুমোদনের অপেক্ষায় রয়েছে।';

  @override
  String get msgMembershipNotApproved => 'সদস্যপদের অনুরোধ অনুমোদিত হয়নি।';

  @override
  String get monthlySummaryTooltip => 'মাসিক সারসংক্ষেপ';

  @override
  String get currentMealRate => 'বর্তমান মিল রেট';

  @override
  String get perMeal => '/ মিল';

  @override
  String get shortfall => 'ঘাটতি';

  @override
  String get surplus => 'উদ্বৃত্ত';

  @override
  String get balanced => 'সমান';

  @override
  String collectedAmount(String currency, String amount) {
    return 'মোট জমা $currency$amount';
  }

  @override
  String spentAmount(String currency, String amount) {
    return 'মোট খরচ $currency$amount';
  }

  @override
  String get totalMeals => 'মোট মিল';

  @override
  String get totalPaid => 'মোট জমা';

  @override
  String get messFund => 'মেস ফান্ড';

  @override
  String get spending => 'খরচ';

  @override
  String get noBillsLoggedThisMonth => 'এই মাসে এখনও কোনো খরচ লেখা হয়নি।';

  @override
  String mealsCountLabel(String count) {
    return '$count মিল';
  }

  @override
  String get logDailySheet => 'দৈনিক মিল লিখুন';

  @override
  String get deposits => 'জমা';

  @override
  String dueCountLabel(String count) {
    return '$count জনের বাকি';
  }

  @override
  String get allClear => 'সব পরিশোধিত';

  @override
  String get collectAndTrack => 'জমা সংগ্রহ ও হিসাব';

  @override
  String get monthlySettlementEyebrow => 'মাসিক হিসাব';

  @override
  String get memberBreakdownTitle => 'সদস্যদের হিসাব';

  @override
  String membersCount(int count) {
    return '$count জন সদস্য';
  }

  @override
  String membersCountFormatted(String count) {
    return '$count জন সদস্য';
  }

  @override
  String memberCountSingle(String count) {
    return '$count জন সদস্য';
  }

  @override
  String get noMembersYet => 'এখনও কোনো সদস্য নেই';

  @override
  String get noMembersDashboardMessage =>
      'মিল ও ব্যালেন্স হিসাব শুরু করতে মেনু থেকে সদস্য যোগ করুন।';

  @override
  String get noMembersMatchFilter => 'এই ফিল্টারে কোনো সদস্য পাওয়া যায়নি।';

  @override
  String memberBreakdownSubtitle(
    String meals,
    String currency,
    String cost,
    String paid,
  ) {
    return '$meals মিল · খরচ $currency$cost · জমা $currency$paid';
  }

  @override
  String get paymentCoverage => 'জমা পরিশোধের হার';

  @override
  String get mealCost => 'মিল খরচ';

  @override
  String get summary => 'সারসংক্ষেপ';

  @override
  String get collectDue => 'বাকি সংগ্রহ';

  @override
  String get recordDeposit => 'জমা লিখুন';

  @override
  String get payments => 'জমা ও পেমেন্ট';

  @override
  String get mealEntryTitle => 'মিল এন্ট্রি';

  @override
  String get pickDateTooltip => 'তারিখ নির্বাচন করুন';

  @override
  String get allPlusOne => 'সবাই +১';

  @override
  String get copyPrev => 'আগের দিন';

  @override
  String get noMembersMealsMessage =>
      'দৈনিক মিল লেখার আগে মেনু থেকে সদস্য যোগ করুন।';

  @override
  String monthMealsMeta(String meals) {
    return 'এই মাস: $meals মিল';
  }

  @override
  String decreaseMealsTooltip(String name) {
    return '$name-এর মিল কমান';
  }

  @override
  String increaseMealsTooltip(String name) {
    return '$name-এর মিল বাড়ান';
  }

  @override
  String get zeroMeals => '০ মিল';

  @override
  String estCostAndActiveDiners(
    String currency,
    String cost,
    String active,
    String total,
  ) {
    return 'আনুমানিক $currency$cost · $active/$total সক্রিয়';
  }

  @override
  String activeDinersMeta(String active, String total) {
    return '$active/$total জন মিল খাচ্ছেন';
  }

  @override
  String get saveMeals => 'মিল সংরক্ষণ';

  @override
  String get savingMeals => 'মিল সংরক্ষণ হচ্ছে...';

  @override
  String mealsSavedForDate(String date) {
    return '$date তারিখের মিল সংরক্ষিত হয়েছে।';
  }

  @override
  String get noMealChangesToSave => 'সংরক্ষণ করার মতো কোনো পরিবর্তন নেই।';

  @override
  String get unableToSaveMeals =>
      'মিল সংরক্ষণ করা যায়নি। ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get noPrevDayMealsFound => 'আগের দিনের কোনো মিল রেকর্ড পাওয়া যায়নি।';

  @override
  String get copiedPrevDayMeals => 'আগের দিনের মিল কপি করা হয়েছে।';

  @override
  String get cashflowTitle => 'আয়-ব্যয়';

  @override
  String shortfallWithAmount(String currency, String amount) {
    return 'ঘাটতি $currency$amount';
  }

  @override
  String netSurplusWithAmount(String currency, String amount) {
    return 'মোট উদ্বৃত্ত $currency$amount';
  }

  @override
  String billCountSingle(String count) {
    return '$countটি বিল';
  }

  @override
  String billCountPlural(String count) {
    return '$countটি বিল';
  }

  @override
  String percentFunded(String percent) {
    return '$percent% জমা হয়েছে';
  }

  @override
  String get allCategories => 'সব ক্যাটাগরি';

  @override
  String noCategoryExpensesTitle(String category) {
    return '\"$category\" খাতে কোনো খরচ নেই';
  }

  @override
  String get noCategoryExpensesMessage =>
      'নির্বাচিত ক্যাটাগরিতে কোনো খরচ পাওয়া যায়নি।';

  @override
  String get noExpensesThisMonthTitle => 'এই মাসে কোনো খরচ নেই';

  @override
  String get noExpensesThisMonthMessage =>
      'এই মাসের বাজার ও রান্নাঘরের খরচ এখানে দেখা যাবে।';

  @override
  String todayDateHeading(String date) {
    return 'আজ · $date';
  }

  @override
  String yesterdayDateHeading(String date) {
    return 'গতকাল · $date';
  }

  @override
  String shoppedBy(String name) {
    return 'বাজার করেছেন: $name';
  }

  @override
  String get monthTotal => 'মাসের মোট খরচ';

  @override
  String get deleteExpenseTitle => 'খরচ মুছবেন?';

  @override
  String deleteExpenseMessage(String category, String currency, String amount) {
    return 'এই মাস থেকে \"$category\" ($currency$amount) মুছে ফেলবেন?';
  }

  @override
  String get editExpenseTooltip => 'খরচ সম্পাদনা';

  @override
  String get deleteExpenseTooltip => 'খরচ মুছুন';

  @override
  String get logExpenseTitle => 'খরচ লিখুন';

  @override
  String get editExpenseTitle => 'খরচ সম্পাদনা';

  @override
  String get expenseSheetSubtitle => 'বাজার বা রান্নাঘরের খরচ যুক্ত করুন।';

  @override
  String amountWithCurrency(String currency) {
    return 'পরিমাণ ($currency)';
  }

  @override
  String get dateLabelUpper => 'তারিখ';

  @override
  String get categoryLabelUpper => 'ক্যাটাগরি';

  @override
  String get shopperMemberLabelUpper => 'বাজারকারী / সদস্য';

  @override
  String get memberLabel => 'সদস্য';

  @override
  String get noteOptionalLabel => 'নোট (ঐচ্ছিক)';

  @override
  String get expenseNoteHint => 'যেমন: মাছ, চাল ও সবজি';

  @override
  String get saveExpense => 'খরচ সংরক্ষণ';

  @override
  String get updateExpense => 'খরচ আপডেট';

  @override
  String get updatingExpense => 'খরচ আপডেট হচ্ছে...';

  @override
  String get savingExpense => 'খরচ সংরক্ষণ হচ্ছে...';

  @override
  String get expenseUpdated => 'খরচ আপডেট হয়েছে।';

  @override
  String get expenseAdded => 'খরচ যোগ হয়েছে।';

  @override
  String expenseAddedToMonth(String month) {
    return '$month মাসে খরচ যোগ হয়েছে।';
  }

  @override
  String get unableToSaveExpense =>
      'খরচ সংরক্ষণ করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get deletingExpense => 'খরচ মুছে ফেলা হচ্ছে...';

  @override
  String get expenseDeleted => 'খরচ মুছে ফেলা হয়েছে।';

  @override
  String get unableToDeleteExpense =>
      'খরচ মুছে ফেলা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get allMembers => 'সব সদস্য';

  @override
  String get noMembersDepositsMessage =>
      'জমা লেখার আগে মেনু থেকে সদস্য যোগ করুন।';

  @override
  String get allClearHereTitle => 'সব পরিষ্কার';

  @override
  String get noMembersMatchDepositFilter => 'এই জমার ফিল্টারে কোনো সদস্য নেই।';

  @override
  String get collected => 'মোট জমা';

  @override
  String get addDeposit => 'জমা যোগ করুন';

  @override
  String get addPayment => 'পেমেন্ট যোগ করুন';

  @override
  String paymentsMonthTitle(String month) {
    return 'পেমেন্ট — $month';
  }

  @override
  String get noMembersPaymentsMessage =>
      'পেমেন্ট লেখার আগে মেনু থেকে সদস্য যোগ করুন।';

  @override
  String get expensesLabel => 'খরচ';

  @override
  String get paidLabel => 'জমা';

  @override
  String get netDueLabel => 'মোট বাকি';

  @override
  String paidOfEntriesSingle(
    String currency,
    String paid,
    String cost,
    String count,
  ) {
    return 'জমা $currency$paid / $currency$cost · $countটি এন্ট্রি';
  }

  @override
  String paidOfEntriesPlural(
    String currency,
    String paid,
    String cost,
    String count,
  ) {
    return 'জমা $currency$paid / $currency$cost · $countটি এন্ট্রি';
  }

  @override
  String get quickCollect => '+ জমা নিন';

  @override
  String get noDepositsForMonth => 'এই মাসে কোনো জমা রেকর্ড করা হয়নি।';

  @override
  String get editPaymentTooltip => 'পেমেন্ট সম্পাদনা';

  @override
  String get deletePaymentTooltip => 'পেমেন্ট মুছুন';

  @override
  String get deletePaymentTitle => 'পেমেন্ট মুছবেন?';

  @override
  String deletePaymentMessage(String currency, String amount) {
    return '$currency$amount টাকার এই পেমেন্টটি মুছে ফেলবেন?';
  }

  @override
  String get editDepositTitle => 'জমা সম্পাদনা';

  @override
  String get depositSheetSubtitle =>
      'চলতি মাসের সদস্য ব্যালেন্সে জমা যুক্ত করুন।';

  @override
  String get memberLabelUpper => 'সদস্য';

  @override
  String fillDueLabel(String currency, String amount) {
    return 'বাকি পূরণ $currency$amount';
  }

  @override
  String get depositNoteHint => 'যেমন: বিকাশ বা নগদ';

  @override
  String get saveDeposit => 'জমা সংরক্ষণ';

  @override
  String get updateDeposit => 'জমা আপডেট';

  @override
  String get savingPayment => 'পেমেন্ট সংরক্ষণ হচ্ছে...';

  @override
  String get paymentRecorded => 'পেমেন্ট সংরক্ষিত হয়েছে।';

  @override
  String get unableToSavePayment =>
      'পেমেন্ট সংরক্ষণ করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get updatingPayment => 'পেমেন্ট আপডেট হচ্ছে...';

  @override
  String get paymentUpdated => 'পেমেন্ট আপডেট হয়েছে।';

  @override
  String get unableToUpdatePayment =>
      'পেমেন্ট আপডেট করা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get deletingPayment => 'পেমেন্ট মুছে ফেলা হচ্ছে...';

  @override
  String get paymentDeleted => 'পেমেন্ট মুছে ফেলা হয়েছে।';

  @override
  String get unableToDeletePayment =>
      'পেমেন্ট মুছে ফেলা যায়নি। সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get reportsAndAuditsEyebrow => 'রিপোর্ট ও অডিট';

  @override
  String get statementsTitle => 'বিবরণী';

  @override
  String get pdfBalanceSubtitle => 'পিডিএফ হিসাব';

  @override
  String get mealHistoryTitle => 'মিল ইতিহাস';

  @override
  String get dailyMatrixSubtitle => 'দৈনিক তালিকা';

  @override
  String get contributionsTitle => 'জমার ইতিহাস';

  @override
  String get depositLogSubtitle => 'জমা বিবরণী';

  @override
  String get workspaceEyebrow => 'ওয়ার্কস্পেস';

  @override
  String get groupSetupTitle => 'গ্রুপ পরিচালনা';

  @override
  String get membersTitle => 'সদস্যবৃন্দ';

  @override
  String get membersDirectorySubtitle => 'সদস্য তালিকা ও ক্রম';

  @override
  String get categoriesTitle => 'ক্যাটাগরি';

  @override
  String get categoriesDirectorySubtitle => 'বাজার ও খরচের খাত';

  @override
  String get invitationsTitle => 'আমন্ত্রণ';

  @override
  String get invitationsDirectorySubtitle => 'যোগদান কোড ও অনুরোধ';

  @override
  String get preferencesEyebrow => 'পছন্দসমূহ';

  @override
  String get toolsAndAccountTitle => 'টুলস ও অ্যাকাউন্ট';

  @override
  String get noticeBoardTitle => 'নোটিশ বোর্ড';

  @override
  String get noticeBoardSubtitle => 'ঘোষণা ও মন্তব্য';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsSubtitle => 'অ্যাকাউন্ট, গ্রুপ ও ভাষা';

  @override
  String summaryMonthTitle(String month) {
    return 'সারসংক্ষেপ — $month';
  }

  @override
  String get exportPdfTooltip => 'পিডিএফ এক্সপোর্ট';

  @override
  String get sharePdfTooltip => 'পিডিএফ শেয়ার';

  @override
  String get noDataYetTitle => 'এখনও কোনো তথ্য নেই';

  @override
  String get noDataSummaryMessage =>
      'মাসিক সারসংক্ষেপ তৈরি করতে সদস্য, মিল এবং খরচ যোগ করুন।';

  @override
  String get pdfButtonLabel => 'পিডিএফ';

  @override
  String get mealRateExact => 'মিল রেট (সঠিক)';

  @override
  String get totalExpenses => 'মোট খরচ';

  @override
  String get settlementSheetEyebrow => 'হিসাব বিবরণী';

  @override
  String get perMemberSummaryTitle => 'সদস্যভিত্তিক সারসংক্ষেপ';

  @override
  String get outflowShareEyebrow => 'খরচের অংশ';

  @override
  String get expenseByCategoryTitle => 'ক্যাটাগরি অনুযায়ী খরচ';

  @override
  String get bazaarContributionsEyebrow => 'বাজার অবদান';

  @override
  String get shoppingExpensesPerMemberTitle => 'সদস্যভিত্তিক বাজার খরচ';

  @override
  String get mealsLabel => 'মিল';

  @override
  String get mealRateLabel => 'মিল রেট';

  @override
  String get remainingBalanceLabel => 'অবশিষ্ট ব্যালেন্স';

  @override
  String get noMealRecordsTitle => 'কোনো মিল রেকর্ড নেই';

  @override
  String get noMealRecordsMessage => 'এই মাসের কোনো মিল রেকর্ড পাওয়া যায়নি।';

  @override
  String get dateColumnHeader => 'তারিখ';

  @override
  String get dailyTotalColumnHeader => 'দৈনিক মোট';

  @override
  String get mealRateColumnHeader => 'মিল রেট';

  @override
  String get mealCostColumnHeader => 'মিল খরচ';

  @override
  String get avgMealRate => 'গড় মিল রেট';

  @override
  String get activeDays => 'সক্রিয় দিন';

  @override
  String unableToLoadMealHistory(String month) {
    return '$month-এর মিল ইতিহাস লোড করা যায়নি।';
  }

  @override
  String get contributionHistoryTitle => 'জমার ইতিহাস';

  @override
  String get filterContributionsTooltip => 'জমা ফিল্টার করুন';

  @override
  String get totalContribution => 'মোট জমা';

  @override
  String recordedDepositsSingle(String count) {
    return '$countটি জমা রেকর্ড';
  }

  @override
  String recordedDepositsPlural(String count) {
    return '$countটি জমা রেকর্ড';
  }

  @override
  String get allHistory => 'সব ইতিহাস';

  @override
  String get noMatchingContributionsTitle => 'কোনো মিল পাওয়া যায়নি';

  @override
  String get noContributionsYetTitle => 'এখনও কোনো জমা নেই';

  @override
  String get noMatchingContributionsMessage =>
      'সক্রিয় ফিল্টার পরিবর্তন বা মুছে আবার চেষ্টা করুন।';

  @override
  String get noContributionsYetMessage =>
      'সদস্যদের জমার রেকর্ড এখানে দেখা যাবে।';

  @override
  String get loadOlderContributions => 'আরও পুরোনো জমা লোড করুন';

  @override
  String get filterContributionsTitle => 'জমা ফিল্টার করুন';

  @override
  String get filterContributionsSubtitle =>
      'সদস্য, মাস, বছর বা তারিখ অনুযায়ী জমা খুঁজুন।';

  @override
  String get monthLabel => 'মাস';

  @override
  String get allMonths => 'সব মাস';

  @override
  String get yearLabel => 'বছর';

  @override
  String get allYears => 'সব বছর';

  @override
  String get selectDateRange => 'তারিখের পরিসীমা নির্বাচন';

  @override
  String get unableToLoadContributions => 'জমার ইতিহাস লোড করা যায়নি।';

  @override
  String get unableToLoadOlderContributions => 'পুরোনো জমা লোড করা যায়নি।';

  @override
  String get invitationsAndApprovalsTitle => 'আমন্ত্রণ ও অনুমোদন';

  @override
  String activeCountBadge(String count) {
    return '$count সক্রিয়';
  }

  @override
  String get dragHandleHint => 'টেনে সদস্যদের ক্রম পরিবর্তন করুন';

  @override
  String get noMembersRosterMessage =>
      'দৈনিক মিল ও ব্যালেন্স হিসাব করতে সদস্য যোগ করুন।';

  @override
  String get addMember => 'সদস্য যোগ করুন';

  @override
  String get editMember => 'সদস্য সম্পাদনা';

  @override
  String get deleteMemberTitle => 'সদস্য মুছবেন?';

  @override
  String deleteMemberFirestoreMessage(String name) {
    return 'সক্রিয় তালিকা থেকে \"$name\"-কে সরিয়ে ফেলবেন? ঐতিহাসিক নির্ভুলতার জন্য পূর্বের মিল, জমা ও খরচের রেকর্ড সংরক্ষিত থাকবে।';
  }

  @override
  String deleteMemberLocalMessage(String name) {
    return '\"$name\"-কে মুছে ফেলবেন? এই সদস্যের সব মিল ও জমার রেকর্ডও মুছে যাবে।';
  }

  @override
  String editNamedTooltip(String name) {
    return '$name সম্পাদনা';
  }

  @override
  String deleteNamedTooltip(String name) {
    return '$name মুছুন';
  }

  @override
  String get nameLabel => 'নাম';

  @override
  String get memberFullNameHint => 'সদস্যের পূর্ণ নাম';

  @override
  String get memberAdded => 'সদস্য যোগ হয়েছে।';

  @override
  String get unableToAddMember => 'এই মুহূর্তে সদস্য যোগ করা যায়নি।';

  @override
  String get memberUpdated => 'সদস্য আপডেট হয়েছে।';

  @override
  String get unableToUpdateMember => 'এই মুহূর্তে সদস্য আপডেট করা যায়নি।';

  @override
  String get transferBeforeRemovingManager =>
      'ম্যানেজারকে সরানোর আগে ম্যানেজারের দায়িত্ব হস্তান্তর করুন।';

  @override
  String get memberRemoved => 'সদস্য সরানো হয়েছে।';

  @override
  String get unableToRemoveMember => 'এই মুহূর্তে সদস্য সরানো যায়নি।';

  @override
  String get unableToSaveMemberOrder =>
      'সদস্যদের নতুন ক্রম সংরক্ষণ করা যায়নি।';

  @override
  String categoriesCountSubtitle(String count) {
    return 'বাজার ও রান্নাঘরের খরচের জন্য $countটি ক্যাটাগরি।';
  }

  @override
  String get noCategoriesYetTitle => 'এখনও কোনো ক্যাটাগরি নেই';

  @override
  String get noCategoriesYetMessage =>
      'খরচ সাজিয়ে রাখতে বাজার, গ্যাস বা চালের মতো ক্যাটাগরি তৈরি করুন।';

  @override
  String get deleteCategoryTitle => 'ক্যাটাগরি মুছবেন?';

  @override
  String deleteCategoryMessage(String name) {
    return 'খরচের ক্যাটাগরি থেকে \"$name\" মুছে ফেলবেন?';
  }

  @override
  String get addCategory => 'ক্যাটাগরি যোগ করুন';

  @override
  String get categoryNameLabel => 'ক্যাটাগরির নাম';

  @override
  String get categoryNameHint => 'যেমন: দৈনিক বাজার';

  @override
  String get categoryAdded => 'ক্যাটাগরি যোগ হয়েছে।';

  @override
  String get unableToAddCategory => 'এই মুহূর্তে ক্যাটাগরি যোগ করা যায়নি।';

  @override
  String get categoryRemoved => 'ক্যাটাগরি মুছে ফেলা হয়েছে।';

  @override
  String get unableToRemoveCategory =>
      'এই মুহূর্তে ক্যাটাগরি মুছে ফেলা যায়নি।';

  @override
  String get managerAccessRequiredTitle => 'ম্যানেজার অ্যাক্সেস প্রয়োজন';

  @override
  String get managerAccessRequiredMessage =>
      'শুধুমাত্র ম্যানেজাররা আমন্ত্রণ ও অনুমোদন পরিচালনা করতে পারবেন।';

  @override
  String get pendingApprovalsTitle => 'অপেক্ষমাণ অনুমোদন';

  @override
  String waitingCountSubtitle(String count) {
    return '$countটি অপেক্ষমাণ';
  }

  @override
  String get noPendingRequests => 'কোনো অপেক্ষমাণ সদস্যপদের অনুরোধ নেই।';

  @override
  String get invitationCodesTitle => 'আমন্ত্রণ কোড';

  @override
  String totalCountSubtitle(String count) {
    return 'মোট $countটি';
  }

  @override
  String get noInvitationsYetTitle => 'এখনও কোনো আমন্ত্রণ নেই';

  @override
  String get noInvitationsYetMessage =>
      'গ্রুপে নতুন সদস্য আমন্ত্রণ জানাতে নিচে ৪ সংখ্যার কোড তৈরি করুন।';

  @override
  String get loadOlderInvitations => 'পুরোনো আমন্ত্রণ লোড করুন';

  @override
  String get newInvite => 'নতুন আমন্ত্রণ';

  @override
  String get invitationCodeReadyTitle => 'আমন্ত্রণ কোড প্রস্তুত';

  @override
  String get invitationCodeReadyMessage =>
      'মেস গ্রুপে যোগ দিতে সদস্যদের সাথে এই ৪ সংখ্যার কোডটি শেয়ার করুন। বাতিল না করা পর্যন্ত এটি সক্রিয় থাকবে।';

  @override
  String get invitationActiveUntilRevoked =>
      'বাতিল বা পরিবর্তন না করা পর্যন্ত সক্রিয় থাকবে।';

  @override
  String get approvalRequired => 'অনুমোদন প্রয়োজন';

  @override
  String get directJoin => 'সরাসরি যোগদান';

  @override
  String restrictedToEmail(String email) {
    return 'নির্দিষ্ট ইমেইল: $email';
  }

  @override
  String redeemedByUser(String user) {
    return 'ব্যবহার করেছেন: $user';
  }

  @override
  String get generateInviteDialogTitle => 'আমন্ত্রণ কোড তৈরি করুন';

  @override
  String get restrictToEmailOptional =>
      'নির্দিষ্ট ইমেইলে সীমাবদ্ধ করুন (ঐচ্ছিক)';

  @override
  String get inviteeEmailHint => 'member@example.com';

  @override
  String get requireManagerApproval => 'ম্যানেজারের অনুমোদন প্রয়োজন';

  @override
  String get requireManagerApprovalSubtitle =>
      'অনুমোদন না হওয়া পর্যন্ত নতুন সদস্য অপেক্ষমাণ থাকবেন।';

  @override
  String get unableToLoadInvitations => 'এই মুহূর্তে আমন্ত্রণ লোড করা যায়নি।';

  @override
  String get unableToLoadOlderInvitations => 'পুরোনো আমন্ত্রণ লোড করা যায়নি।';

  @override
  String get generatingInvitation => 'আমন্ত্রণ তৈরি হচ্ছে...';

  @override
  String get invitationCodeGenerated => 'আমন্ত্রণ কোড তৈরি হয়েছে।';

  @override
  String get unableToGenerateInvitation => 'আমন্ত্রণ তৈরি করা যায়নি।';

  @override
  String get invitationCodeCopied => 'আমন্ত্রণ কোড কপি করা হয়েছে।';

  @override
  String get revokingInvitation => 'আমন্ত্রণ বাতিল হচ্ছে...';

  @override
  String get invitationRevoked => 'আমন্ত্রণ বাতিল হয়েছে।';

  @override
  String get unableToRevokeInvitation => 'আমন্ত্রণ বাতিল করা যায়নি।';

  @override
  String get approvingMember => 'সদস্য অনুমোদন হচ্ছে...';

  @override
  String get memberApproved => 'সদস্য অনুমোদিত হয়েছে।';

  @override
  String get unableToApproveMember => 'সদস্য অনুমোদন করা যায়নি।';

  @override
  String get rejectingRequest => 'অনুরোধ প্রত্যাখ্যান হচ্ছে...';

  @override
  String get requestRejected => 'সদস্যপদের অনুরোধ প্রত্যাখ্যান করা হয়েছে।';

  @override
  String get unableToRejectRequest => 'অনুরোধ প্রত্যাখ্যান করা যায়নি।';

  @override
  String get refreshAnnouncementsTooltip => 'ঘোষণা রিফ্রেশ করুন';

  @override
  String get noAnnouncementsYetTitle => 'এখনও কোনো ঘোষণা নেই';

  @override
  String get noAnnouncementsYetMessage =>
      'মেসের জরুরি আপডেট, বাজারের নোটিশ বা নিয়মকানুন এখানে পোস্ট করুন।';

  @override
  String get loadOlderAnnouncements => 'পুরোনো ঘোষণা লোড করুন';

  @override
  String get postAnnouncement => 'ঘোষণা পোস্ট করুন';

  @override
  String get editAnnouncement => 'ঘোষণা সম্পাদনা';

  @override
  String get saveChanges => 'পরিবর্তন সংরক্ষণ';

  @override
  String get announcementSheetSubtitle =>
      'আপনার মেস গ্রুপের সবাই এটি দেখতে পাবেন।';

  @override
  String get headlineLabel => 'শিরোনাম';

  @override
  String get headlineHint =>
      'যেমন: আগামীকালের দুপুরের খাবার বা গ্যাস বিল আপডেট';

  @override
  String get announcementDetailsLabel => 'ঘোষণার বিবরণ';

  @override
  String get pinToTopOfBoard => 'বোর্ডের শীর্ষে পিন করুন';

  @override
  String get pinned => 'পিন করা';

  @override
  String get pinAnnouncement => 'ঘোষণা পিন করুন';

  @override
  String get unpinAnnouncement => 'পিন সরান';

  @override
  String get deleteAnnouncementTitle => 'ঘোষণা মুছবেন?';

  @override
  String get deleteAnnouncementMessage =>
      'এই ঘোষণা এবং এর সব উত্তর মুছে ফেলা হবে।';

  @override
  String get replyToAnnouncementTitle => 'ঘোষণায় উত্তর দিন';

  @override
  String get yourReplyLabel => 'আপনার উত্তর';

  @override
  String get yourReplyHint => 'গ্রুপের জন্য আপনার উত্তর লিখুন...';

  @override
  String get sendReply => 'উত্তর পাঠান';

  @override
  String get defaultAnnouncementTitle => 'ঘোষণা';

  @override
  String get announcementPosted => 'ঘোষণা পোস্ট হয়েছে।';

  @override
  String get announcementUpdated => 'ঘোষণা আপডেট হয়েছে।';

  @override
  String get unableToSaveAnnouncement =>
      'এই মুহূর্তে ঘোষণা সংরক্ষণ করা যায়নি।';

  @override
  String get replyPosted => 'উত্তর পোস্ট হয়েছে।';

  @override
  String get unableToPostReply => 'এই মুহূর্তে উত্তর পোস্ট করা যায়নি।';

  @override
  String get announcementPinned => 'ঘোষণা পিন করা হয়েছে।';

  @override
  String get announcementUnpinned => 'ঘোষণার পিন সরানো হয়েছে।';

  @override
  String get unableToUpdatePinStatus => 'পিন অবস্থা পরিবর্তন করা যায়নি।';

  @override
  String get announcementRemoved => 'ঘোষণা মুছে ফেলা হয়েছে।';

  @override
  String get unableToDeleteAnnouncement =>
      'এই মুহূর্তে ঘোষণা মুছে ফেলা যায়নি।';

  @override
  String get unableToLoadAnnouncements => 'এই মুহূর্তে ঘোষণা লোড করা যায়নি।';

  @override
  String get unableToLoadOlderAnnouncements => 'পুরোনো ঘোষণা লোড করা যায়নি।';

  @override
  String get profileEyebrow => 'প্রোফাইল';

  @override
  String get accountTitle => 'অ্যাকাউন্ট';

  @override
  String get cloudWorkspaceEyebrow => 'ক্লাউড ওয়ার্কস্পেস';

  @override
  String get messGroupTitle => 'মেস গ্রুপ';

  @override
  String get createCloudGroupMessage =>
      'সদস্য ও সেটিংস পরিচালনা করতে আপনার ক্লাউড মেস গ্রুপ তৈরি করুন।';

  @override
  String get askManagerForInviteMessage =>
      'আপনার অ্যাকাউন্ট অনুমোদন বা আমন্ত্রণের জন্য মেস ম্যানেজারের সাথে যোগাযোগ করুন।';

  @override
  String get activeGroupLabel => 'সক্রিয় গ্রুপ';

  @override
  String membersAndCurrencyMeta(String count, String currency) {
    return 'সদস্য: $count · মুদ্রা: $currency';
  }

  @override
  String inviteCodeDisplay(String code) {
    return 'আমন্ত্রণ কোড: $code';
  }

  @override
  String get copyInviteCodeTooltip => 'আমন্ত্রণ কোড কপি করুন';

  @override
  String get editGroupSettings => 'গ্রুপ সেটিংস সম্পাদনা';

  @override
  String get transferManagerRole => 'ম্যানেজার দায়িত্ব হস্তান্তর';

  @override
  String get developedBy => 'ডেভেলপ করেছেন শাহরিয়া';

  @override
  String get appVersion => 'ভার্সন ২.৫';

  @override
  String get noEligibleMembersTitle => 'যোগ্য কোনো সদস্য নেই';

  @override
  String get noEligibleMembersMessage =>
      'শুধুমাত্র নিবন্ধিত অ্যাপ অ্যাকাউন্টধারী সক্রিয় সদস্যরাই ম্যানেজার হতে পারবেন। প্রথমে সদস্যদের সাথে আমন্ত্রণ কোড শেয়ার করুন।';

  @override
  String transferManagerSubtitle(String groupName) {
    return '$groupName পরিচালনার জন্য একজন সক্রিয় নিবন্ধিত সদস্য নির্বাচন করুন। আপনি সাধারণ সদস্য হিসেবে গ্রুপে থাকবেন।';
  }

  @override
  String get transferManagerConfirmTitle =>
      'ম্যানেজার দায়িত্ব হস্তান্তর করবেন?';

  @override
  String transferManagerConfirmMessage(String groupName, String memberName) {
    return '\"$groupName\"-এর পরিচালনার দায়িত্ব $memberName-কে হস্তান্তর করবেন? আপনার সব মিল ও পেমেন্টের ইতিহাস অক্ষুণ্ণ রেখে আপনি সাধারণ সদস্য হিসেবে থাকবেন এবং $memberName সম্পূর্ণ ম্যানেজার নিয়ন্ত্রণ পাবেন।';
  }

  @override
  String get signOutConfirmTitle => 'সাইন আউট করবেন?';

  @override
  String get signOutConfirmMessage =>
      'আপনি সাইন ইন স্ক্রিনে ফিরে যাবেন। এই ডিভাইসে সংরক্ষিত স্থানীয় ডেটা অক্ষুণ্ণ থাকবে।';

  @override
  String get groupNameLabel => 'গ্রুপের নাম';

  @override
  String get currencySymbolLabel => 'মুদ্রার প্রতীক';

  @override
  String get groupStatusLabel => 'গ্রুপের অবস্থা';

  @override
  String get unableToLoadEligibleMembers =>
      'যোগ্য সদস্যদের তালিকা লোড করা যায়নি।';

  @override
  String get transferringManagerRole => 'ম্যানেজার দায়িত্ব হস্তান্তর হচ্ছে...';

  @override
  String managerRoleTransferred(String name) {
    return 'ম্যানেজার দায়িত্ব $name-কে হস্তান্তর করা হয়েছে।';
  }

  @override
  String get unableToTransferManager =>
      'ম্যানেজার দায়িত্ব হস্তান্তর করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get groupNameMinLengthError =>
      'গ্রুপের নাম কমপক্ষে ২ অক্ষরের হতে হবে।';

  @override
  String get creatingMessGroup => 'মেস গ্রুপ তৈরি হচ্ছে...';

  @override
  String get messGroupCreated => 'মেস গ্রুপ সফলভাবে তৈরি হয়েছে।';

  @override
  String get unableToCreateGroup =>
      'মেস গ্রুপ তৈরি করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get updatingGroup => 'গ্রুপ আপডেট হচ্ছে...';

  @override
  String get messGroupUpdated => 'মেস গ্রুপ আপডেট হয়েছে।';

  @override
  String get unableToUpdateGroup => 'গ্রুপ আপডেট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get switchingGroup => 'গ্রুপ পরিবর্তন হচ্ছে...';

  @override
  String get activeGroupSwitched => 'সক্রিয় গ্রুপ পরিবর্তন করা হয়েছে।';

  @override
  String get unableToSwitchGroup =>
      'গ্রুপ পরিবর্তন করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get selectGroupBeforeMigrating =>
      'মাইগ্রেট করার আগে একটি মেস গ্রুপ তৈরি বা নির্বাচন করুন।';

  @override
  String get migratingData => 'ব্যাকআপ ও মাইগ্রেশন চলছে...';

  @override
  String get alreadyMigrated =>
      'ইতিমধ্যে ফায়ারস্টোরে মাইগ্রেট ও যাচাই করা হয়েছে।';

  @override
  String get migrationCompleted => 'মাইগ্রেশন সম্পন্ন ও যাচাই করা হয়েছে।';

  @override
  String get migrationVerificationFailed => 'মাইগ্রেশন যাচাই ব্যর্থ হয়েছে।';

  @override
  String get migrationInterrupted =>
      'মাইগ্রেশন বিঘ্নিত হয়েছে। স্থানীয় ডেটা সুরক্ষিত আছে; আপনি আবার চেষ্টা করতে পারেন।';

  @override
  String get preparingBackup => 'ব্যাকআপ প্রস্তুত হচ্ছে...';

  @override
  String get saveBackupFileTitle => 'ব্যাকআপ ফাইল সংরক্ষণ করুন';

  @override
  String backupExportedTo(String path) {
    return 'ব্যাকআপ $path-এ এক্সপোর্ট হয়েছে';
  }

  @override
  String get mealKhataBackupText => 'মিল খাতা ব্যাকআপ';

  @override
  String get restoringBackup => 'ব্যাকআপ পুনরুদ্ধার হচ্ছে...';

  @override
  String get invalidBackupFile => 'নির্বাচিত ফাইলটি বৈধ মিল খাতা ব্যাকআপ নয়।';

  @override
  String get backupRestoredSuccess => 'ব্যাকআপ সফলভাবে পুনরুদ্ধার হয়েছে।';

  @override
  String get allDataWiped => 'সব ডেটা মুছে ফেলা হয়েছে।';

  @override
  String get actionFailedValidFile =>
      'কাজটি ব্যর্থ হয়েছে। সঠিক ফাইল দিয়ে আবার চেষ্টা করুন।';

  @override
  String get onlyManagersCanPerform =>
      'শুধুমাত্র ম্যানেজাররা এই কাজটি করতে পারবেন।';

  @override
  String get syncErrorMembers =>
      'ফায়ারস্টোর থেকে সদস্যদের তথ্য সিঙ্ক করা যায়নি।';

  @override
  String get syncErrorMeals => 'ফায়ারস্টোর থেকে মিলের তথ্য সিঙ্ক করা যায়নি।';

  @override
  String get syncErrorDeposits =>
      'ফায়ারস্টোর থেকে জমার তথ্য সিঙ্ক করা যায়নি।';

  @override
  String get syncErrorExpenses =>
      'ফায়ারস্টোর থেকে খরচের তথ্য সিঙ্ক করা যায়নি।';

  @override
  String noDataToExportMonth(String month) {
    return '$month-এর জন্য এক্সপোর্ট করার মতো কোনো তথ্য নেই।';
  }

  @override
  String noMealRecordsToExportMonth(String month) {
    return '$month-এর জন্য এক্সপোর্ট করার মতো কোনো মিল রেকর্ড নেই।';
  }

  @override
  String get unableToExportPdf =>
      'এই মুহূর্তে পিডিএফ এক্সপোর্ট করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get errInvalidEmail => 'অনুগ্রহ করে একটি সঠিক ইমেইল ঠিকানা লিখুন।';

  @override
  String get errWrongCredentials =>
      'ইমেইল বা পাসওয়ার্ড ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errUserNotFound =>
      'এই ইমেইল ঠিকানায় কোনো অ্যাকাউন্ট পাওয়া যায়নি।';

  @override
  String get errEmailInUse =>
      'এই ইমেইলে ইতিমধ্যে একটি অ্যাকাউন্ট নিবন্ধিত আছে।';

  @override
  String get errWeakPassword =>
      'পাসওয়ার্ডটি দুর্বল। কমপক্ষে ৬ অক্ষর ব্যবহার করুন।';

  @override
  String get errNetwork =>
      'নেটওয়ার্ক ত্রুটি। ইন্টারনেট সংযোগ পরীক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get errUserDisabled => 'এই অ্যাকাউন্টটি নিষ্ক্রিয় করা হয়েছে।';

  @override
  String get errTooManyRequests =>
      'অনেকবার চেষ্টা করা হয়েছে। একটু অপেক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get errOperationNotAllowed =>
      'ইমেইল ও পাসওয়ার্ড সাইন ইন বর্তমানে নিষ্ক্রিয় আছে।';

  @override
  String get errRequiresRecentLogin =>
      'এই কাজটি সম্পন্ন করতে অনুগ্রহ করে পুনরায় সাইন ইন করুন।';

  @override
  String get errPermissionDenied =>
      'অ্যাক্সেস অনুমোদিত নয়। আপনার অনুমতি যাচাই করে আবার চেষ্টা করুন।';

  @override
  String get errAuthUnknown => 'প্রমাণীকরণ ব্যর্থ হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get errRequestFailed => 'অনুরোধ সম্পন্ন করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get errUnauthenticated => 'অনুগ্রহ করে প্রথমে সাইন ইন করুন।';

  @override
  String get errNoActiveGroup => 'কোনো সক্রিয় মেস গ্রুপ নির্বাচিত নেই।';

  @override
  String get errFirebaseUnavailable => 'ক্লাউড সার্ভিস বর্তমানে অনুপলব্ধ।';

  @override
  String get errAlreadyMember => 'এই গ্রুপে ইতিমধ্যে আপনার সদস্যপদ রয়েছে।';

  @override
  String get errInvalidInvitation => 'অবৈধ আমন্ত্রণ কোড।';

  @override
  String get errInvitationRevoked => 'এই আমন্ত্রণ কোডটি বাতিল করা হয়েছে।';

  @override
  String get errInvitationAlreadyUsed =>
      'এই আমন্ত্রণ কোডটি ইতিমধ্যে ব্যবহৃত হয়েছে।';

  @override
  String get errInvitationExpired => 'এই আমন্ত্রণ কোডটির মেয়াদ শেষ হয়ে গেছে।';

  @override
  String get errCannotTransferToSelf => 'আপনি ইতিমধ্যেই এই গ্রুপের ম্যানেজার।';

  @override
  String get errInvalidTransfer =>
      'ম্যানেজার হস্তান্তরের জন্য একজন সঠিক সদস্য নির্বাচন করুন।';

  @override
  String get errInvalidTarget =>
      'শুধুমাত্র সক্রিয় গ্রুপ সদস্যরাই নতুন ম্যানেজার হতে পারবেন।';

  @override
  String get errAlreadyManager => 'নির্বাচিত সদস্য ইতিমধ্যেই একজন ম্যানেজার।';

  @override
  String get errUnregisteredMember =>
      'শুধুমাত্র নিবন্ধিত অ্যাপ অ্যাকাউন্টধারী সদস্যই ম্যানেজার হতে পারবেন।';

  @override
  String get errLastManager =>
      'একটি গ্রুপে কমপক্ষে একজন সক্রিয় ম্যানেজার থাকতে হবে।';

  @override
  String get errCannotRemoveSelf => 'ম্যানেজার সরাসরি নিজেকে সরাতে পারবেন না।';

  @override
  String get errNotFound => 'অনুরোধকৃত রেকর্ডটি পাওয়া যায়নি।';

  @override
  String get errInvalidState =>
      'বর্তমান অবস্থায় এই কাজটি সম্পন্ন করা যাবে না।';

  @override
  String get errAlreadyRedeemed => 'ব্যবহৃত আমন্ত্রণ কোড বাতিল করা যাবে না।';

  @override
  String get errCodeGenerationFailed =>
      'একটি স্বতন্ত্র ৪ সংখ্যার কোড তৈরি করা যায়নি। আবার চেষ্টা করুন।';

  @override
  String get errDuplicateMember => 'এই নামে ইতিমধ্যে একজন সদস্য আছেন।';

  @override
  String get errInvalidMember => 'সদস্যের নাম আবশ্যক।';

  @override
  String get errDuplicateCategory => 'এই ক্যাটাগরি ইতিমধ্যে আছে।';

  @override
  String get errInvalidCategory => 'ক্যাটাগরির নাম আবশ্যক।';

  @override
  String get errLastCategory => 'কমপক্ষে একটি খরচের ক্যাটাগরি থাকা আবশ্যক।';

  @override
  String get errInvalidAmount => 'পরিমাণ শূন্যের চেয়ে বেশি হতে হবে।';

  @override
  String get errInvalidDeposit => 'জমার তথ্য যাচাই করে আবার চেষ্টা করুন।';

  @override
  String get errInvalidExpense => 'খরচের তথ্য যাচাই করে আবার চেষ্টা করুন।';

  @override
  String get errInvalidMeal => 'মিল এন্ট্রির জন্য সদস্য ও তারিখ আবশ্যক।';

  @override
  String get errInvalidDate => 'অনুগ্রহ করে একটি সঠিক তারিখ নির্বাচন করুন।';

  @override
  String get errMigrationInProgress => 'একটি মাইগ্রেশন ইতিমধ্যে চলছে।';
}
