import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../models/group_model.dart';
import '../../models/invitation_model.dart';
import '../../models/membership_model.dart';
import '../../models/mess_models.dart';
import '../../models/user_model.dart';
import 'firebase_constants.dart';

class AppFirebaseService {
  AppFirebaseService._();

  static final AppFirebaseService instance = AppFirebaseService._();

  FirebaseApp? _app;
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;

  bool get isInitialized => _app != null || Firebase.apps.isNotEmpty;

  void init({
    FirebaseApp? app,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) {
    _app = app ?? (Firebase.apps.isNotEmpty ? Firebase.app() : null);
    _auth = auth;
    _firestore = firestore;
  }

  FirebaseApp get app {
    if (_app != null) return _app!;
    if (Firebase.apps.isEmpty) {
      throw StateError(
        'Firebase has not been initialized. Call FirebaseInitializer.initialize() first.',
      );
    }
    _app = Firebase.app();
    return _app!;
  }

  FirebaseAuth get auth => _auth ??= FirebaseAuth.instanceFor(app: app);

  FirebaseFirestore get firestore =>
      _firestore ??= FirebaseFirestore.instanceFor(app: app);

  // Top-level collections

  CollectionReference<Map<String, dynamic>> get usersCollection =>
      firestore.collection(FirebaseConstants.usersCollection);

  DocumentReference<Map<String, dynamic>> userDoc(String uid) =>
      usersCollection.doc(uid);

  CollectionReference<UserModel> get typedUsersCollection =>
      usersCollection.withConverter<UserModel>(
        fromFirestore: (snapshot, _) => UserModel.fromFirestore(snapshot),
        toFirestore: (user, _) => user.toFirestore(),
      );

  DocumentReference<UserModel> typedUserDoc(String uid) =>
      typedUsersCollection.doc(uid);

  CollectionReference<Map<String, dynamic>> get groupsCollection =>
      firestore.collection(FirebaseConstants.groupsCollection);

  DocumentReference<Map<String, dynamic>> groupDoc(String groupId) =>
      groupsCollection.doc(groupId);

  CollectionReference<GroupModel> get typedGroupsCollection =>
      groupsCollection.withConverter<GroupModel>(
        fromFirestore: (snapshot, _) => GroupModel.fromFirestore(snapshot),
        toFirestore: (group, _) => group.toFirestore(),
      );

  DocumentReference<GroupModel> typedGroupDoc(String groupId) =>
      typedGroupsCollection.doc(groupId);

  CollectionReference<Map<String, dynamic>> get invitationsCollection =>
      firestore.collection(FirebaseConstants.invitationsCollection);

  DocumentReference<Map<String, dynamic>> invitationDoc(String invitationId) =>
      invitationsCollection.doc(invitationId);

  CollectionReference<InvitationModel> get typedInvitationsCollection =>
      invitationsCollection.withConverter<InvitationModel>(
        fromFirestore: (snapshot, _) => InvitationModel.fromFirestore(snapshot),
        toFirestore: (invitation, _) => invitation.toFirestore(),
      );

  DocumentReference<InvitationModel> typedInvitationDoc(String invitationId) =>
      typedInvitationsCollection.doc(invitationId);

  // Group subcollections

  CollectionReference<Map<String, dynamic>> groupMembersCollection(
    String groupId,
  ) => groupDoc(groupId).collection(FirebaseConstants.membersSubcollection);

  DocumentReference<Map<String, dynamic>> groupMemberDoc(
    String groupId,
    String userId,
  ) => groupMembersCollection(groupId).doc(userId);

  CollectionReference<MembershipModel> typedGroupMembersCollection(
    String groupId,
  ) => groupMembersCollection(groupId).withConverter<MembershipModel>(
    fromFirestore: (snapshot, _) => MembershipModel.fromFirestore(snapshot),
    toFirestore: (membership, _) => membership.toFirestore(),
  );

  DocumentReference<MembershipModel> typedGroupMemberDoc(
    String groupId,
    String userId,
  ) => typedGroupMembersCollection(groupId).doc(userId);

  Query<MembershipModel> get membershipsCollectionGroup => firestore
      .collectionGroup(FirebaseConstants.membersSubcollection)
      .withConverter<MembershipModel>(
        fromFirestore: (snapshot, _) => MembershipModel.fromFirestore(snapshot),
        toFirestore: (membership, _) => membership.toFirestore(),
      );

  CollectionReference<Map<String, dynamic>> groupSettingsCollection(
    String groupId,
  ) => groupDoc(groupId).collection(FirebaseConstants.settingsSubcollection);

  DocumentReference<Map<String, dynamic>> groupGeneralSettingsDoc(
    String groupId,
  ) => groupSettingsCollection(groupId).doc(
    FirebaseConstants.generalSettingsDocId,
  );

  CollectionReference<GroupSettingsModel> typedGroupSettingsCollection(
    String groupId,
  ) => groupSettingsCollection(groupId).withConverter<GroupSettingsModel>(
    fromFirestore: (snapshot, _) => GroupSettingsModel.fromFirestore(snapshot),
    toFirestore: (settings, _) => settings.toFirestore(),
  );

  DocumentReference<GroupSettingsModel> typedGroupGeneralSettingsDoc(
    String groupId,
  ) => typedGroupSettingsCollection(groupId).doc(
    FirebaseConstants.generalSettingsDocId,
  );

  DocumentReference<Map<String, dynamic>> groupMigrationStatusDoc(
    String groupId,
  ) => groupSettingsCollection(groupId).doc(
    FirebaseConstants.migrationStatusDocId,
  );

  CollectionReference<Map<String, dynamic>> groupMealsCollection(
    String groupId,
  ) => groupDoc(groupId).collection(FirebaseConstants.mealsSubcollection);

  DocumentReference<Map<String, dynamic>> groupMealDoc(
    String groupId,
    String mealId,
  ) => groupMealsCollection(groupId).doc(mealId);

  CollectionReference<MealEntry> typedGroupMealsCollection(
    String groupId,
  ) => groupMealsCollection(groupId).withConverter<MealEntry>(
    fromFirestore: (snapshot, _) => MealEntry.fromFirestore(snapshot),
    toFirestore: (entry, _) => entry.toFirestore(
      groupId: entry.groupId ?? groupId,
      recordedBy: entry.recordedBy ?? '',
    ),
  );

  DocumentReference<MealEntry> typedGroupMealDoc(
    String groupId,
    String mealId,
  ) => typedGroupMealsCollection(groupId).doc(mealId);

  CollectionReference<Map<String, dynamic>> groupDepositsCollection(
    String groupId,
  ) => groupDoc(groupId).collection(FirebaseConstants.depositsSubcollection);

  DocumentReference<Map<String, dynamic>> groupDepositDoc(
    String groupId,
    String depositId,
  ) => groupDepositsCollection(groupId).doc(depositId);

  CollectionReference<Payment> typedGroupDepositsCollection(
    String groupId,
  ) => groupDepositsCollection(groupId).withConverter<Payment>(
    fromFirestore: (snapshot, _) => Payment.fromFirestore(snapshot),
    toFirestore: (payment, _) => payment.toFirestore(
      groupId: payment.groupId ?? groupId,
      recordedBy: payment.recordedBy ?? '',
      useServerTimestamps: true,
    ),
  );

  DocumentReference<Payment> typedGroupDepositDoc(
    String groupId,
    String depositId,
  ) => typedGroupDepositsCollection(groupId).doc(depositId);

  CollectionReference<Map<String, dynamic>> groupExpensesCollection(
    String groupId,
  ) => groupDoc(groupId).collection(FirebaseConstants.expensesSubcollection);

  DocumentReference<Map<String, dynamic>> groupExpenseDoc(
    String groupId,
    String expenseId,
  ) => groupExpensesCollection(groupId).doc(expenseId);

  CollectionReference<Expense> typedGroupExpensesCollection(
    String groupId,
  ) => groupExpensesCollection(groupId).withConverter<Expense>(
    fromFirestore: (snapshot, _) => Expense.fromFirestore(snapshot),
    toFirestore: (expense, _) => expense.toFirestore(
      groupId: expense.groupId ?? groupId,
      recordedBy: expense.recordedBy ?? '',
      useServerTimestamps: true,
    ),
  );

  DocumentReference<Expense> typedGroupExpenseDoc(
    String groupId,
    String expenseId,
  ) => typedGroupExpensesCollection(groupId).doc(expenseId);

  CollectionReference<Map<String, dynamic>> groupNotesCollection(
    String groupId,
  ) => groupDoc(groupId).collection(FirebaseConstants.notesSubcollection);

  DocumentReference<Map<String, dynamic>> groupNoteDoc(
    String groupId,
    String noteId,
  ) => groupNotesCollection(groupId).doc(noteId);

  CollectionReference<Map<String, dynamic>> groupBazaarScheduleCollection(
    String groupId,
  ) => groupDoc(groupId).collection(
    FirebaseConstants.bazaarScheduleSubcollection,
  );

  DocumentReference<Map<String, dynamic>> groupBazaarScheduleDoc(
    String groupId,
    String dateStr,
  ) => groupBazaarScheduleCollection(groupId).doc(dateStr);

  CollectionReference<Map<String, dynamic>> groupShoppingListCollection(
    String groupId,
  ) => groupDoc(groupId).collection(
    FirebaseConstants.shoppingListSubcollection,
  );

  DocumentReference<Map<String, dynamic>> groupShoppingItemDoc(
    String groupId,
    String itemId,
  ) => groupShoppingListCollection(groupId).doc(itemId);

  // Batch & transaction helpers

  WriteBatch batch() => firestore.batch();

  Future<T> runTransaction<T>(TransactionHandler<T> transactionHandler) =>
      firestore.runTransaction(transactionHandler);

  FieldValue get serverTimestamp => FieldValue.serverTimestamp();
}
