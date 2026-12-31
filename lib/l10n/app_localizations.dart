import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('bn'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Khata'**
  String get appTitle;

  /// No description provided for @appTitleUpper.
  ///
  /// In en, this message translates to:
  /// **'MEAL KHATA'**
  String get appTitleUpper;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @clearFilter.
  ///
  /// In en, this message translates to:
  /// **'Clear Filter'**
  String get clearFilter;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @revoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy Code'**
  String get copyCode;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @replyWithCount.
  ///
  /// In en, this message translates to:
  /// **'Reply ({count})'**
  String replyWithCount(String count);

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @advance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get advance;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settled;

  /// No description provided for @dueWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Due {currency}{amount}'**
  String dueWithAmount(String currency, String amount);

  /// No description provided for @advanceWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Advance {currency}{amount}'**
  String advanceWithAmount(String currency, String amount);

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @signedInUser.
  ///
  /// In en, this message translates to:
  /// **'Signed-in User'**
  String get signedInUser;

  /// No description provided for @formerMember.
  ///
  /// In en, this message translates to:
  /// **'Former Member'**
  String get formerMember;

  /// No description provided for @messMember.
  ///
  /// In en, this message translates to:
  /// **'Mess Member'**
  String get messMember;

  /// No description provided for @messGroupDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Mess Group'**
  String get messGroupDefaultName;

  /// No description provided for @mealKhataWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Meal Khata Workspace'**
  String get mealKhataWorkspace;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get statusInactive;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Redeemed'**
  String get statusRedeemed;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get statusRevoked;

  /// No description provided for @categoryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get categoryGroceries;

  /// No description provided for @categoryGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get categoryGas;

  /// No description provided for @categoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get categoryUtilities;

  /// No description provided for @categoryMiscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get categoryMiscellaneous;

  /// No description provided for @previousMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonthTooltip;

  /// No description provided for @nextMonthTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonthTooltip;

  /// No description provided for @invalidMonth.
  ///
  /// In en, this message translates to:
  /// **'Invalid Month'**
  String get invalidMonth;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get navMeals;

  /// No description provided for @navExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get navExpenses;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred display language'**
  String get languageSubtitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageEnglishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'English (Default)'**
  String get languageEnglishSubtitle;

  /// No description provided for @languageBangla.
  ///
  /// In en, this message translates to:
  /// **'বাংলা'**
  String get languageBangla;

  /// No description provided for @languageBanglaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bangla'**
  String get languageBanglaSubtitle;

  /// No description provided for @languageChangedEnglish.
  ///
  /// In en, this message translates to:
  /// **'Language switched to English.'**
  String get languageChangedEnglish;

  /// No description provided for @languageChangedBangla.
  ///
  /// In en, this message translates to:
  /// **'ভাষা বাংলায় পরিবর্তন করা হয়েছে।'**
  String get languageChangedBangla;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Meal Khata'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your mess meals & expenses'**
  String get welcomeSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @showPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// No description provided for @hidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// No description provided for @forgotPasswordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordQuestion;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @createManagerAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Manager Account'**
  String get createManagerAccount;

  /// No description provided for @createMessGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Mess Group'**
  String get createMessGroup;

  /// No description provided for @joinMealKhata.
  ///
  /// In en, this message translates to:
  /// **'Join Meal Khata'**
  String get joinMealKhata;

  /// No description provided for @registerManagerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register as Manager to create a new Mess Group'**
  String get registerManagerSubtitle;

  /// No description provided for @registerMemberSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register as Member with your group invitation code'**
  String get registerMemberSubtitle;

  /// No description provided for @messGroupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Mess Group Name'**
  String get messGroupNameLabel;

  /// No description provided for @messGroupNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. North Mess'**
  String get messGroupNameHint;

  /// No description provided for @invitationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation Code'**
  String get invitationCodeLabel;

  /// No description provided for @invitationCodeHint.
  ///
  /// In en, this message translates to:
  /// **'4-digit code (e.g. 1234)'**
  String get invitationCodeHint;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPasswordTitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we will send you a password reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to Sign In'**
  String get backToSignIn;

  /// No description provided for @groupAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Access'**
  String get groupAccessTitle;

  /// No description provided for @awaitingApprovalTitle.
  ///
  /// In en, this message translates to:
  /// **'Awaiting Manager Approval'**
  String get awaitingApprovalTitle;

  /// No description provided for @awaitingApprovalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your invitation was redeemed and your membership request is pending approval from your Mess Manager.'**
  String get awaitingApprovalSubtitle;

  /// No description provided for @pendingApprovalBadge.
  ///
  /// In en, this message translates to:
  /// **'Pending Approval'**
  String get pendingApprovalBadge;

  /// No description provided for @joinMessGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a Mess Group'**
  String get joinMessGroupTitle;

  /// No description provided for @joinMessGroupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 4-digit invitation code from your Mess Manager to join your group.'**
  String get joinMessGroupSubtitle;

  /// No description provided for @checkApprovalStatus.
  ///
  /// In en, this message translates to:
  /// **'Check Approval Status'**
  String get checkApprovalStatus;

  /// No description provided for @joinGroup.
  ///
  /// In en, this message translates to:
  /// **'Join Group'**
  String get joinGroup;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get validationNameRequired;

  /// No description provided for @validationNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get validationNameMinLength;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address.'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get validationEmailInvalid;

  /// No description provided for @validationLoginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get validationLoginPasswordRequired;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a password.'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get validationPasswordMinLength;

  /// No description provided for @validationConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password.'**
  String get validationConfirmPasswordRequired;

  /// No description provided for @validationPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get validationPasswordsDoNotMatch;

  /// No description provided for @validationInviteCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid invitation code.'**
  String get validationInviteCodeRequired;

  /// No description provided for @validationInviteCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 4-digit invitation code.'**
  String get validationInviteCodeFormat;

  /// No description provided for @validationGroupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Mess group name is required.'**
  String get validationGroupNameRequired;

  /// No description provided for @validationGroupNameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Mess group name must be at least 2 characters.'**
  String get validationGroupNameMinLength;

  /// No description provided for @validationCompleteRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please complete all required fields.'**
  String get validationCompleteRequiredFields;

  /// No description provided for @validationCheckSignInDetails.
  ///
  /// In en, this message translates to:
  /// **'Please check your sign-in details.'**
  String get validationCheckSignInDetails;

  /// No description provided for @validationValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount'**
  String get validationValidAmount;

  /// No description provided for @validationSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select a category.'**
  String get validationSelectCategory;

  /// No description provided for @validationAddMembersFirst.
  ///
  /// In en, this message translates to:
  /// **'Add members first.'**
  String get validationAddMembersFirst;

  /// No description provided for @validationAddMembersInMenuFirst.
  ///
  /// In en, this message translates to:
  /// **'Please add members in Menu first.'**
  String get validationAddMembersInMenuFirst;

  /// No description provided for @validationSelectMember.
  ///
  /// In en, this message translates to:
  /// **'Select a member.'**
  String get validationSelectMember;

  /// No description provided for @validationEnterMemberName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a member name.'**
  String get validationEnterMemberName;

  /// No description provided for @validationEnterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Please enter a category name.'**
  String get validationEnterCategoryName;

  /// No description provided for @validationEnterHeadlineOrMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a headline or message.'**
  String get validationEnterHeadlineOrMessage;

  /// No description provided for @validationWriteReplyFirst.
  ///
  /// In en, this message translates to:
  /// **'Please write a reply first.'**
  String get validationWriteReplyFirst;

  /// No description provided for @msgSignedInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully.'**
  String get msgSignedInSuccess;

  /// No description provided for @msgSignedOutSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed out successfully.'**
  String get msgSignedOutSuccess;

  /// No description provided for @msgSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to sign out right now. Please try again.'**
  String get msgSignOutFailed;

  /// No description provided for @msgSigningOut.
  ///
  /// In en, this message translates to:
  /// **'Signing out...'**
  String get msgSigningOut;

  /// No description provided for @msgManagerAccountCreated.
  ///
  /// In en, this message translates to:
  /// **'Manager account & mess group created.'**
  String get msgManagerAccountCreated;

  /// No description provided for @msgAccountCreatedPending.
  ///
  /// In en, this message translates to:
  /// **'Account created. Waiting for Manager approval.'**
  String get msgAccountCreatedPending;

  /// No description provided for @msgAccountCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully.'**
  String get msgAccountCreatedSuccess;

  /// No description provided for @msgCreateAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to create account. Please try again.'**
  String get msgCreateAccountFailed;

  /// No description provided for @msgPasswordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset instructions have been sent to {email}.'**
  String msgPasswordResetSent(String email);

  /// No description provided for @msgPasswordResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to send password reset email. Please try again.'**
  String get msgPasswordResetFailed;

  /// No description provided for @msgInviteRedeemedPending.
  ///
  /// In en, this message translates to:
  /// **'Invitation redeemed. Waiting for Manager approval.'**
  String get msgInviteRedeemedPending;

  /// No description provided for @msgJoinedGroupSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined mess group successfully.'**
  String get msgJoinedGroupSuccess;

  /// No description provided for @msgRedeemInviteFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to redeem invitation code. Please try again.'**
  String get msgRedeemInviteFailed;

  /// No description provided for @msgMembershipApproved.
  ///
  /// In en, this message translates to:
  /// **'Membership approved!'**
  String get msgMembershipApproved;

  /// No description provided for @msgStillAwaitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Still awaiting Manager approval.'**
  String get msgStillAwaitingApproval;

  /// No description provided for @msgMembershipNotApproved.
  ///
  /// In en, this message translates to:
  /// **'Membership request was not approved.'**
  String get msgMembershipNotApproved;

  /// No description provided for @monthlySummaryTooltip.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary'**
  String get monthlySummaryTooltip;

  /// No description provided for @currentMealRate.
  ///
  /// In en, this message translates to:
  /// **'CURRENT MEAL RATE'**
  String get currentMealRate;

  /// No description provided for @perMeal.
  ///
  /// In en, this message translates to:
  /// **'/ meal'**
  String get perMeal;

  /// No description provided for @shortfall.
  ///
  /// In en, this message translates to:
  /// **'Shortfall'**
  String get shortfall;

  /// No description provided for @surplus.
  ///
  /// In en, this message translates to:
  /// **'Surplus'**
  String get surplus;

  /// No description provided for @balanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get balanced;

  /// No description provided for @collectedAmount.
  ///
  /// In en, this message translates to:
  /// **'Collected {currency}{amount}'**
  String collectedAmount(String currency, String amount);

  /// No description provided for @spentAmount.
  ///
  /// In en, this message translates to:
  /// **'Spent {currency}{amount}'**
  String spentAmount(String currency, String amount);

  /// No description provided for @totalMeals.
  ///
  /// In en, this message translates to:
  /// **'Total Meals'**
  String get totalMeals;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get totalPaid;

  /// No description provided for @messFund.
  ///
  /// In en, this message translates to:
  /// **'Mess Fund'**
  String get messFund;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @noBillsLoggedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No bills logged this month yet.'**
  String get noBillsLoggedThisMonth;

  /// No description provided for @mealsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} meals'**
  String mealsCountLabel(String count);

  /// No description provided for @logDailySheet.
  ///
  /// In en, this message translates to:
  /// **'Log daily sheet'**
  String get logDailySheet;

  /// No description provided for @deposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits'**
  String get deposits;

  /// No description provided for @dueCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} due'**
  String dueCountLabel(String count);

  /// No description provided for @allClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get allClear;

  /// No description provided for @collectAndTrack.
  ///
  /// In en, this message translates to:
  /// **'Collect & track'**
  String get collectAndTrack;

  /// No description provided for @monthlySettlementEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Monthly Settlement'**
  String get monthlySettlementEyebrow;

  /// No description provided for @memberBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Member Breakdown'**
  String get memberBreakdownTitle;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{member} other{members}}'**
  String membersCount(int count);

  /// No description provided for @membersCountFormatted.
  ///
  /// In en, this message translates to:
  /// **'{count} members'**
  String membersCountFormatted(String count);

  /// No description provided for @memberCountSingle.
  ///
  /// In en, this message translates to:
  /// **'{count} member'**
  String memberCountSingle(String count);

  /// No description provided for @noMembersYet.
  ///
  /// In en, this message translates to:
  /// **'No members yet'**
  String get noMembersYet;

  /// No description provided for @noMembersDashboardMessage.
  ///
  /// In en, this message translates to:
  /// **'Add members from Menu to start tracking meals and balances.'**
  String get noMembersDashboardMessage;

  /// No description provided for @noMembersMatchFilter.
  ///
  /// In en, this message translates to:
  /// **'No members match this settlement filter.'**
  String get noMembersMatchFilter;

  /// No description provided for @memberBreakdownSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{meals} meals · Cost {currency}{cost} · Paid {currency}{paid}'**
  String memberBreakdownSubtitle(
    String meals,
    String currency,
    String cost,
    String paid,
  );

  /// No description provided for @paymentCoverage.
  ///
  /// In en, this message translates to:
  /// **'Payment Coverage'**
  String get paymentCoverage;

  /// No description provided for @mealCost.
  ///
  /// In en, this message translates to:
  /// **'Meal Cost'**
  String get mealCost;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @collectDue.
  ///
  /// In en, this message translates to:
  /// **'Collect Due'**
  String get collectDue;

  /// No description provided for @recordDeposit.
  ///
  /// In en, this message translates to:
  /// **'Record Deposit'**
  String get recordDeposit;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @mealEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Entry'**
  String get mealEntryTitle;

  /// No description provided for @pickDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDateTooltip;

  /// No description provided for @allPlusOne.
  ///
  /// In en, this message translates to:
  /// **'All +1'**
  String get allPlusOne;

  /// No description provided for @copyPrev.
  ///
  /// In en, this message translates to:
  /// **'Copy Prev'**
  String get copyPrev;

  /// No description provided for @noMembersMealsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add members from Menu before recording daily meals.'**
  String get noMembersMealsMessage;

  /// No description provided for @monthMealsMeta.
  ///
  /// In en, this message translates to:
  /// **'Month: {meals} meals'**
  String monthMealsMeta(String meals);

  /// No description provided for @decreaseMealsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Decrease meals for {name}'**
  String decreaseMealsTooltip(String name);

  /// No description provided for @increaseMealsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Increase meals for {name}'**
  String increaseMealsTooltip(String name);

  /// No description provided for @zeroMeals.
  ///
  /// In en, this message translates to:
  /// **'0 meals'**
  String get zeroMeals;

  /// No description provided for @estCostAndActiveDiners.
  ///
  /// In en, this message translates to:
  /// **'Est. {currency}{cost} · {active}/{total} active'**
  String estCostAndActiveDiners(
    String currency,
    String cost,
    String active,
    String total,
  );

  /// No description provided for @activeDinersMeta.
  ///
  /// In en, this message translates to:
  /// **'{active}/{total} active diners'**
  String activeDinersMeta(String active, String total);

  /// No description provided for @saveMeals.
  ///
  /// In en, this message translates to:
  /// **'Save Meals'**
  String get saveMeals;

  /// No description provided for @savingMeals.
  ///
  /// In en, this message translates to:
  /// **'Saving meals...'**
  String get savingMeals;

  /// No description provided for @mealsSavedForDate.
  ///
  /// In en, this message translates to:
  /// **'Meals saved for {date}.'**
  String mealsSavedForDate(String date);

  /// No description provided for @noMealChangesToSave.
  ///
  /// In en, this message translates to:
  /// **'No meal changes to save.'**
  String get noMealChangesToSave;

  /// No description provided for @unableToSaveMeals.
  ///
  /// In en, this message translates to:
  /// **'Unable to save meals. Check your connection and try again.'**
  String get unableToSaveMeals;

  /// No description provided for @noPrevDayMealsFound.
  ///
  /// In en, this message translates to:
  /// **'No meal records found for previous day.'**
  String get noPrevDayMealsFound;

  /// No description provided for @copiedPrevDayMeals.
  ///
  /// In en, this message translates to:
  /// **'Copied meals from previous day.'**
  String get copiedPrevDayMeals;

  /// No description provided for @cashflowTitle.
  ///
  /// In en, this message translates to:
  /// **'Cashflow'**
  String get cashflowTitle;

  /// No description provided for @shortfallWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Shortfall {currency}{amount}'**
  String shortfallWithAmount(String currency, String amount);

  /// No description provided for @netSurplusWithAmount.
  ///
  /// In en, this message translates to:
  /// **'Net surplus {currency}{amount}'**
  String netSurplusWithAmount(String currency, String amount);

  /// No description provided for @billCountSingle.
  ///
  /// In en, this message translates to:
  /// **'{count} bill'**
  String billCountSingle(String count);

  /// No description provided for @billCountPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} bills'**
  String billCountPlural(String count);

  /// No description provided for @percentFunded.
  ///
  /// In en, this message translates to:
  /// **'{percent}% funded'**
  String percentFunded(String percent);

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All Categories'**
  String get allCategories;

  /// No description provided for @noCategoryExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'No \"{category}\" expenses'**
  String noCategoryExpensesTitle(String category);

  /// No description provided for @noCategoryExpensesMessage.
  ///
  /// In en, this message translates to:
  /// **'No expenses match the selected category filter.'**
  String get noCategoryExpensesMessage;

  /// No description provided for @noExpensesThisMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'No expenses this month'**
  String get noExpensesThisMonthTitle;

  /// No description provided for @noExpensesThisMonthMessage.
  ///
  /// In en, this message translates to:
  /// **'Bazaar bills and kitchen expenses recorded for this month will appear here.'**
  String get noExpensesThisMonthMessage;

  /// No description provided for @todayDateHeading.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String todayDateHeading(String date);

  /// No description provided for @yesterdayDateHeading.
  ///
  /// In en, this message translates to:
  /// **'Yesterday · {date}'**
  String yesterdayDateHeading(String date);

  /// No description provided for @shoppedBy.
  ///
  /// In en, this message translates to:
  /// **'Shopped by {name}'**
  String shoppedBy(String name);

  /// No description provided for @monthTotal.
  ///
  /// In en, this message translates to:
  /// **'Month Total'**
  String get monthTotal;

  /// No description provided for @deleteExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete expense?'**
  String get deleteExpenseTitle;

  /// No description provided for @deleteExpenseMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{category}\" ({currency}{amount}) from this month?'**
  String deleteExpenseMessage(String category, String currency, String amount);

  /// No description provided for @editExpenseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get editExpenseTooltip;

  /// No description provided for @deleteExpenseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete expense'**
  String get deleteExpenseTooltip;

  /// No description provided for @logExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Expense'**
  String get logExpenseTitle;

  /// No description provided for @editExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpenseTitle;

  /// No description provided for @expenseSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Record bazaar or kitchen spending.'**
  String get expenseSheetSubtitle;

  /// No description provided for @amountWithCurrency.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String amountWithCurrency(String currency);

  /// No description provided for @dateLabelUpper.
  ///
  /// In en, this message translates to:
  /// **'DATE'**
  String get dateLabelUpper;

  /// No description provided for @categoryLabelUpper.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get categoryLabelUpper;

  /// No description provided for @shopperMemberLabelUpper.
  ///
  /// In en, this message translates to:
  /// **'SHOPPER / MEMBER'**
  String get shopperMemberLabelUpper;

  /// No description provided for @memberLabel.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberLabel;

  /// No description provided for @noteOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptionalLabel;

  /// No description provided for @expenseNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Fish, rice & vegetables'**
  String get expenseNoteHint;

  /// No description provided for @saveExpense.
  ///
  /// In en, this message translates to:
  /// **'Save Expense'**
  String get saveExpense;

  /// No description provided for @updateExpense.
  ///
  /// In en, this message translates to:
  /// **'Update Expense'**
  String get updateExpense;

  /// No description provided for @updatingExpense.
  ///
  /// In en, this message translates to:
  /// **'Updating expense...'**
  String get updatingExpense;

  /// No description provided for @savingExpense.
  ///
  /// In en, this message translates to:
  /// **'Saving expense...'**
  String get savingExpense;

  /// No description provided for @expenseUpdated.
  ///
  /// In en, this message translates to:
  /// **'Expense updated.'**
  String get expenseUpdated;

  /// No description provided for @expenseAdded.
  ///
  /// In en, this message translates to:
  /// **'Expense added.'**
  String get expenseAdded;

  /// No description provided for @expenseAddedToMonth.
  ///
  /// In en, this message translates to:
  /// **'Expense added to {month}.'**
  String expenseAddedToMonth(String month);

  /// No description provided for @unableToSaveExpense.
  ///
  /// In en, this message translates to:
  /// **'Unable to save expense. Check your connection and try again.'**
  String get unableToSaveExpense;

  /// No description provided for @deletingExpense.
  ///
  /// In en, this message translates to:
  /// **'Deleting expense...'**
  String get deletingExpense;

  /// No description provided for @expenseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Expense deleted.'**
  String get expenseDeleted;

  /// No description provided for @unableToDeleteExpense.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete expense. Check your connection and try again.'**
  String get unableToDeleteExpense;

  /// No description provided for @allMembers.
  ///
  /// In en, this message translates to:
  /// **'All Members'**
  String get allMembers;

  /// No description provided for @noMembersDepositsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add members from Menu before recording deposits.'**
  String get noMembersDepositsMessage;

  /// No description provided for @allClearHereTitle.
  ///
  /// In en, this message translates to:
  /// **'All clear here'**
  String get allClearHereTitle;

  /// No description provided for @noMembersMatchDepositFilter.
  ///
  /// In en, this message translates to:
  /// **'No members match this deposit status filter.'**
  String get noMembersMatchDepositFilter;

  /// No description provided for @collected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get collected;

  /// No description provided for @addDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add Deposit'**
  String get addDeposit;

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get addPayment;

  /// No description provided for @paymentsMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments — {month}'**
  String paymentsMonthTitle(String month);

  /// No description provided for @noMembersPaymentsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add members from Menu before recording payments.'**
  String get noMembersPaymentsMessage;

  /// No description provided for @expensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesLabel;

  /// No description provided for @paidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLabel;

  /// No description provided for @netDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Net Due'**
  String get netDueLabel;

  /// No description provided for @paidOfEntriesSingle.
  ///
  /// In en, this message translates to:
  /// **'Paid {currency}{paid} of {currency}{cost} · {count} entry'**
  String paidOfEntriesSingle(
    String currency,
    String paid,
    String cost,
    String count,
  );

  /// No description provided for @paidOfEntriesPlural.
  ///
  /// In en, this message translates to:
  /// **'Paid {currency}{paid} of {currency}{cost} · {count} entries'**
  String paidOfEntriesPlural(
    String currency,
    String paid,
    String cost,
    String count,
  );

  /// No description provided for @quickCollect.
  ///
  /// In en, this message translates to:
  /// **'+ Collect'**
  String get quickCollect;

  /// No description provided for @noDepositsForMonth.
  ///
  /// In en, this message translates to:
  /// **'No deposits recorded for this month.'**
  String get noDepositsForMonth;

  /// No description provided for @editPaymentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get editPaymentTooltip;

  /// No description provided for @deletePaymentTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete payment'**
  String get deletePaymentTooltip;

  /// No description provided for @deletePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete payment?'**
  String get deletePaymentTitle;

  /// No description provided for @deletePaymentMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove this {currency}{amount} payment entry?'**
  String deletePaymentMessage(String currency, String amount);

  /// No description provided for @editDepositTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Deposit'**
  String get editDepositTitle;

  /// No description provided for @depositSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Credit member balance for the open month.'**
  String get depositSheetSubtitle;

  /// No description provided for @memberLabelUpper.
  ///
  /// In en, this message translates to:
  /// **'MEMBER'**
  String get memberLabelUpper;

  /// No description provided for @fillDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Fill due {currency}{amount}'**
  String fillDueLabel(String currency, String amount);

  /// No description provided for @depositNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. bKash transfer or cash'**
  String get depositNoteHint;

  /// No description provided for @saveDeposit.
  ///
  /// In en, this message translates to:
  /// **'Save Deposit'**
  String get saveDeposit;

  /// No description provided for @updateDeposit.
  ///
  /// In en, this message translates to:
  /// **'Update Deposit'**
  String get updateDeposit;

  /// No description provided for @savingPayment.
  ///
  /// In en, this message translates to:
  /// **'Saving payment...'**
  String get savingPayment;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded.'**
  String get paymentRecorded;

  /// No description provided for @unableToSavePayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to save payment. Check your connection and try again.'**
  String get unableToSavePayment;

  /// No description provided for @updatingPayment.
  ///
  /// In en, this message translates to:
  /// **'Updating payment...'**
  String get updatingPayment;

  /// No description provided for @paymentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Payment updated.'**
  String get paymentUpdated;

  /// No description provided for @unableToUpdatePayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to update payment. Check your connection and try again.'**
  String get unableToUpdatePayment;

  /// No description provided for @deletingPayment.
  ///
  /// In en, this message translates to:
  /// **'Deleting payment...'**
  String get deletingPayment;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment deleted.'**
  String get paymentDeleted;

  /// No description provided for @unableToDeletePayment.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete payment. Check your connection and try again.'**
  String get unableToDeletePayment;

  /// No description provided for @reportsAndAuditsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Reports & Audits'**
  String get reportsAndAuditsEyebrow;

  /// No description provided for @statementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Statements'**
  String get statementsTitle;

  /// No description provided for @pdfBalanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDF balance'**
  String get pdfBalanceSubtitle;

  /// No description provided for @mealHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal History'**
  String get mealHistoryTitle;

  /// No description provided for @dailyMatrixSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily matrix'**
  String get dailyMatrixSubtitle;

  /// No description provided for @contributionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contributions'**
  String get contributionsTitle;

  /// No description provided for @depositLogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit log'**
  String get depositLogSubtitle;

  /// No description provided for @workspaceEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get workspaceEyebrow;

  /// No description provided for @groupSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Setup'**
  String get groupSetupTitle;

  /// No description provided for @membersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersTitle;

  /// No description provided for @membersDirectorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Roster order & participants'**
  String get membersDirectorySubtitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesDirectorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bazaar & kitchen expense tags'**
  String get categoriesDirectorySubtitle;

  /// No description provided for @invitationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get invitationsTitle;

  /// No description provided for @invitationsDirectorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Join codes & pending requests'**
  String get invitationsDirectorySubtitle;

  /// No description provided for @preferencesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesEyebrow;

  /// No description provided for @toolsAndAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Tools & Account'**
  String get toolsAndAccountTitle;

  /// No description provided for @noticeBoardTitle.
  ///
  /// In en, this message translates to:
  /// **'Notice Board'**
  String get noticeBoardTitle;

  /// No description provided for @noticeBoardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Announcements & replies'**
  String get noticeBoardSubtitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Account, group & preferences'**
  String get settingsSubtitle;

  /// No description provided for @summaryMonthTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary — {month}'**
  String summaryMonthTitle(String month);

  /// No description provided for @exportPdfTooltip.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdfTooltip;

  /// No description provided for @sharePdfTooltip.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get sharePdfTooltip;

  /// No description provided for @noDataYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get noDataYetTitle;

  /// No description provided for @noDataSummaryMessage.
  ///
  /// In en, this message translates to:
  /// **'Add members, meals, and expenses to generate the monthly summary.'**
  String get noDataSummaryMessage;

  /// No description provided for @pdfButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pdfButtonLabel;

  /// No description provided for @mealRateExact.
  ///
  /// In en, this message translates to:
  /// **'MEAL RATE (EXACT)'**
  String get mealRateExact;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @settlementSheetEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Settlement Sheet'**
  String get settlementSheetEyebrow;

  /// No description provided for @perMemberSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Per Member Summary'**
  String get perMemberSummaryTitle;

  /// No description provided for @outflowShareEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Outflow Share'**
  String get outflowShareEyebrow;

  /// No description provided for @expenseByCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Expense by Category'**
  String get expenseByCategoryTitle;

  /// No description provided for @bazaarContributionsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Bazaar Contributions'**
  String get bazaarContributionsEyebrow;

  /// No description provided for @shoppingExpensesPerMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping Expenses per Member'**
  String get shoppingExpensesPerMemberTitle;

  /// No description provided for @mealsLabel.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get mealsLabel;

  /// No description provided for @mealRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal Rate'**
  String get mealRateLabel;

  /// No description provided for @remainingBalanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Remaining Balance'**
  String get remainingBalanceLabel;

  /// No description provided for @noMealRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'No meal records'**
  String get noMealRecordsTitle;

  /// No description provided for @noMealRecordsMessage.
  ///
  /// In en, this message translates to:
  /// **'No meal records were found for this month.'**
  String get noMealRecordsMessage;

  /// No description provided for @dateColumnHeader.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateColumnHeader;

  /// No description provided for @dailyTotalColumnHeader.
  ///
  /// In en, this message translates to:
  /// **'Daily Total'**
  String get dailyTotalColumnHeader;

  /// No description provided for @mealRateColumnHeader.
  ///
  /// In en, this message translates to:
  /// **'Meal Rate'**
  String get mealRateColumnHeader;

  /// No description provided for @mealCostColumnHeader.
  ///
  /// In en, this message translates to:
  /// **'Meal Cost'**
  String get mealCostColumnHeader;

  /// No description provided for @avgMealRate.
  ///
  /// In en, this message translates to:
  /// **'Avg. Meal Rate'**
  String get avgMealRate;

  /// No description provided for @activeDays.
  ///
  /// In en, this message translates to:
  /// **'Active Days'**
  String get activeDays;

  /// No description provided for @unableToLoadMealHistory.
  ///
  /// In en, this message translates to:
  /// **'Unable to load meal history for {month}.'**
  String unableToLoadMealHistory(String month);

  /// No description provided for @contributionHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Contribution History'**
  String get contributionHistoryTitle;

  /// No description provided for @filterContributionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Filter contributions'**
  String get filterContributionsTooltip;

  /// No description provided for @totalContribution.
  ///
  /// In en, this message translates to:
  /// **'Total Contribution'**
  String get totalContribution;

  /// No description provided for @recordedDepositsSingle.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded deposit'**
  String recordedDepositsSingle(String count);

  /// No description provided for @recordedDepositsPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} recorded deposits'**
  String recordedDepositsPlural(String count);

  /// No description provided for @allHistory.
  ///
  /// In en, this message translates to:
  /// **'All History'**
  String get allHistory;

  /// No description provided for @noMatchingContributionsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching contributions'**
  String get noMatchingContributionsTitle;

  /// No description provided for @noContributionsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No contributions yet'**
  String get noContributionsYetTitle;

  /// No description provided for @noMatchingContributionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try clearing or adjusting your active filters.'**
  String get noMatchingContributionsMessage;

  /// No description provided for @noContributionsYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Recorded member deposits will appear here.'**
  String get noContributionsYetMessage;

  /// No description provided for @loadOlderContributions.
  ///
  /// In en, this message translates to:
  /// **'Load Older Contributions'**
  String get loadOlderContributions;

  /// No description provided for @filterContributionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Contributions'**
  String get filterContributionsTitle;

  /// No description provided for @filterContributionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Narrow deposits by member, month, year, or range.'**
  String get filterContributionsSubtitle;

  /// No description provided for @monthLabel.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get monthLabel;

  /// No description provided for @allMonths.
  ///
  /// In en, this message translates to:
  /// **'All Months'**
  String get allMonths;

  /// No description provided for @yearLabel.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get yearLabel;

  /// No description provided for @allYears.
  ///
  /// In en, this message translates to:
  /// **'All Years'**
  String get allYears;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select Date Range'**
  String get selectDateRange;

  /// No description provided for @unableToLoadContributions.
  ///
  /// In en, this message translates to:
  /// **'Unable to load contribution history.'**
  String get unableToLoadContributions;

  /// No description provided for @unableToLoadOlderContributions.
  ///
  /// In en, this message translates to:
  /// **'Unable to load older contributions.'**
  String get unableToLoadOlderContributions;

  /// No description provided for @invitationsAndApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitations & Approvals'**
  String get invitationsAndApprovalsTitle;

  /// No description provided for @activeCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String activeCountBadge(String count);

  /// No description provided for @dragHandleHint.
  ///
  /// In en, this message translates to:
  /// **'Drag handle to set roster order'**
  String get dragHandleHint;

  /// No description provided for @noMembersRosterMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your mess members to track daily meals and balances.'**
  String get noMembersRosterMessage;

  /// No description provided for @addMember.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get addMember;

  /// No description provided for @editMember.
  ///
  /// In en, this message translates to:
  /// **'Edit Member'**
  String get editMember;

  /// No description provided for @deleteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Member?'**
  String get deleteMemberTitle;

  /// No description provided for @deleteMemberFirestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from the active roster? Past meal, deposit, and expense records will remain preserved for historical accuracy.'**
  String deleteMemberFirestoreMessage(String name);

  /// No description provided for @deleteMemberLocalMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\"? All meal and payment records for this member will also be removed.'**
  String deleteMemberLocalMessage(String name);

  /// No description provided for @editNamedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit {name}'**
  String editNamedTooltip(String name);

  /// No description provided for @deleteNamedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String deleteNamedTooltip(String name);

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @memberFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Member full name'**
  String get memberFullNameHint;

  /// No description provided for @memberAdded.
  ///
  /// In en, this message translates to:
  /// **'Member added.'**
  String get memberAdded;

  /// No description provided for @unableToAddMember.
  ///
  /// In en, this message translates to:
  /// **'Unable to add member right now.'**
  String get unableToAddMember;

  /// No description provided for @memberUpdated.
  ///
  /// In en, this message translates to:
  /// **'Member updated.'**
  String get memberUpdated;

  /// No description provided for @unableToUpdateMember.
  ///
  /// In en, this message translates to:
  /// **'Unable to update member right now.'**
  String get unableToUpdateMember;

  /// No description provided for @transferBeforeRemovingManager.
  ///
  /// In en, this message translates to:
  /// **'Transfer the Manager role before removing the Manager.'**
  String get transferBeforeRemovingManager;

  /// No description provided for @memberRemoved.
  ///
  /// In en, this message translates to:
  /// **'Member removed.'**
  String get memberRemoved;

  /// No description provided for @unableToRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Unable to remove member right now.'**
  String get unableToRemoveMember;

  /// No description provided for @unableToSaveMemberOrder.
  ///
  /// In en, this message translates to:
  /// **'Unable to save new member order.'**
  String get unableToSaveMemberOrder;

  /// No description provided for @categoriesCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} expense tags used for bazaar & kitchen bills.'**
  String categoriesCountSubtitle(String count);

  /// No description provided for @noCategoriesYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get noCategoriesYetTitle;

  /// No description provided for @noCategoriesYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Create categories like Bazaar, Gas, or Rice to organize mess expenses.'**
  String get noCategoriesYetMessage;

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" from expense categories?'**
  String deleteCategoryMessage(String name);

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @categoryNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryNameLabel;

  /// No description provided for @categoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Daily Bazaar'**
  String get categoryNameHint;

  /// No description provided for @categoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Category added.'**
  String get categoryAdded;

  /// No description provided for @unableToAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Unable to add category right now.'**
  String get unableToAddCategory;

  /// No description provided for @categoryRemoved.
  ///
  /// In en, this message translates to:
  /// **'Category removed.'**
  String get categoryRemoved;

  /// No description provided for @unableToRemoveCategory.
  ///
  /// In en, this message translates to:
  /// **'Unable to remove category right now.'**
  String get unableToRemoveCategory;

  /// No description provided for @managerAccessRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Manager access required'**
  String get managerAccessRequiredTitle;

  /// No description provided for @managerAccessRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Only Managers can manage invitations and approvals.'**
  String get managerAccessRequiredMessage;

  /// No description provided for @pendingApprovalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending Approvals'**
  String get pendingApprovalsTitle;

  /// No description provided for @waitingCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String waitingCountSubtitle(String count);

  /// No description provided for @noPendingRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending membership requests.'**
  String get noPendingRequests;

  /// No description provided for @invitationCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Codes'**
  String get invitationCodesTitle;

  /// No description provided for @totalCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} total'**
  String totalCountSubtitle(String count);

  /// No description provided for @noInvitationsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No invitations yet'**
  String get noInvitationsYetTitle;

  /// No description provided for @noInvitationsYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Generate a 4-digit code below to invite new members to your group.'**
  String get noInvitationsYetMessage;

  /// No description provided for @loadOlderInvitations.
  ///
  /// In en, this message translates to:
  /// **'Load Older Invitations'**
  String get loadOlderInvitations;

  /// No description provided for @newInvite.
  ///
  /// In en, this message translates to:
  /// **'New Invite'**
  String get newInvite;

  /// No description provided for @invitationCodeReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation Code Ready'**
  String get invitationCodeReadyTitle;

  /// No description provided for @invitationCodeReadyMessage.
  ///
  /// In en, this message translates to:
  /// **'Share this 4-digit code with members to join your mess group. It stays active until you revoke it.'**
  String get invitationCodeReadyMessage;

  /// No description provided for @invitationActiveUntilRevoked.
  ///
  /// In en, this message translates to:
  /// **'Active until you revoke or change it.'**
  String get invitationActiveUntilRevoked;

  /// No description provided for @approvalRequired.
  ///
  /// In en, this message translates to:
  /// **'Approval Required'**
  String get approvalRequired;

  /// No description provided for @directJoin.
  ///
  /// In en, this message translates to:
  /// **'Direct Join'**
  String get directJoin;

  /// No description provided for @restrictedToEmail.
  ///
  /// In en, this message translates to:
  /// **'Restricted to: {email}'**
  String restrictedToEmail(String email);

  /// No description provided for @redeemedByUser.
  ///
  /// In en, this message translates to:
  /// **'Redeemed by: {user}'**
  String redeemedByUser(String user);

  /// No description provided for @generateInviteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate Invitation Code'**
  String get generateInviteDialogTitle;

  /// No description provided for @restrictToEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Restrict to Email (optional)'**
  String get restrictToEmailOptional;

  /// No description provided for @inviteeEmailHint.
  ///
  /// In en, this message translates to:
  /// **'member@example.com'**
  String get inviteeEmailHint;

  /// No description provided for @requireManagerApproval.
  ///
  /// In en, this message translates to:
  /// **'Require Manager Approval'**
  String get requireManagerApproval;

  /// No description provided for @requireManagerApprovalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'New member stays pending until approved.'**
  String get requireManagerApprovalSubtitle;

  /// No description provided for @unableToLoadInvitations.
  ///
  /// In en, this message translates to:
  /// **'Unable to load invitations right now.'**
  String get unableToLoadInvitations;

  /// No description provided for @unableToLoadOlderInvitations.
  ///
  /// In en, this message translates to:
  /// **'Unable to load older invitations.'**
  String get unableToLoadOlderInvitations;

  /// No description provided for @generatingInvitation.
  ///
  /// In en, this message translates to:
  /// **'Generating invitation...'**
  String get generatingInvitation;

  /// No description provided for @invitationCodeGenerated.
  ///
  /// In en, this message translates to:
  /// **'Invitation code generated.'**
  String get invitationCodeGenerated;

  /// No description provided for @unableToGenerateInvitation.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate invitation.'**
  String get unableToGenerateInvitation;

  /// No description provided for @invitationCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invitation code copied.'**
  String get invitationCodeCopied;

  /// No description provided for @revokingInvitation.
  ///
  /// In en, this message translates to:
  /// **'Revoking invitation...'**
  String get revokingInvitation;

  /// No description provided for @invitationRevoked.
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked.'**
  String get invitationRevoked;

  /// No description provided for @unableToRevokeInvitation.
  ///
  /// In en, this message translates to:
  /// **'Unable to revoke invitation.'**
  String get unableToRevokeInvitation;

  /// No description provided for @approvingMember.
  ///
  /// In en, this message translates to:
  /// **'Approving member...'**
  String get approvingMember;

  /// No description provided for @memberApproved.
  ///
  /// In en, this message translates to:
  /// **'Member approved.'**
  String get memberApproved;

  /// No description provided for @unableToApproveMember.
  ///
  /// In en, this message translates to:
  /// **'Unable to approve member.'**
  String get unableToApproveMember;

  /// No description provided for @rejectingRequest.
  ///
  /// In en, this message translates to:
  /// **'Rejecting request...'**
  String get rejectingRequest;

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Membership request rejected.'**
  String get requestRejected;

  /// No description provided for @unableToRejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Unable to reject request.'**
  String get unableToRejectRequest;

  /// No description provided for @refreshAnnouncementsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh announcements'**
  String get refreshAnnouncementsTooltip;

  /// No description provided for @noAnnouncementsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet'**
  String get noAnnouncementsYetTitle;

  /// No description provided for @noAnnouncementsYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Post important mess updates, bazaar notices, or house rules for everyone in your group.'**
  String get noAnnouncementsYetMessage;

  /// No description provided for @loadOlderAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Load Older Announcements'**
  String get loadOlderAnnouncements;

  /// No description provided for @postAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Post Announcement'**
  String get postAnnouncement;

  /// No description provided for @editAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Edit Announcement'**
  String get editAnnouncement;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @announcementSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Visible to everyone in your Mess Group.'**
  String get announcementSheetSubtitle;

  /// No description provided for @headlineLabel.
  ///
  /// In en, this message translates to:
  /// **'Headline'**
  String get headlineLabel;

  /// No description provided for @headlineHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Tomorrow lunch menu or gas bill update'**
  String get headlineHint;

  /// No description provided for @announcementDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Announcement Details'**
  String get announcementDetailsLabel;

  /// No description provided for @pinToTopOfBoard.
  ///
  /// In en, this message translates to:
  /// **'Pin to top of board'**
  String get pinToTopOfBoard;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @pinAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Pin announcement'**
  String get pinAnnouncement;

  /// No description provided for @unpinAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Unpin announcement'**
  String get unpinAnnouncement;

  /// No description provided for @deleteAnnouncementTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete announcement?'**
  String get deleteAnnouncementTitle;

  /// No description provided for @deleteAnnouncementMessage.
  ///
  /// In en, this message translates to:
  /// **'This announcement and its replies will be removed.'**
  String get deleteAnnouncementMessage;

  /// No description provided for @replyToAnnouncementTitle.
  ///
  /// In en, this message translates to:
  /// **'Reply to Announcement'**
  String get replyToAnnouncementTitle;

  /// No description provided for @yourReplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Your Reply'**
  String get yourReplyLabel;

  /// No description provided for @yourReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a reply for the group...'**
  String get yourReplyHint;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send Reply'**
  String get sendReply;

  /// No description provided for @defaultAnnouncementTitle.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get defaultAnnouncementTitle;

  /// No description provided for @announcementPosted.
  ///
  /// In en, this message translates to:
  /// **'Announcement posted.'**
  String get announcementPosted;

  /// No description provided for @announcementUpdated.
  ///
  /// In en, this message translates to:
  /// **'Announcement updated.'**
  String get announcementUpdated;

  /// No description provided for @unableToSaveAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Unable to save announcement right now.'**
  String get unableToSaveAnnouncement;

  /// No description provided for @replyPosted.
  ///
  /// In en, this message translates to:
  /// **'Reply posted.'**
  String get replyPosted;

  /// No description provided for @unableToPostReply.
  ///
  /// In en, this message translates to:
  /// **'Unable to post reply right now.'**
  String get unableToPostReply;

  /// No description provided for @announcementPinned.
  ///
  /// In en, this message translates to:
  /// **'Announcement pinned.'**
  String get announcementPinned;

  /// No description provided for @announcementUnpinned.
  ///
  /// In en, this message translates to:
  /// **'Announcement unpinned.'**
  String get announcementUnpinned;

  /// No description provided for @unableToUpdatePinStatus.
  ///
  /// In en, this message translates to:
  /// **'Unable to update pin status.'**
  String get unableToUpdatePinStatus;

  /// No description provided for @announcementRemoved.
  ///
  /// In en, this message translates to:
  /// **'Announcement removed.'**
  String get announcementRemoved;

  /// No description provided for @unableToDeleteAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Unable to delete announcement right now.'**
  String get unableToDeleteAnnouncement;

  /// No description provided for @unableToLoadAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Unable to load announcements right now.'**
  String get unableToLoadAnnouncements;

  /// No description provided for @unableToLoadOlderAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Unable to load older announcements.'**
  String get unableToLoadOlderAnnouncements;

  /// No description provided for @profileEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileEyebrow;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @cloudWorkspaceEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Cloud Workspace'**
  String get cloudWorkspaceEyebrow;

  /// No description provided for @messGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Mess Group'**
  String get messGroupTitle;

  /// No description provided for @createCloudGroupMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your cloud mess group to manage members and settings.'**
  String get createCloudGroupMessage;

  /// No description provided for @askManagerForInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Ask your Mess Manager to invite or approve your account.'**
  String get askManagerForInviteMessage;

  /// No description provided for @activeGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Active Group'**
  String get activeGroupLabel;

  /// No description provided for @membersAndCurrencyMeta.
  ///
  /// In en, this message translates to:
  /// **'Members: {count} · Currency: {currency}'**
  String membersAndCurrencyMeta(String count, String currency);

  /// No description provided for @inviteCodeDisplay.
  ///
  /// In en, this message translates to:
  /// **'Invite Code: {code}'**
  String inviteCodeDisplay(String code);

  /// No description provided for @copyInviteCodeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Copy Invite Code'**
  String get copyInviteCodeTooltip;

  /// No description provided for @editGroupSettings.
  ///
  /// In en, this message translates to:
  /// **'Edit Group Settings'**
  String get editGroupSettings;

  /// No description provided for @transferManagerRole.
  ///
  /// In en, this message translates to:
  /// **'Transfer Manager Role'**
  String get transferManagerRole;

  /// No description provided for @developedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed by Shahria'**
  String get developedBy;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 2.5'**
  String get appVersion;

  /// No description provided for @noEligibleMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'No Eligible Members'**
  String get noEligibleMembersTitle;

  /// No description provided for @noEligibleMembersMessage.
  ///
  /// In en, this message translates to:
  /// **'Only active members who joined with a registered app account can become Manager. Share your invite code so members can join first.'**
  String get noEligibleMembersMessage;

  /// No description provided for @transferManagerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an active registered member to manage {groupName}. You will stay in the group as a regular Member.'**
  String transferManagerSubtitle(String groupName);

  /// No description provided for @transferManagerConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Manager Role?'**
  String get transferManagerConfirmTitle;

  /// No description provided for @transferManagerConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Transfer management of \"{groupName}\" to {memberName}? You will remain a regular Member with all your meal and payment history intact, and {memberName} will have full Manager control.'**
  String transferManagerConfirmMessage(String groupName, String memberName);

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will be returned to the sign-in screen. Local data stored on this device will remain intact.'**
  String get signOutConfirmMessage;

  /// No description provided for @groupNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupNameLabel;

  /// No description provided for @currencySymbolLabel.
  ///
  /// In en, this message translates to:
  /// **'Currency Symbol'**
  String get currencySymbolLabel;

  /// No description provided for @groupStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Group Status'**
  String get groupStatusLabel;

  /// No description provided for @unableToLoadEligibleMembers.
  ///
  /// In en, this message translates to:
  /// **'Unable to load eligible members right now.'**
  String get unableToLoadEligibleMembers;

  /// No description provided for @transferringManagerRole.
  ///
  /// In en, this message translates to:
  /// **'Transferring Manager role...'**
  String get transferringManagerRole;

  /// No description provided for @managerRoleTransferred.
  ///
  /// In en, this message translates to:
  /// **'Manager role transferred to {name}.'**
  String managerRoleTransferred(String name);

  /// No description provided for @unableToTransferManager.
  ///
  /// In en, this message translates to:
  /// **'Unable to transfer Manager role. Please try again.'**
  String get unableToTransferManager;

  /// No description provided for @groupNameMinLengthError.
  ///
  /// In en, this message translates to:
  /// **'Group name must be at least 2 characters.'**
  String get groupNameMinLengthError;

  /// No description provided for @creatingMessGroup.
  ///
  /// In en, this message translates to:
  /// **'Creating mess group...'**
  String get creatingMessGroup;

  /// No description provided for @messGroupCreated.
  ///
  /// In en, this message translates to:
  /// **'Mess group created successfully.'**
  String get messGroupCreated;

  /// No description provided for @unableToCreateGroup.
  ///
  /// In en, this message translates to:
  /// **'Unable to create mess group. Please try again.'**
  String get unableToCreateGroup;

  /// No description provided for @updatingGroup.
  ///
  /// In en, this message translates to:
  /// **'Updating group...'**
  String get updatingGroup;

  /// No description provided for @messGroupUpdated.
  ///
  /// In en, this message translates to:
  /// **'Mess group updated.'**
  String get messGroupUpdated;

  /// No description provided for @unableToUpdateGroup.
  ///
  /// In en, this message translates to:
  /// **'Unable to update group. Please try again.'**
  String get unableToUpdateGroup;

  /// No description provided for @switchingGroup.
  ///
  /// In en, this message translates to:
  /// **'Switching group...'**
  String get switchingGroup;

  /// No description provided for @activeGroupSwitched.
  ///
  /// In en, this message translates to:
  /// **'Active group switched.'**
  String get activeGroupSwitched;

  /// No description provided for @unableToSwitchGroup.
  ///
  /// In en, this message translates to:
  /// **'Unable to switch group. Please try again.'**
  String get unableToSwitchGroup;

  /// No description provided for @selectGroupBeforeMigrating.
  ///
  /// In en, this message translates to:
  /// **'Create or select a Mess Group before migrating.'**
  String get selectGroupBeforeMigrating;

  /// No description provided for @migratingData.
  ///
  /// In en, this message translates to:
  /// **'Backing up & migrating data...'**
  String get migratingData;

  /// No description provided for @alreadyMigrated.
  ///
  /// In en, this message translates to:
  /// **'Already migrated & verified in Firestore.'**
  String get alreadyMigrated;

  /// No description provided for @migrationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Migration completed and verified.'**
  String get migrationCompleted;

  /// No description provided for @migrationVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Migration verification failed.'**
  String get migrationVerificationFailed;

  /// No description provided for @migrationInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Migration interrupted. Local Hive data is untouched; you can safely retry.'**
  String get migrationInterrupted;

  /// No description provided for @preparingBackup.
  ///
  /// In en, this message translates to:
  /// **'Preparing backup...'**
  String get preparingBackup;

  /// No description provided for @saveBackupFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Save backup file'**
  String get saveBackupFileTitle;

  /// No description provided for @backupExportedTo.
  ///
  /// In en, this message translates to:
  /// **'Backup exported to {path}'**
  String backupExportedTo(String path);

  /// No description provided for @mealKhataBackupText.
  ///
  /// In en, this message translates to:
  /// **'Meal Khata backup'**
  String get mealKhataBackupText;

  /// No description provided for @restoringBackup.
  ///
  /// In en, this message translates to:
  /// **'Restoring backup...'**
  String get restoringBackup;

  /// No description provided for @invalidBackupFile.
  ///
  /// In en, this message translates to:
  /// **'The selected file is not a valid Meal Khata backup.'**
  String get invalidBackupFile;

  /// No description provided for @backupRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup restored successfully.'**
  String get backupRestoredSuccess;

  /// No description provided for @allDataWiped.
  ///
  /// In en, this message translates to:
  /// **'All data has been wiped.'**
  String get allDataWiped;

  /// No description provided for @actionFailedValidFile.
  ///
  /// In en, this message translates to:
  /// **'Action failed. Please try again with a valid file.'**
  String get actionFailedValidFile;

  /// No description provided for @onlyManagersCanPerform.
  ///
  /// In en, this message translates to:
  /// **'Only Managers can perform this action.'**
  String get onlyManagersCanPerform;

  /// No description provided for @syncErrorMembers.
  ///
  /// In en, this message translates to:
  /// **'Unable to sync members from Firestore.'**
  String get syncErrorMembers;

  /// No description provided for @syncErrorMeals.
  ///
  /// In en, this message translates to:
  /// **'Unable to sync meals from Firestore.'**
  String get syncErrorMeals;

  /// No description provided for @syncErrorDeposits.
  ///
  /// In en, this message translates to:
  /// **'Unable to sync deposits from Firestore.'**
  String get syncErrorDeposits;

  /// No description provided for @syncErrorExpenses.
  ///
  /// In en, this message translates to:
  /// **'Unable to sync expenses from Firestore.'**
  String get syncErrorExpenses;

  /// No description provided for @noDataToExportMonth.
  ///
  /// In en, this message translates to:
  /// **'No data available to export for {month}.'**
  String noDataToExportMonth(String month);

  /// No description provided for @noMealRecordsToExportMonth.
  ///
  /// In en, this message translates to:
  /// **'No meal records available to export for {month}.'**
  String noMealRecordsToExportMonth(String month);

  /// No description provided for @unableToExportPdf.
  ///
  /// In en, this message translates to:
  /// **'Unable to export PDF right now. Please try again.'**
  String get unableToExportPdf;

  /// No description provided for @errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get errInvalidEmail;

  /// No description provided for @errWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password. Please try again.'**
  String get errWrongCredentials;

  /// No description provided for @errUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email address.'**
  String get errUserNotFound;

  /// No description provided for @errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account is already registered with this email.'**
  String get errEmailInUse;

  /// No description provided for @errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Use at least 6 characters.'**
  String get errWeakPassword;

  /// No description provided for @errNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your internet connection and try again.'**
  String get errNetwork;

  /// No description provided for @errUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errUserDisabled;

  /// No description provided for @errTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errTooManyRequests;

  /// No description provided for @errOperationNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Email and password sign-in is currently disabled.'**
  String get errOperationNotAllowed;

  /// No description provided for @errRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to complete this action.'**
  String get errRequiresRecentLogin;

  /// No description provided for @errPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied. Please check your permissions and try again.'**
  String get errPermissionDenied;

  /// No description provided for @errAuthUnknown.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get errAuthUnknown;

  /// No description provided for @errRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to complete the request. Please try again.'**
  String get errRequestFailed;

  /// No description provided for @errUnauthenticated.
  ///
  /// In en, this message translates to:
  /// **'Please sign in first.'**
  String get errUnauthenticated;

  /// No description provided for @errNoActiveGroup.
  ///
  /// In en, this message translates to:
  /// **'No active mess group selected.'**
  String get errNoActiveGroup;

  /// No description provided for @errFirebaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cloud service is currently unavailable.'**
  String get errFirebaseUnavailable;

  /// No description provided for @errAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You already have a membership record in this group.'**
  String get errAlreadyMember;

  /// No description provided for @errInvalidInvitation.
  ///
  /// In en, this message translates to:
  /// **'Invalid invitation code.'**
  String get errInvalidInvitation;

  /// No description provided for @errInvitationRevoked.
  ///
  /// In en, this message translates to:
  /// **'This invitation has been revoked.'**
  String get errInvitationRevoked;

  /// No description provided for @errInvitationAlreadyUsed.
  ///
  /// In en, this message translates to:
  /// **'This invitation code has already been redeemed.'**
  String get errInvitationAlreadyUsed;

  /// No description provided for @errInvitationExpired.
  ///
  /// In en, this message translates to:
  /// **'This invitation code has expired.'**
  String get errInvitationExpired;

  /// No description provided for @errCannotTransferToSelf.
  ///
  /// In en, this message translates to:
  /// **'You are already the Manager of this group.'**
  String get errCannotTransferToSelf;

  /// No description provided for @errInvalidTransfer.
  ///
  /// In en, this message translates to:
  /// **'Please select a valid member for Manager transfer.'**
  String get errInvalidTransfer;

  /// No description provided for @errInvalidTarget.
  ///
  /// In en, this message translates to:
  /// **'Only an active group member can become the new Manager.'**
  String get errInvalidTarget;

  /// No description provided for @errAlreadyManager.
  ///
  /// In en, this message translates to:
  /// **'Selected member is already a Manager.'**
  String get errAlreadyManager;

  /// No description provided for @errUnregisteredMember.
  ///
  /// In en, this message translates to:
  /// **'Only a member with a registered app account can become Manager.'**
  String get errUnregisteredMember;

  /// No description provided for @errLastManager.
  ///
  /// In en, this message translates to:
  /// **'A group must retain at least one active Manager.'**
  String get errLastManager;

  /// No description provided for @errCannotRemoveSelf.
  ///
  /// In en, this message translates to:
  /// **'Managers cannot remove themselves directly.'**
  String get errCannotRemoveSelf;

  /// No description provided for @errNotFound.
  ///
  /// In en, this message translates to:
  /// **'Requested record was not found.'**
  String get errNotFound;

  /// No description provided for @errInvalidState.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be completed in the current state.'**
  String get errInvalidState;

  /// No description provided for @errAlreadyRedeemed.
  ///
  /// In en, this message translates to:
  /// **'Redeemed invitations cannot be revoked.'**
  String get errAlreadyRedeemed;

  /// No description provided for @errCodeGenerationFailed.
  ///
  /// In en, this message translates to:
  /// **'Unable to generate a unique 4-digit code. Please try again.'**
  String get errCodeGenerationFailed;

  /// No description provided for @errDuplicateMember.
  ///
  /// In en, this message translates to:
  /// **'A member with this name already exists.'**
  String get errDuplicateMember;

  /// No description provided for @errInvalidMember.
  ///
  /// In en, this message translates to:
  /// **'Member name is required.'**
  String get errInvalidMember;

  /// No description provided for @errDuplicateCategory.
  ///
  /// In en, this message translates to:
  /// **'This category already exists.'**
  String get errDuplicateCategory;

  /// No description provided for @errInvalidCategory.
  ///
  /// In en, this message translates to:
  /// **'Category name is required.'**
  String get errInvalidCategory;

  /// No description provided for @errLastCategory.
  ///
  /// In en, this message translates to:
  /// **'At least one expense category is required.'**
  String get errLastCategory;

  /// No description provided for @errInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero.'**
  String get errInvalidAmount;

  /// No description provided for @errInvalidDeposit.
  ///
  /// In en, this message translates to:
  /// **'Please check the deposit details and try again.'**
  String get errInvalidDeposit;

  /// No description provided for @errInvalidExpense.
  ///
  /// In en, this message translates to:
  /// **'Please check the expense details and try again.'**
  String get errInvalidExpense;

  /// No description provided for @errInvalidMeal.
  ///
  /// In en, this message translates to:
  /// **'Member and date are required for a meal entry.'**
  String get errInvalidMeal;

  /// No description provided for @errInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Please select a valid date.'**
  String get errInvalidDate;

  /// No description provided for @errMigrationInProgress.
  ///
  /// In en, this message translates to:
  /// **'A migration is already in progress.'**
  String get errMigrationInProgress;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['bn', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
