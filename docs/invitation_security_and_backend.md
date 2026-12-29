# Meal Khata — Invitation Security Architecture & Backend Trade-offs (Step 5)

## 1. Current Implementation (Free Firebase Spark Plan — No Paid Services)

Step 5 is implemented without introducing any paid services, using cryptographic code hashing, Firestore transactions, and strict Firestore Security Rules:

1. **Unguessable Codes & Hashed Storage (`InvitationCodeSecurity`):**
   - Generated with `Random.secure()` across a 32-character unambiguous alphabet (`12` chars formatted `XXXX-XXXX-XXXX` = **60 bits of entropy**).
   - Stored in `invitations/{codeHash}` where the Firestore document ID and `codeHash` field are the **SHA-256 hex digest** of the normalized code. Plaintext codes are shown once to the Manager upon creation and are never stored in Firestore.
2. **One-Time Atomic Redemption & Concurrency Safety:**
   - Redemption runs inside `FirebaseFirestore.runTransaction(...)` reading `invitations/{codeHash}` and atomically transitioning `status: "active" -> "redeemed"` (`redeemedByUid == request.auth.uid`) while creating `groups/{groupId}/members/{uid}` (`role: "member"`, `status: requiresApproval ? "pending" : "active"`).
   - Firestore serializes concurrent transactions touching `invitations/{codeHash}`, and `firestore.rules` enforces `resource.data.status == 'active' && resource.data.redeemedByUid == null && request.time < resource.data.expiresAt`. Only one concurrent redeemer can commit; all others fail deterministically.
3. **Strict Access & Approval Enforcement:**
   - Non-managers cannot `list` or query `invitations`.
   - Uninvited users cannot create `groups/{groupId}/members/{uid}` directly; every self-created membership must reference and atomically redeem a valid `active` invitation.
   - `requiresApproval` defaults to `true`, creating a `pending` membership. `Pending` members are blocked from reading protected group data in `firestore.rules` (`isActiveGroupMember` requires `status == 'active'`) and held on `MemberOnboardingScreen` until a Manager approves them.

---

## 2. Limitations of Firestore Security Rules Alone (When a Trusted Backend Is Recommended)

While the Spark-plan design prevents casual tampering, code enumeration, role escalation, and double-redemption, Firestore Security Rules alone have four known security/operational trade-offs:

1. **Client-Side `invitations` Redemption Write:**
   - Without a trusted backend, `firestore.rules` must grant signed-in users narrow `get` and `active -> redeemed` `update` permissions on `invitations/{codeHash}`. A Cloud Function would allow `invitations` to be **Manager-only (`allow read, write: if false` for all non-Managers)**.
2. **Pre-Auth Validation & Rollback Risk:**
   - Because unauthenticated users cannot read `invitations`, registration creates the Firebase Auth user first and rolls back (`user.delete()`) if redemption fails. If the client loses connectivity between Auth creation and rollback, an orphan ungrouped Auth account remains (still blocked by `AuthGateScreen` on `MemberOnboardingScreen`).
3. **Server-Side Brute-Force Rate Limiting:**
   - Firestore Security Rules cannot enforce per-IP or per-UID rate limits on repeated failed `get` attempts against `invitations/{codeHash}` (60-bit entropy mitigates guessing, but server-side throttling is stronger).
4. **Atomic `groups/{groupId}.memberCount` on Direct-Join Invitations:**
   - Because newly joining Members are not allowed to update `groups/{groupId}`, `memberCount` increments during Manager approval (`approveMembershipRequest`), not during direct-join (`requiresApproval == false`) client transactions.

---

## 3. Recommended Cloud Functions Architecture (Requires User Approval Before Implementation)

If you want to harden invitation redemption with a trusted backend:

### Architecture
- Single HTTPS Callable Cloud Function `redeemInvitation` (Node.js 20, Firebase Functions v2 + Firebase Admin SDK):
  1. Verifies caller's Firebase Auth token (`request.auth.uid`) and enforces App Check + per-UID rate limiting.
  2. Computes `sha256(normalizedCode)` on the server.
  3. Runs an Admin SDK Firestore transaction validating `invitations/{codeHash}` (`active`, non-expired, unused), marking it `redeemed`, creating `groups/{groupId}/members/{uid}`, updating `users/{uid}`, and incrementing `groups/{groupId}.memberCount` when `requiresApproval == false`.
  4. `firestore.rules` removes non-Manager `get` and `update` rules on `invitations/{invitationId}` completely.

### Deployment Requirements
- Initialize Functions workspace (`firebase init functions` with Node.js 20 / TypeScript or JS).
- Add `cloud_functions` package to Flutter `pubspec.yaml`.
- Deploy via `firebase deploy --only functions,firestore:rules`.

### Billing Implications
- **Requires upgrading Firebase project `meal-khata-fb510` from the free Spark Plan to the Blaze (Pay-as-You-Go) Plan** (credit card / Google Cloud Billing account required).
- Firebase Blaze includes a monthly no-cost tier (2,000,000 Cloud Functions invocations/month), so small mess apps typically incur \$0/month in invocation fees, though minor Cloud Build / Artifact Registry image storage charges (a few cents/month) can occur if container images are not pruned with a cleanup policy.
- **No Cloud Functions or Blaze services have been introduced yet** — approve first if you want this upgrade implemented.
