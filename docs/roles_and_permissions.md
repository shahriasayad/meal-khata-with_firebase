# Meal Khata — Roles, Permissions & Security Architecture (Step 3)

## 1. Role Definitions

| Role | Storage Value | Scope | Summary |
| :--- | :--- | :--- | :--- |
| **Manager** | `"manager"` | Group (`groups/{groupId}/members/{uid}`) or Admin-provisioned bootstrap (`users/{uid}`) | Full administrative control over group members, invitations, membership requests, meals, deposits, expenses, categories, bazaar schedule, and backup/restore. |
| **Member** | `"member"` | Default on registration (`users/{uid}`) and standard group membership (`groups/{groupId}/members/{uid}`) | Authorized read-only access to group dashboard, monthly meal/expense/deposit records, bazaar schedule, and financial reports/PDFs. Cannot modify protected records or roles. |

---

## 2. Permission Enforcement Matrix

Permissions are enforced across **three layers**:
1. **Firestore Security Rules** (`firestore.rules`) — authoritative backend enforcement.
2. **Domain & Controller Guards** (`RolePermissionService`, `RoleRepository`, `AuthViewModel.guardPermission`) — prevents unauthorized state mutations and displays `EasyLoading` errors.
3. **Reactive UI Controls** (`Obx` checks on `canManage*`) — hides Manager-only FABs, edit/delete buttons, and destructive settings for Members while keeping existing layouts unchanged.

| Capability / Screen | Permission Enum | Manager | Member | Unauthenticated |
| :--- | :--- | :---: | :---: | :---: |
| Access app past `AuthGateScreen` | — | Allowed | Allowed | Blocked (`LoginScreen`) |
| View Dashboard, Meals, Expenses, Payments, Bazaar | `viewGroupData` | Allowed | Allowed (active group only) | Blocked |
| View/Export Summary, Meal History, Contributions PDFs | `viewReports` | Allowed | Allowed (active group only) | Blocked |
| Add/Edit/Save/Copy daily Meal records | `manageMeals` | Allowed | Blocked (read-only view) | Blocked |
| Add/Delete Deposits (Payments) | `manageDeposits` | Allowed | Blocked (read-only view) | Blocked |
| Add/Edit/Delete Expenses | `manageExpenses` | Allowed | Blocked (read-only view) | Blocked |
| Add/Toggle/Delete Shopping Items & Bazaar Rotation | `manageBazaar` | Allowed | Blocked (read-only + PDF) | Blocked |
| Add/Edit/Delete/Reorder Members | `manageMembers` | Allowed | Blocked (read-only list) | Blocked |
| Approve / Reject `pending` Membership Requests | `approveMembershipRequests` | Allowed | Blocked | Blocked |
| Create / Revoke Group Invitations | `manageInvitations` | Allowed | Blocked | Blocked |
| Add/Delete Expense Categories | `manageCategories` | Allowed | Blocked (read-only list) | Blocked |
| Export / Share Backup JSON | `exportBackup` | Allowed | Blocked | Blocked |
| Restore Backup / Wipe All Data | `restoreOrWipeData` | Allowed | Blocked | Blocked |

---

## 3. Permissions Requiring Product Decisions Before Future Implementation

Per Step 3 guidelines, Members are strictly prevented from writing financial/group records until explicit product decisions are made on the following optional workflows:

1. **Member Self-Meal Entry / Meal Off-On Requests:**
   - *Decision needed:* Should Members ever edit their own future meal count (with a daily cutoff time, e.g., 10 PM), or submit meal-change requests for Manager approval, or keep meal entry strictly Manager-only?
   - *Current behavior:* Strictly Manager-only (`manageMeals`).
2. **Member Expense / Bazaar Submission Queue:**
   - *Decision needed:* When an assigned Member completes bazaar shopping, should they be able to submit a `"pending"` expense claim that only counts toward meal rate after a Manager approves it?
   - *Current behavior:* Strictly Manager-only (`manageExpenses`).
3. **Collaborative Shopping List Checkboxes:**
   - *Decision needed:* Should the assigned bazaar Member for today be allowed to check off `shoppingList` items without being able to delete items or alter the rotation schedule?
   - *Current behavior:* Strictly Manager-only (`manageBazaar`).
4. **Notes Visibility Scope (`NotesScreen`):**
   - *Decision needed:* When migrating `notes` from Hive to Firestore, should notes remain private per-user scratchpads (`users/{uid}/notes`) or become Manager-authored group noticeboards (`groups/{groupId}/notices`)?
   - *Current behavior:* Remains device-local Hive scratchpad unchanged.

---

## 4. Trusted Backend / Cloud Functions Evaluation & Billing Implications

No Cloud Functions were introduced in Step 3. All role checks, membership request approvals, and targeted email/UID invitation acceptances are enforced directly through **Firestore Security Rules** (`get`, `exists`, `getAfter`, `existsAfter`) on the free **Firebase Spark plan**.

### Operations That Would Require Cloud Functions (and Billing Implications)
If any of the following capabilities are requested in future phases, they will require **Cloud Functions for Firebase** (or a trusted backend using Firebase Admin SDK):
1. **Open Shareable Invite Codes (without pre-specifying `inviteeEmail`):**
   - *Why:* Allowing any signed-in user to query `invitations` by a short `inviteCode` in client Firestore queries either exposes pending invite metadata to code-guessing or requires separating secret tokens. A callable Cloud Function validates the code server-side without exposing the `invitations` collection.
2. **Strict Last-Manager Invariant Under Concurrent Multi-Manager Demotions:**
   - *Why:* `RoleRepository.updateMemberRole` enforces at least 1 active Manager in Dart, and `firestore.rules` blocks self-deletion. Enforcing an exact multi-document count invariant under simultaneous conflicting Manager writes requires either maintaining an atomic `managerCount` counter on `groups/{groupId}` in every transaction or a Cloud Function trigger.
3. **Automated Invitation / Notification Emails or Push Notifications (FCM triggers):**
   - *Why:* Sending custom invitation emails or FCM topic pushes on expense/deposit entry requires server-side triggers.

**Billing Implication:** Deploying Cloud Functions for Firebase requires upgrading the Firebase project from the free **Spark Plan** to the **Blaze (Pay-as-You-Go) Plan** (which requires a linked billing account, though low-volume usage typically stays within Firebase's monthly no-cost tier). Do not introduce Cloud Functions unless Blaze billing is approved.
