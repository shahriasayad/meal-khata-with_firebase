class FirebaseConstants {
  // Top-level Firestore collections
  static const String usersCollection = 'users';
  static const String groupsCollection = 'groups';
  static const String invitationsCollection = 'invitations';

  // Group subcollections (under groups/{groupId}/)
  static const String membersSubcollection = 'members';
  static const String settingsSubcollection = 'settings';
  static const String mealsSubcollection = 'meals';
  static const String depositsSubcollection = 'deposits';
  static const String expensesSubcollection = 'expenses';

  // Well-known document IDs
  static const String generalSettingsDocId = 'general';

  // Common Firestore field keys
  static const String fieldUid = 'uid';
  static const String fieldUserId = 'userId';
  static const String fieldGroupId = 'groupId';
  static const String fieldManagerUid = 'managerUid';
  static const String fieldRole = 'role';
  static const String fieldStatus = 'status';
  static const String fieldDate = 'date';
  static const String fieldMonthKey = 'monthKey';
  static const String fieldInviteeEmail = 'inviteeEmail';
  static const String fieldInviteCode = 'inviteCode';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';

  FirebaseConstants._();
}
