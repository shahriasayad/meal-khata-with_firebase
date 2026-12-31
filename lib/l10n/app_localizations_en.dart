// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Meal Khata';

  @override
  String get appTitleUpper => 'MEAL KHATA';

  @override
  String get loading => 'Loading...';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get ok => 'OK';

  @override
  String get retry => 'Retry';

  @override
  String get refresh => 'Refresh';

  @override
  String get reset => 'Reset';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get clearFilter => 'Clear Filter';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get create => 'Create';

  @override
  String get transfer => 'Transfer';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get revoke => 'Revoke';

  @override
  String get generate => 'Generate';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get reply => 'Reply';

  @override
  String replyWithCount(String count) {
    return 'Reply ($count)';
  }

  @override
  String get you => 'You';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get all => 'All';

  @override
  String get due => 'Due';

  @override
  String get advance => 'Advance';

  @override
  String get settled => 'Settled';

  @override
  String dueWithAmount(String currency, String amount) {
    return 'Due $currency$amount';
  }

  @override
  String advanceWithAmount(String currency, String amount) {
    return 'Advance $currency$amount';
  }

  @override
  String get roleManager => 'Manager';

  @override
  String get roleMember => 'Member';

  @override
  String get signedInUser => 'Signed-in User';

  @override
  String get formerMember => 'Former Member';

  @override
  String get messMember => 'Mess Member';

  @override
  String get messGroupDefaultName => 'Mess Group';

  @override
  String get mealKhataWorkspace => 'Meal Khata Workspace';

  @override
  String get statusActive => 'Active';

  @override
  String get statusInactive => 'Inactive';

  @override
  String get statusArchived => 'Archived';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusRedeemed => 'Redeemed';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusRevoked => 'Revoked';

  @override
  String get categoryGroceries => 'Groceries';

  @override
  String get categoryGas => 'Gas';

  @override
  String get categoryUtilities => 'Utilities';

  @override
  String get categoryMiscellaneous => 'Miscellaneous';

  @override
  String get previousMonthTooltip => 'Previous month';

  @override
  String get nextMonthTooltip => 'Next month';

  @override
  String get invalidMonth => 'Invalid Month';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navMeals => 'Meals';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navMenu => 'Menu';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSubtitle => 'Choose your preferred display language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageEnglishSubtitle => 'English (Default)';

  @override
  String get languageBangla => 'বাংলা';

  @override
  String get languageBanglaSubtitle => 'Bangla';

  @override
  String get languageChangedEnglish => 'Language switched to English.';

  @override
  String get languageChangedBangla => 'ভাষা বাংলায় পরিবর্তন করা হয়েছে।';

  @override
  String get welcomeTitle => 'Welcome to Meal Khata';

  @override
  String get welcomeSubtitle => 'Sign in to manage your mess meals & expenses';

  @override
  String get emailLabel => 'Email';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get forgotPasswordQuestion => 'Forgot password?';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get createAccount => 'Create Account';

  @override
  String get createManagerAccount => 'Create Manager Account';

  @override
  String get createMessGroup => 'Create Mess Group';

  @override
  String get joinMealKhata => 'Join Meal Khata';

  @override
  String get registerManagerSubtitle =>
      'Register as Manager to create a new Mess Group';

  @override
  String get registerMemberSubtitle =>
      'Register as Member with your group invitation code';

  @override
  String get messGroupNameLabel => 'Mess Group Name';

  @override
  String get messGroupNameHint => 'e.g. North Mess';

  @override
  String get invitationCodeLabel => 'Invitation Code';

  @override
  String get invitationCodeHint => '4-digit code (e.g. 1234)';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordTitle => 'Forgot Password?';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email address and we will send you a password reset link.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get backToSignIn => 'Back to Sign In';

  @override
  String get groupAccessTitle => 'Group Access';

  @override
  String get awaitingApprovalTitle => 'Awaiting Manager Approval';

  @override
  String get awaitingApprovalSubtitle =>
      'Your invitation was redeemed and your membership request is pending approval from your Mess Manager.';

  @override
  String get pendingApprovalBadge => 'Pending Approval';

  @override
  String get joinMessGroupTitle => 'Join a Mess Group';

  @override
  String get joinMessGroupSubtitle =>
      'Enter a valid 4-digit invitation code from your Mess Manager to join your group.';

  @override
  String get checkApprovalStatus => 'Check Approval Status';

  @override
  String get joinGroup => 'Join Group';

  @override
  String get validationNameRequired => 'Please enter your full name.';

  @override
  String get validationNameMinLength => 'Name must be at least 2 characters.';

  @override
  String get validationEmailRequired => 'Please enter your email address.';

  @override
  String get validationEmailInvalid => 'Please enter a valid email address.';

  @override
  String get validationLoginPasswordRequired => 'Please enter your password.';

  @override
  String get validationPasswordRequired => 'Please enter a password.';

  @override
  String get validationPasswordMinLength =>
      'Password must be at least 6 characters.';

  @override
  String get validationConfirmPasswordRequired =>
      'Please confirm your password.';

  @override
  String get validationPasswordsDoNotMatch => 'Passwords do not match.';

  @override
  String get validationInviteCodeRequired =>
      'Please enter a valid invitation code.';

  @override
  String get validationInviteCodeFormat =>
      'Enter a valid 4-digit invitation code.';

  @override
  String get validationGroupNameRequired => 'Mess group name is required.';

  @override
  String get validationGroupNameMinLength =>
      'Mess group name must be at least 2 characters.';

  @override
  String get validationCompleteRequiredFields =>
      'Please complete all required fields.';

  @override
  String get validationCheckSignInDetails =>
      'Please check your sign-in details.';

  @override
  String get validationValidAmount => 'Enter a valid amount';

  @override
  String get validationSelectCategory => 'Select a category.';

  @override
  String get validationAddMembersFirst => 'Add members first.';

  @override
  String get validationAddMembersInMenuFirst =>
      'Please add members in Menu first.';

  @override
  String get validationSelectMember => 'Select a member.';

  @override
  String get validationEnterMemberName => 'Please enter a member name.';

  @override
  String get validationEnterCategoryName => 'Please enter a category name.';

  @override
  String get validationEnterHeadlineOrMessage =>
      'Please enter a headline or message.';

  @override
  String get validationWriteReplyFirst => 'Please write a reply first.';

  @override
  String get msgSignedInSuccess => 'Signed in successfully.';

  @override
  String get msgSignedOutSuccess => 'Signed out successfully.';

  @override
  String get msgSignOutFailed =>
      'Unable to sign out right now. Please try again.';

  @override
  String get msgSigningOut => 'Signing out...';

  @override
  String get msgManagerAccountCreated =>
      'Manager account & mess group created.';

  @override
  String get msgAccountCreatedPending =>
      'Account created. Waiting for Manager approval.';

  @override
  String get msgAccountCreatedSuccess => 'Account created successfully.';

  @override
  String get msgCreateAccountFailed =>
      'Unable to create account. Please try again.';

  @override
  String msgPasswordResetSent(String email) {
    return 'Password reset instructions have been sent to $email.';
  }

  @override
  String get msgPasswordResetFailed =>
      'Unable to send password reset email. Please try again.';

  @override
  String get msgInviteRedeemedPending =>
      'Invitation redeemed. Waiting for Manager approval.';

  @override
  String get msgJoinedGroupSuccess => 'Joined mess group successfully.';

  @override
  String get msgRedeemInviteFailed =>
      'Unable to redeem invitation code. Please try again.';

  @override
  String get msgMembershipApproved => 'Membership approved!';

  @override
  String get msgStillAwaitingApproval => 'Still awaiting Manager approval.';

  @override
  String get msgMembershipNotApproved => 'Membership request was not approved.';

  @override
  String get monthlySummaryTooltip => 'Monthly Summary';

  @override
  String get currentMealRate => 'CURRENT MEAL RATE';

  @override
  String get perMeal => '/ meal';

  @override
  String get shortfall => 'Shortfall';

  @override
  String get surplus => 'Surplus';

  @override
  String get balanced => 'Balanced';

  @override
  String collectedAmount(String currency, String amount) {
    return 'Collected $currency$amount';
  }

  @override
  String spentAmount(String currency, String amount) {
    return 'Spent $currency$amount';
  }

  @override
  String get totalMeals => 'Total Meals';

  @override
  String get totalPaid => 'Total Paid';

  @override
  String get messFund => 'Mess Fund';

  @override
  String get spending => 'Spending';

  @override
  String get noBillsLoggedThisMonth => 'No bills logged this month yet.';

  @override
  String mealsCountLabel(String count) {
    return '$count meals';
  }

  @override
  String get logDailySheet => 'Log daily sheet';

  @override
  String get deposits => 'Deposits';

  @override
  String dueCountLabel(String count) {
    return '$count due';
  }

  @override
  String get allClear => 'All clear';

  @override
  String get collectAndTrack => 'Collect & track';

  @override
  String get monthlySettlementEyebrow => 'Monthly Settlement';

  @override
  String get memberBreakdownTitle => 'Member Breakdown';

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'members',
      one: 'member',
    );
    return '$count $_temp0';
  }

  @override
  String membersCountFormatted(String count) {
    return '$count members';
  }

  @override
  String memberCountSingle(String count) {
    return '$count member';
  }

  @override
  String get noMembersYet => 'No members yet';

  @override
  String get noMembersDashboardMessage =>
      'Add members from Menu to start tracking meals and balances.';

  @override
  String get noMembersMatchFilter => 'No members match this settlement filter.';

  @override
  String memberBreakdownSubtitle(
    String meals,
    String currency,
    String cost,
    String paid,
  ) {
    return '$meals meals · Cost $currency$cost · Paid $currency$paid';
  }

  @override
  String get paymentCoverage => 'Payment Coverage';

  @override
  String get mealCost => 'Meal Cost';

  @override
  String get summary => 'Summary';

  @override
  String get collectDue => 'Collect Due';

  @override
  String get recordDeposit => 'Record Deposit';

  @override
  String get payments => 'Payments';

  @override
  String get mealEntryTitle => 'Meal Entry';

  @override
  String get pickDateTooltip => 'Pick date';

  @override
  String get allPlusOne => 'All +1';

  @override
  String get copyPrev => 'Copy Prev';

  @override
  String get noMembersMealsMessage =>
      'Add members from Menu before recording daily meals.';

  @override
  String monthMealsMeta(String meals) {
    return 'Month: $meals meals';
  }

  @override
  String decreaseMealsTooltip(String name) {
    return 'Decrease meals for $name';
  }

  @override
  String increaseMealsTooltip(String name) {
    return 'Increase meals for $name';
  }

  @override
  String get zeroMeals => '0 meals';

  @override
  String estCostAndActiveDiners(
    String currency,
    String cost,
    String active,
    String total,
  ) {
    return 'Est. $currency$cost · $active/$total active';
  }

  @override
  String activeDinersMeta(String active, String total) {
    return '$active/$total active diners';
  }

  @override
  String get saveMeals => 'Save Meals';

  @override
  String get savingMeals => 'Saving meals...';

  @override
  String mealsSavedForDate(String date) {
    return 'Meals saved for $date.';
  }

  @override
  String get noMealChangesToSave => 'No meal changes to save.';

  @override
  String get unableToSaveMeals =>
      'Unable to save meals. Check your connection and try again.';

  @override
  String get noPrevDayMealsFound => 'No meal records found for previous day.';

  @override
  String get copiedPrevDayMeals => 'Copied meals from previous day.';

  @override
  String get cashflowTitle => 'Cashflow';

  @override
  String shortfallWithAmount(String currency, String amount) {
    return 'Shortfall $currency$amount';
  }

  @override
  String netSurplusWithAmount(String currency, String amount) {
    return 'Net surplus $currency$amount';
  }

  @override
  String billCountSingle(String count) {
    return '$count bill';
  }

  @override
  String billCountPlural(String count) {
    return '$count bills';
  }

  @override
  String percentFunded(String percent) {
    return '$percent% funded';
  }

  @override
  String get allCategories => 'All Categories';

  @override
  String noCategoryExpensesTitle(String category) {
    return 'No \"$category\" expenses';
  }

  @override
  String get noCategoryExpensesMessage =>
      'No expenses match the selected category filter.';

  @override
  String get noExpensesThisMonthTitle => 'No expenses this month';

  @override
  String get noExpensesThisMonthMessage =>
      'Bazaar bills and kitchen expenses recorded for this month will appear here.';

  @override
  String todayDateHeading(String date) {
    return 'Today · $date';
  }

  @override
  String yesterdayDateHeading(String date) {
    return 'Yesterday · $date';
  }

  @override
  String shoppedBy(String name) {
    return 'Shopped by $name';
  }

  @override
  String get monthTotal => 'Month Total';

  @override
  String get deleteExpenseTitle => 'Delete expense?';

  @override
  String deleteExpenseMessage(String category, String currency, String amount) {
    return 'Remove \"$category\" ($currency$amount) from this month?';
  }

  @override
  String get editExpenseTooltip => 'Edit expense';

  @override
  String get deleteExpenseTooltip => 'Delete expense';

  @override
  String get logExpenseTitle => 'Log Expense';

  @override
  String get editExpenseTitle => 'Edit Expense';

  @override
  String get expenseSheetSubtitle => 'Record bazaar or kitchen spending.';

  @override
  String amountWithCurrency(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get dateLabelUpper => 'DATE';

  @override
  String get categoryLabelUpper => 'CATEGORY';

  @override
  String get shopperMemberLabelUpper => 'SHOPPER / MEMBER';

  @override
  String get memberLabel => 'Member';

  @override
  String get noteOptionalLabel => 'Note (optional)';

  @override
  String get expenseNoteHint => 'e.g. Fish, rice & vegetables';

  @override
  String get saveExpense => 'Save Expense';

  @override
  String get updateExpense => 'Update Expense';

  @override
  String get updatingExpense => 'Updating expense...';

  @override
  String get savingExpense => 'Saving expense...';

  @override
  String get expenseUpdated => 'Expense updated.';

  @override
  String get expenseAdded => 'Expense added.';

  @override
  String expenseAddedToMonth(String month) {
    return 'Expense added to $month.';
  }

  @override
  String get unableToSaveExpense =>
      'Unable to save expense. Check your connection and try again.';

  @override
  String get deletingExpense => 'Deleting expense...';

  @override
  String get expenseDeleted => 'Expense deleted.';

  @override
  String get unableToDeleteExpense =>
      'Unable to delete expense. Check your connection and try again.';

  @override
  String get allMembers => 'All Members';

  @override
  String get noMembersDepositsMessage =>
      'Add members from Menu before recording deposits.';

  @override
  String get allClearHereTitle => 'All clear here';

  @override
  String get noMembersMatchDepositFilter =>
      'No members match this deposit status filter.';

  @override
  String get collected => 'Collected';

  @override
  String get addDeposit => 'Add Deposit';

  @override
  String get addPayment => 'Add Payment';

  @override
  String paymentsMonthTitle(String month) {
    return 'Payments — $month';
  }

  @override
  String get noMembersPaymentsMessage =>
      'Add members from Menu before recording payments.';

  @override
  String get expensesLabel => 'Expenses';

  @override
  String get paidLabel => 'Paid';

  @override
  String get netDueLabel => 'Net Due';

  @override
  String paidOfEntriesSingle(
    String currency,
    String paid,
    String cost,
    String count,
  ) {
    return 'Paid $currency$paid of $currency$cost · $count entry';
  }

  @override
  String paidOfEntriesPlural(
    String currency,
    String paid,
    String cost,
    String count,
  ) {
    return 'Paid $currency$paid of $currency$cost · $count entries';
  }

  @override
  String get quickCollect => '+ Collect';

  @override
  String get noDepositsForMonth => 'No deposits recorded for this month.';

  @override
  String get editPaymentTooltip => 'Edit payment';

  @override
  String get deletePaymentTooltip => 'Delete payment';

  @override
  String get deletePaymentTitle => 'Delete payment?';

  @override
  String deletePaymentMessage(String currency, String amount) {
    return 'Remove this $currency$amount payment entry?';
  }

  @override
  String get editDepositTitle => 'Edit Deposit';

  @override
  String get depositSheetSubtitle =>
      'Credit member balance for the open month.';

  @override
  String get memberLabelUpper => 'MEMBER';

  @override
  String fillDueLabel(String currency, String amount) {
    return 'Fill due $currency$amount';
  }

  @override
  String get depositNoteHint => 'e.g. bKash transfer or cash';

  @override
  String get saveDeposit => 'Save Deposit';

  @override
  String get updateDeposit => 'Update Deposit';

  @override
  String get savingPayment => 'Saving payment...';

  @override
  String get paymentRecorded => 'Payment recorded.';

  @override
  String get unableToSavePayment =>
      'Unable to save payment. Check your connection and try again.';

  @override
  String get updatingPayment => 'Updating payment...';

  @override
  String get paymentUpdated => 'Payment updated.';

  @override
  String get unableToUpdatePayment =>
      'Unable to update payment. Check your connection and try again.';

  @override
  String get deletingPayment => 'Deleting payment...';

  @override
  String get paymentDeleted => 'Payment deleted.';

  @override
  String get unableToDeletePayment =>
      'Unable to delete payment. Check your connection and try again.';

  @override
  String get reportsAndAuditsEyebrow => 'Reports & Audits';

  @override
  String get statementsTitle => 'Statements';

  @override
  String get pdfBalanceSubtitle => 'PDF balance';

  @override
  String get mealHistoryTitle => 'Meal History';

  @override
  String get dailyMatrixSubtitle => 'Daily matrix';

  @override
  String get contributionsTitle => 'Contributions';

  @override
  String get depositLogSubtitle => 'Deposit log';

  @override
  String get workspaceEyebrow => 'Workspace';

  @override
  String get groupSetupTitle => 'Group Setup';

  @override
  String get membersTitle => 'Members';

  @override
  String get membersDirectorySubtitle => 'Roster order & participants';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get categoriesDirectorySubtitle => 'Bazaar & kitchen expense tags';

  @override
  String get invitationsTitle => 'Invitations';

  @override
  String get invitationsDirectorySubtitle => 'Join codes & pending requests';

  @override
  String get preferencesEyebrow => 'Preferences';

  @override
  String get toolsAndAccountTitle => 'Tools & Account';

  @override
  String get noticeBoardTitle => 'Notice Board';

  @override
  String get noticeBoardSubtitle => 'Announcements & replies';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Account, group & preferences';

  @override
  String summaryMonthTitle(String month) {
    return 'Summary — $month';
  }

  @override
  String get exportPdfTooltip => 'Export PDF';

  @override
  String get sharePdfTooltip => 'Share PDF';

  @override
  String get noDataYetTitle => 'No data yet';

  @override
  String get noDataSummaryMessage =>
      'Add members, meals, and expenses to generate the monthly summary.';

  @override
  String get pdfButtonLabel => 'PDF';

  @override
  String get mealRateExact => 'MEAL RATE (EXACT)';

  @override
  String get totalExpenses => 'Total Expenses';

  @override
  String get settlementSheetEyebrow => 'Settlement Sheet';

  @override
  String get perMemberSummaryTitle => 'Per Member Summary';

  @override
  String get outflowShareEyebrow => 'Outflow Share';

  @override
  String get expenseByCategoryTitle => 'Expense by Category';

  @override
  String get bazaarContributionsEyebrow => 'Bazaar Contributions';

  @override
  String get shoppingExpensesPerMemberTitle => 'Shopping Expenses per Member';

  @override
  String get mealsLabel => 'Meals';

  @override
  String get mealRateLabel => 'Meal Rate';

  @override
  String get remainingBalanceLabel => 'Remaining Balance';

  @override
  String get noMealRecordsTitle => 'No meal records';

  @override
  String get noMealRecordsMessage =>
      'No meal records were found for this month.';

  @override
  String get dateColumnHeader => 'Date';

  @override
  String get dailyTotalColumnHeader => 'Daily Total';

  @override
  String get mealRateColumnHeader => 'Meal Rate';

  @override
  String get mealCostColumnHeader => 'Meal Cost';

  @override
  String get avgMealRate => 'Avg. Meal Rate';

  @override
  String get activeDays => 'Active Days';

  @override
  String unableToLoadMealHistory(String month) {
    return 'Unable to load meal history for $month.';
  }

  @override
  String get contributionHistoryTitle => 'Contribution History';

  @override
  String get filterContributionsTooltip => 'Filter contributions';

  @override
  String get totalContribution => 'Total Contribution';

  @override
  String recordedDepositsSingle(String count) {
    return '$count recorded deposit';
  }

  @override
  String recordedDepositsPlural(String count) {
    return '$count recorded deposits';
  }

  @override
  String get allHistory => 'All History';

  @override
  String get noMatchingContributionsTitle => 'No matching contributions';

  @override
  String get noContributionsYetTitle => 'No contributions yet';

  @override
  String get noMatchingContributionsMessage =>
      'Try clearing or adjusting your active filters.';

  @override
  String get noContributionsYetMessage =>
      'Recorded member deposits will appear here.';

  @override
  String get loadOlderContributions => 'Load Older Contributions';

  @override
  String get filterContributionsTitle => 'Filter Contributions';

  @override
  String get filterContributionsSubtitle =>
      'Narrow deposits by member, month, year, or range.';

  @override
  String get monthLabel => 'Month';

  @override
  String get allMonths => 'All Months';

  @override
  String get yearLabel => 'Year';

  @override
  String get allYears => 'All Years';

  @override
  String get selectDateRange => 'Select Date Range';

  @override
  String get unableToLoadContributions =>
      'Unable to load contribution history.';

  @override
  String get unableToLoadOlderContributions =>
      'Unable to load older contributions.';

  @override
  String get invitationsAndApprovalsTitle => 'Invitations & Approvals';

  @override
  String activeCountBadge(String count) {
    return '$count active';
  }

  @override
  String get dragHandleHint => 'Drag handle to set roster order';

  @override
  String get noMembersRosterMessage =>
      'Add your mess members to track daily meals and balances.';

  @override
  String get addMember => 'Add Member';

  @override
  String get editMember => 'Edit Member';

  @override
  String get deleteMemberTitle => 'Delete Member?';

  @override
  String deleteMemberFirestoreMessage(String name) {
    return 'Remove \"$name\" from the active roster? Past meal, deposit, and expense records will remain preserved for historical accuracy.';
  }

  @override
  String deleteMemberLocalMessage(String name) {
    return 'Remove \"$name\"? All meal and payment records for this member will also be removed.';
  }

  @override
  String editNamedTooltip(String name) {
    return 'Edit $name';
  }

  @override
  String deleteNamedTooltip(String name) {
    return 'Delete $name';
  }

  @override
  String get nameLabel => 'Name';

  @override
  String get memberFullNameHint => 'Member full name';

  @override
  String get memberAdded => 'Member added.';

  @override
  String get unableToAddMember => 'Unable to add member right now.';

  @override
  String get memberUpdated => 'Member updated.';

  @override
  String get unableToUpdateMember => 'Unable to update member right now.';

  @override
  String get transferBeforeRemovingManager =>
      'Transfer the Manager role before removing the Manager.';

  @override
  String get memberRemoved => 'Member removed.';

  @override
  String get unableToRemoveMember => 'Unable to remove member right now.';

  @override
  String get unableToSaveMemberOrder => 'Unable to save new member order.';

  @override
  String categoriesCountSubtitle(String count) {
    return '$count expense tags used for bazaar & kitchen bills.';
  }

  @override
  String get noCategoriesYetTitle => 'No categories yet';

  @override
  String get noCategoriesYetMessage =>
      'Create categories like Bazaar, Gas, or Rice to organize mess expenses.';

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String deleteCategoryMessage(String name) {
    return 'Remove \"$name\" from expense categories?';
  }

  @override
  String get addCategory => 'Add Category';

  @override
  String get categoryNameLabel => 'Category Name';

  @override
  String get categoryNameHint => 'e.g. Daily Bazaar';

  @override
  String get categoryAdded => 'Category added.';

  @override
  String get unableToAddCategory => 'Unable to add category right now.';

  @override
  String get categoryRemoved => 'Category removed.';

  @override
  String get unableToRemoveCategory => 'Unable to remove category right now.';

  @override
  String get managerAccessRequiredTitle => 'Manager access required';

  @override
  String get managerAccessRequiredMessage =>
      'Only Managers can manage invitations and approvals.';

  @override
  String get pendingApprovalsTitle => 'Pending Approvals';

  @override
  String waitingCountSubtitle(String count) {
    return '$count waiting';
  }

  @override
  String get noPendingRequests => 'No pending membership requests.';

  @override
  String get invitationCodesTitle => 'Invitation Codes';

  @override
  String totalCountSubtitle(String count) {
    return '$count total';
  }

  @override
  String get noInvitationsYetTitle => 'No invitations yet';

  @override
  String get noInvitationsYetMessage =>
      'Generate a 4-digit code below to invite new members to your group.';

  @override
  String get loadOlderInvitations => 'Load Older Invitations';

  @override
  String get newInvite => 'New Invite';

  @override
  String get invitationCodeReadyTitle => 'Invitation Code Ready';

  @override
  String get invitationCodeReadyMessage =>
      'Share this 4-digit code with members to join your mess group. It stays active until you revoke it.';

  @override
  String get invitationActiveUntilRevoked =>
      'Active until you revoke or change it.';

  @override
  String get approvalRequired => 'Approval Required';

  @override
  String get directJoin => 'Direct Join';

  @override
  String restrictedToEmail(String email) {
    return 'Restricted to: $email';
  }

  @override
  String redeemedByUser(String user) {
    return 'Redeemed by: $user';
  }

  @override
  String get generateInviteDialogTitle => 'Generate Invitation Code';

  @override
  String get restrictToEmailOptional => 'Restrict to Email (optional)';

  @override
  String get inviteeEmailHint => 'member@example.com';

  @override
  String get requireManagerApproval => 'Require Manager Approval';

  @override
  String get requireManagerApprovalSubtitle =>
      'New member stays pending until approved.';

  @override
  String get unableToLoadInvitations => 'Unable to load invitations right now.';

  @override
  String get unableToLoadOlderInvitations =>
      'Unable to load older invitations.';

  @override
  String get generatingInvitation => 'Generating invitation...';

  @override
  String get invitationCodeGenerated => 'Invitation code generated.';

  @override
  String get unableToGenerateInvitation => 'Unable to generate invitation.';

  @override
  String get invitationCodeCopied => 'Invitation code copied.';

  @override
  String get revokingInvitation => 'Revoking invitation...';

  @override
  String get invitationRevoked => 'Invitation revoked.';

  @override
  String get unableToRevokeInvitation => 'Unable to revoke invitation.';

  @override
  String get approvingMember => 'Approving member...';

  @override
  String get memberApproved => 'Member approved.';

  @override
  String get unableToApproveMember => 'Unable to approve member.';

  @override
  String get rejectingRequest => 'Rejecting request...';

  @override
  String get requestRejected => 'Membership request rejected.';

  @override
  String get unableToRejectRequest => 'Unable to reject request.';

  @override
  String get refreshAnnouncementsTooltip => 'Refresh announcements';

  @override
  String get noAnnouncementsYetTitle => 'No announcements yet';

  @override
  String get noAnnouncementsYetMessage =>
      'Post important mess updates, bazaar notices, or house rules for everyone in your group.';

  @override
  String get loadOlderAnnouncements => 'Load Older Announcements';

  @override
  String get postAnnouncement => 'Post Announcement';

  @override
  String get editAnnouncement => 'Edit Announcement';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get announcementSheetSubtitle =>
      'Visible to everyone in your Mess Group.';

  @override
  String get headlineLabel => 'Headline';

  @override
  String get headlineHint => 'e.g. Tomorrow lunch menu or gas bill update';

  @override
  String get announcementDetailsLabel => 'Announcement Details';

  @override
  String get pinToTopOfBoard => 'Pin to top of board';

  @override
  String get pinned => 'Pinned';

  @override
  String get pinAnnouncement => 'Pin announcement';

  @override
  String get unpinAnnouncement => 'Unpin announcement';

  @override
  String get deleteAnnouncementTitle => 'Delete announcement?';

  @override
  String get deleteAnnouncementMessage =>
      'This announcement and its replies will be removed.';

  @override
  String get replyToAnnouncementTitle => 'Reply to Announcement';

  @override
  String get yourReplyLabel => 'Your Reply';

  @override
  String get yourReplyHint => 'Write a reply for the group...';

  @override
  String get sendReply => 'Send Reply';

  @override
  String get defaultAnnouncementTitle => 'Announcement';

  @override
  String get announcementPosted => 'Announcement posted.';

  @override
  String get announcementUpdated => 'Announcement updated.';

  @override
  String get unableToSaveAnnouncement =>
      'Unable to save announcement right now.';

  @override
  String get replyPosted => 'Reply posted.';

  @override
  String get unableToPostReply => 'Unable to post reply right now.';

  @override
  String get announcementPinned => 'Announcement pinned.';

  @override
  String get announcementUnpinned => 'Announcement unpinned.';

  @override
  String get unableToUpdatePinStatus => 'Unable to update pin status.';

  @override
  String get announcementRemoved => 'Announcement removed.';

  @override
  String get unableToDeleteAnnouncement =>
      'Unable to delete announcement right now.';

  @override
  String get unableToLoadAnnouncements =>
      'Unable to load announcements right now.';

  @override
  String get unableToLoadOlderAnnouncements =>
      'Unable to load older announcements.';

  @override
  String get profileEyebrow => 'Profile';

  @override
  String get accountTitle => 'Account';

  @override
  String get cloudWorkspaceEyebrow => 'Cloud Workspace';

  @override
  String get messGroupTitle => 'Mess Group';

  @override
  String get createCloudGroupMessage =>
      'Create your cloud mess group to manage members and settings.';

  @override
  String get askManagerForInviteMessage =>
      'Ask your Mess Manager to invite or approve your account.';

  @override
  String get activeGroupLabel => 'Active Group';

  @override
  String membersAndCurrencyMeta(String count, String currency) {
    return 'Members: $count · Currency: $currency';
  }

  @override
  String inviteCodeDisplay(String code) {
    return 'Invite Code: $code';
  }

  @override
  String get copyInviteCodeTooltip => 'Copy Invite Code';

  @override
  String get editGroupSettings => 'Edit Group Settings';

  @override
  String get transferManagerRole => 'Transfer Manager Role';

  @override
  String get developedBy => 'Developed by Shahria';

  @override
  String get appVersion => 'Version 2.5';

  @override
  String get noEligibleMembersTitle => 'No Eligible Members';

  @override
  String get noEligibleMembersMessage =>
      'Only active members who joined with a registered app account can become Manager. Share your invite code so members can join first.';

  @override
  String transferManagerSubtitle(String groupName) {
    return 'Choose an active registered member to manage $groupName. You will stay in the group as a regular Member.';
  }

  @override
  String get transferManagerConfirmTitle => 'Transfer Manager Role?';

  @override
  String transferManagerConfirmMessage(String groupName, String memberName) {
    return 'Transfer management of \"$groupName\" to $memberName? You will remain a regular Member with all your meal and payment history intact, and $memberName will have full Manager control.';
  }

  @override
  String get signOutConfirmTitle => 'Sign Out?';

  @override
  String get signOutConfirmMessage =>
      'You will be returned to the sign-in screen. Local data stored on this device will remain intact.';

  @override
  String get groupNameLabel => 'Group Name';

  @override
  String get currencySymbolLabel => 'Currency Symbol';

  @override
  String get groupStatusLabel => 'Group Status';

  @override
  String get unableToLoadEligibleMembers =>
      'Unable to load eligible members right now.';

  @override
  String get transferringManagerRole => 'Transferring Manager role...';

  @override
  String managerRoleTransferred(String name) {
    return 'Manager role transferred to $name.';
  }

  @override
  String get unableToTransferManager =>
      'Unable to transfer Manager role. Please try again.';

  @override
  String get groupNameMinLengthError =>
      'Group name must be at least 2 characters.';

  @override
  String get creatingMessGroup => 'Creating mess group...';

  @override
  String get messGroupCreated => 'Mess group created successfully.';

  @override
  String get unableToCreateGroup =>
      'Unable to create mess group. Please try again.';

  @override
  String get updatingGroup => 'Updating group...';

  @override
  String get messGroupUpdated => 'Mess group updated.';

  @override
  String get unableToUpdateGroup => 'Unable to update group. Please try again.';

  @override
  String get switchingGroup => 'Switching group...';

  @override
  String get activeGroupSwitched => 'Active group switched.';

  @override
  String get unableToSwitchGroup => 'Unable to switch group. Please try again.';

  @override
  String get selectGroupBeforeMigrating =>
      'Create or select a Mess Group before migrating.';

  @override
  String get migratingData => 'Backing up & migrating data...';

  @override
  String get alreadyMigrated => 'Already migrated & verified in Firestore.';

  @override
  String get migrationCompleted => 'Migration completed and verified.';

  @override
  String get migrationVerificationFailed => 'Migration verification failed.';

  @override
  String get migrationInterrupted =>
      'Migration interrupted. Local Hive data is untouched; you can safely retry.';

  @override
  String get preparingBackup => 'Preparing backup...';

  @override
  String get saveBackupFileTitle => 'Save backup file';

  @override
  String backupExportedTo(String path) {
    return 'Backup exported to $path';
  }

  @override
  String get mealKhataBackupText => 'Meal Khata backup';

  @override
  String get restoringBackup => 'Restoring backup...';

  @override
  String get invalidBackupFile =>
      'The selected file is not a valid Meal Khata backup.';

  @override
  String get backupRestoredSuccess => 'Backup restored successfully.';

  @override
  String get allDataWiped => 'All data has been wiped.';

  @override
  String get actionFailedValidFile =>
      'Action failed. Please try again with a valid file.';

  @override
  String get onlyManagersCanPerform => 'Only Managers can perform this action.';

  @override
  String get syncErrorMembers => 'Unable to sync members from Firestore.';

  @override
  String get syncErrorMeals => 'Unable to sync meals from Firestore.';

  @override
  String get syncErrorDeposits => 'Unable to sync deposits from Firestore.';

  @override
  String get syncErrorExpenses => 'Unable to sync expenses from Firestore.';

  @override
  String noDataToExportMonth(String month) {
    return 'No data available to export for $month.';
  }

  @override
  String noMealRecordsToExportMonth(String month) {
    return 'No meal records available to export for $month.';
  }

  @override
  String get unableToExportPdf =>
      'Unable to export PDF right now. Please try again.';

  @override
  String get errInvalidEmail => 'Please enter a valid email address.';

  @override
  String get errWrongCredentials =>
      'Incorrect email or password. Please try again.';

  @override
  String get errUserNotFound => 'No account found with this email address.';

  @override
  String get errEmailInUse =>
      'An account is already registered with this email.';

  @override
  String get errWeakPassword =>
      'Password is too weak. Use at least 6 characters.';

  @override
  String get errNetwork =>
      'Network error. Please check your internet connection and try again.';

  @override
  String get errUserDisabled => 'This account has been disabled.';

  @override
  String get errTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errOperationNotAllowed =>
      'Email and password sign-in is currently disabled.';

  @override
  String get errRequiresRecentLogin =>
      'Please sign in again to complete this action.';

  @override
  String get errPermissionDenied =>
      'Access denied. Please check your permissions and try again.';

  @override
  String get errAuthUnknown => 'Authentication failed. Please try again.';

  @override
  String get errRequestFailed =>
      'Unable to complete the request. Please try again.';

  @override
  String get errUnauthenticated => 'Please sign in first.';

  @override
  String get errNoActiveGroup => 'No active mess group selected.';

  @override
  String get errFirebaseUnavailable =>
      'Cloud service is currently unavailable.';

  @override
  String get errAlreadyMember =>
      'You already have a membership record in this group.';

  @override
  String get errInvalidInvitation => 'Invalid invitation code.';

  @override
  String get errInvitationRevoked => 'This invitation has been revoked.';

  @override
  String get errInvitationAlreadyUsed =>
      'This invitation code has already been redeemed.';

  @override
  String get errInvitationExpired => 'This invitation code has expired.';

  @override
  String get errCannotTransferToSelf =>
      'You are already the Manager of this group.';

  @override
  String get errInvalidTransfer =>
      'Please select a valid member for Manager transfer.';

  @override
  String get errInvalidTarget =>
      'Only an active group member can become the new Manager.';

  @override
  String get errAlreadyManager => 'Selected member is already a Manager.';

  @override
  String get errUnregisteredMember =>
      'Only a member with a registered app account can become Manager.';

  @override
  String get errLastManager =>
      'A group must retain at least one active Manager.';

  @override
  String get errCannotRemoveSelf =>
      'Managers cannot remove themselves directly.';

  @override
  String get errNotFound => 'Requested record was not found.';

  @override
  String get errInvalidState =>
      'This action cannot be completed in the current state.';

  @override
  String get errAlreadyRedeemed => 'Redeemed invitations cannot be revoked.';

  @override
  String get errCodeGenerationFailed =>
      'Unable to generate a unique 4-digit code. Please try again.';

  @override
  String get errDuplicateMember => 'A member with this name already exists.';

  @override
  String get errInvalidMember => 'Member name is required.';

  @override
  String get errDuplicateCategory => 'This category already exists.';

  @override
  String get errInvalidCategory => 'Category name is required.';

  @override
  String get errLastCategory => 'At least one expense category is required.';

  @override
  String get errInvalidAmount => 'Amount must be greater than zero.';

  @override
  String get errInvalidDeposit =>
      'Please check the deposit details and try again.';

  @override
  String get errInvalidExpense =>
      'Please check the expense details and try again.';

  @override
  String get errInvalidMeal => 'Member and date are required for a meal entry.';

  @override
  String get errInvalidDate => 'Please select a valid date.';

  @override
  String get errMigrationInProgress => 'A migration is already in progress.';
}
