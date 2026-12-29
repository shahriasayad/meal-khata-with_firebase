# Meal Khata — Initial Manager Provisioning & Compatibility Guide

## 1. Current State (Step 2 — Authentication Integration)

Prior to Firebase Authentication, Meal Khata operated as a single-device offline application where whoever opened the device had full Manager capabilities over local Hive data.

In **Step 2**:
1. **Identity Gate:** Every user must authenticate via Firebase Authentication (Email/Password) before accessing `HomeScreen` and any feature screens (`AuthGateScreen`).
2. **Neutral Public Registration:** Public registration creates a `users/{uid}` profile document (`UserModel`) containing only `uid`, `displayName`, `email`, `groupIds: []`, `createdAt`, and `updatedAt`.
   - Passwords are **never** stored in Firestore.
   - Public registration **never** assigns a `manager` role (neither globally on `users/{uid}` nor on any group membership).
3. **Existing Manager Compatibility:** Once authenticated on a device, existing Hive-backed mess management screens (`Dashboard`, `Meals`, `Expenses`, `Bazaar`, `Payments`, `Summary`, `Members`, `Categories`, `Backup & Restore`) continue functioning unchanged, and `Sign Out` preserves all local Hive records intact.

---

## 2. Why Public Registration Must Not Assign Manager Role

Allowing a client-supplied `"role": "manager"` field during public sign-up (or hardcoding a manager email/password in Dart code) would let any user escalate privileges or expose credentials in compiled APK binaries.

Instead, `MemberRole` (`manager` | `member` in `MembershipModel`) is **group-scoped** under `groups/{groupId}/members/{userId}` and must only be granted through controlled server-verified paths.

---

## 3. Secure Initial Manager Provisioning Approaches (For Step 3 RBAC & Migration)

### Approach A — Group Creation Flow (Standard Multi-Group Production Flow)
When a signed-in user creates a **new** mess group:
1. Client executes an atomic Firestore batch/transaction creating:
   - `groups/{groupId}` with `createdBy == request.auth.uid`
   - `groups/{groupId}/members/{request.auth.uid}` with `role: "manager"`, `status: "active"`
   - Updates `users/{request.auth.uid}.groupIds` and `activeGroupId`
2. **Firestore Security Rules** allow `role == "manager"` on `members/{uid}` **only** when:
   - Creating the founder membership in the same transaction where `getAfter(/databases/$(database)/documents/groups/$(groupId)).data.createdBy == request.auth.uid`, **OR**
   - An existing active Manager of `groups/{groupId}` promotes another member or accepts/issues a manager invitation.

### Approach B — Bootstrapping an Existing Single-Mess Installation (Admin Provisioning)
When migrating an existing mess group that already has local Hive data on the current Manager's device:
1. The current Mess Manager registers a standard account in the app (creating `users/{uid}` with no elevated privileges).
2. Provision that specific UID as the group's initial Manager using **one** of these out-of-band administrative methods (never hardcoded in app source):
   - **Option 1 (Group Bootstrap Import):** The Manager creates the new Firestore group from their authenticated account (becoming founder `manager` under Approach A) and imports their local Hive backup into *that* newly created `groupId`.
   - **Option 2 (Firebase Console / Admin SDK Script):** For a pre-created shared `groupId`, an administrator creates `groups/{groupId}/members/{managerUid}` with `role: "manager"` directly via Firebase Console or a secure server-side Firebase Admin SDK script.

### Prohibitions
- Never hardcode Manager emails, UIDs, or passwords in client code.
- Never trust a role flag passed from the public registration form.
- Always enforce `groups/{groupId}/members/$(request.auth.uid).data.role == 'manager'` in Firestore Security Rules before allowing writes to `meals`, `deposits`, `expenses`, `invitations`, or `members`.
