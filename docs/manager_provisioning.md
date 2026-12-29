# Meal Khata — Initial Manager Provisioning & Compatibility Guide

## 1. Security Invariants

1. **Public registration never assigns Manager privileges:**
   - `AuthRepository.register` always writes `role: "member"` on `users/{uid}` (`UserModel`).
   - `firestore.rules` rejects any `users/{uid}` creation where `request.resource.data.role != 'member'` and rejects any client update where `request.resource.data.role != resource.data.role`.
2. **Zero hardcoded credentials:**
   - No email, UID, or password in Dart code grants elevated privileges.
3. **Firebase Auth UID as sole identity:**
   - Both `users/{uid}` and `groups/{groupId}/members/{uid}` key directly on `request.auth.uid`.

---

## 2. How Roles Are Stored and Resolved

- **User profile (`users/{uid}` — `UserModel`):**
  - Stores `role` (`"member"` by default; `"manager"` only when provisioned out-of-band by an administrator).
  - Also tracks `activeGroupId` and `groupIds`.
- **Group membership (`groups/{groupId}/members/{uid}` — `MembershipModel`):**
  - Stores group-specific `role` (`"manager"` | `"member"`) and `status` (`"pending"` | `"active"` | `"inactive"` | `"removed"`).
- **Effective role resolution (`AuthViewModel.currentRole`):**
  1. Unauthenticated → denied all permissions (`RolePermissionService`).
  2. When bound to a group (`activeMembership != null`):
     - If `status == "active"`, effective role is `activeMembership.role` (`manager` or `member`).
     - If `status != "active"` (`pending`, `inactive`, `removed`), group permissions and management actions are denied.
  3. Pre-migration single-device mode (`activeMembership == null`):
     - Effective role falls back to `users/{uid}.role` (`manager` only if explicitly provisioned; otherwise `member`).

---

## 3. Controlled Provisioning Procedure for Initial Manager

### Step-by-Step Bootstrap (Firebase Console or Admin SDK)
1. Have the designated Mess Manager register a standard account in the Meal Khata app (creates `users/{managerUid}` with `role: "member"`).
2. Copy their Firebase Authentication **UID** from **Firebase Console → Authentication → Users**.
3. Open **Firebase Console → Firestore Database → `users/{managerUid}`** (or run a server-side Firebase Admin SDK script) and set:
   ```json
   {
     "role": "manager"
   }
   ```
4. Once `users/{managerUid}.role == "manager"`:
   - In pre-group mode, the existing Manager immediately retains full Manager functionality on their device.
   - Under `firestore.rules`, only a provisioned Manager (`isProvisionedManager()`) can create a new `groups/{groupId}` document (atomically creating `groups/{groupId}/members/{managerUid}` with `role: "manager", status: "active"`).
   - Once a group exists, that group Manager can invite additional Members (or co-Managers) and approve/reject pending membership requests through `RoleRepository`.

### Deploying Firestore Security Rules
```bash
firebase deploy --only firestore:rules
```
