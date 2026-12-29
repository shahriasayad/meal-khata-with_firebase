# Meal Khata — Proposed Firestore Schema & Relationships

This document defines the Cloud Firestore data model for upgrading **Meal Khata** from single-device Hive storage to a multi-user, group-based mess management architecture with **Manager** and **Member** roles.

> **Scope note:** This is the foundational schema and service-layer phase. Existing Hive storage, repositories, `MessViewModel`, and UI screens remain unchanged until later authentication and migration phases.

---

## 1. Collection Hierarchy

```text
firestore (root)
├── users/{uid}
├── invitations/{invitationId}
└── groups/{groupId}
    ├── members/{userId}
    ├── meals/{mealId}         # deterministic ID: {yyyy-MM-dd}_{userId}
    ├── deposits/{depositId}
    └── expenses/{expenseId}
```

### Why this layout?
- **Group-scoped subcollections (`members`, `meals`, `deposits`, `expenses`)** isolate each mess group's financial and meal data cleanly, simplify Firestore Security Rules (one membership check on `groups/{groupId}/members/$(request.auth.uid)`), and keep queries small and fast.
- **Top-level `users/{uid}`** maps 1:1 to Firebase Authentication UIDs and stores profile metadata plus quick group references.
- **Top-level `invitations/{invitationId}`** allows an invited user to query pending invitations by `inviteeEmail` or look up an `inviteCode` without already knowing the `groupId` or needing broad read access to `groups`.

---

## 2. Collection Schemas

### 2.1 `users/{uid}`
Represents a registered Firebase Auth user. Implemented by `UserModel` (`lib/data/models/user_model.dart`).

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `uid` | `string` | Yes | Matches Firebase Auth `uid` and document ID. |
| `displayName` | `string` | Yes | User's display name. |
| `email` | `string` | Yes | Lowercased email from Firebase Auth. |
| `phoneNumber` | `string?` | No | Optional phone number. |
| `photoUrl` | `string?` | No | Optional profile avatar URL (external provider URL; Firebase Storage not used). |
| `activeGroupId` | `string?` | No | Currently selected `groups/{groupId}` for fast app resume. |
| `groupIds` | `array<string>` | Yes | Denormalized list of group IDs the user belongs to (updated via batch/transaction on join/leave). |
| `createdAt` | `timestamp` | Yes | Account profile creation time. |
| `updatedAt` | `timestamp` | Yes | Last profile update time. |

---

### 2.2 `groups/{groupId}`
Represents a mess/shared-meal group.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID (auto-generated). |
| `name` | `string` | Yes | Mess name (e.g., `"Green View Mess"`). |
| `description` | `string` | No | Optional short description or address. |
| `currencySymbol` | `string` | Yes | Display currency symbol (default `"৳"`). |
| `createdBy` | `string` | Yes | Creator's `uid` (initial Manager). |
| `categories` | `array<string>` | Yes | Allowed expense categories (defaults to `['Groceries', 'Gas', 'Utilities', 'Miscellaneous']`). |
| `memberCount` | `int` | Yes | Active member count maintained via atomic batch/transaction. |
| `isArchived` | `bool` | Yes | Soft-archive flag for inactive/past groups (default `false`). |
| `createdAt` | `timestamp` | Yes | Group creation time. |
| `updatedAt` | `timestamp` | Yes | Last update time. |

---

### 2.3 `groups/{groupId}/members/{userId}`
Represents a user's membership and role within a specific group. Implemented by `MembershipModel` (`lib/data/models/membership_model.dart`).

Using `userId` as the document ID guarantees at most one membership record per user per group and enables O(1) authorization lookups in Firestore Security Rules.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `groupId` | `string` | Yes | Parent group ID (enables `collectionGroup('members')` lookups). |
| `userId` | `string` | Yes | Member's Firebase Auth `uid` (matches document ID). |
| `displayName` | `string` | Yes | Denormalized name snapshot for fast meal/summary rendering without N+1 user reads. |
| `email` | `string?` | No | Denormalized email snapshot. |
| `role` | `string` | Yes | `"manager"` or `"member"` (`MemberRole`). |
| `status` | `string` | Yes | `"active"`, `"inactive"`, or `"removed"` (`MembershipStatus`). |
| `sortOrder` | `int` | Yes | Display order (preserves existing member reordering). |
| `invitedBy` | `string?` | No | `uid` of the Manager who invited/added the member (`null` for group creator). |
| `joinedAt` | `timestamp` | Yes | Timestamp when membership became active. |
| `updatedAt` | `timestamp` | Yes | Last update time. |

---

### 2.4 `invitations/{invitationId}`
Tracks pending, accepted, declined, or expired invitations to join a group.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID. |
| `groupId` | `string` | Yes | Target `groups/{groupId}`. |
| `groupName` | `string` | Yes | Denormalized group name so invitees see what they are joining before gaining group read access. |
| `invitedBy` | `string` | Yes | Manager's `uid`. |
| `invitedByName` | `string` | Yes | Denormalized Manager display name. |
| `inviteeEmail` | `string?` | No | Lowercased target email (used for email-targeted invites). |
| `inviteeUserId` | `string?` | No | Populated if inviting an existing known user or upon acceptance. |
| `inviteCode` | `string?` | No | Optional short shareable join code for link/code-based invites. |
| `role` | `string` | Yes | Role granted on acceptance (`"member"` or `"manager"`, default `"member"`). |
| `status` | `string` | Yes | `"pending"`, `"accepted"`, `"declined"`, `"revoked"`, or `"expired"`. |
| `expiresAt` | `timestamp` | Yes | Expiration timestamp. |
| `createdAt` | `timestamp` | Yes | Invitation creation time. |
| `respondedAt` | `timestamp?` | No | Timestamp when accepted/declined/revoked. |

---

### 2.5 `groups/{groupId}/meals/{mealId}`
Stores a member's meal count for a single day.

**Recommended deterministic ID:** `{yyyy-MM-dd}_{userId}` (e.g., `2026-12-29_uid123`).  
This prevents duplicate meal records for the same member on the same date and makes `saveDayMeals` idempotent using `WriteBatch` upserts.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `groupId` | `string` | Yes | Parent group ID. |
| `userId` | `string` | Yes | Member's `uid`. |
| `date` | `string` | Yes | ISO date string `yyyy-MM-dd` (matches existing Meal Khata format). |
| `monthKey` | `string` | Yes | Month partition key `yyyy-MM` (indexed for fast monthly queries and meal-rate calculation). |
| `meals` | `number` (`double`) | Yes | Meal count for the day (supports fractional meals like `0.5`, `1.5`, `2.0`). |
| `recordedBy` | `string` | Yes | `uid` of user/manager who last saved the entry. |
| `createdAt` | `timestamp` | Yes | Entry creation time. |
| `updatedAt` | `timestamp` | Yes | Last edit time. |

---

### 2.6 `groups/{groupId}/deposits/{depositId}`
Stores money deposited/paid by a member into the mess fund (replaces local `Payment`).

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID. |
| `groupId` | `string` | Yes | Parent group ID. |
| `userId` | `string` | Yes | Member `uid` who made the deposit. |
| `monthKey` | `string` | Yes | Accounting month `yyyy-MM` (mirrors existing `Payment.month`). |
| `depositDate` | `timestamp` | Yes | Exact date/time of deposit (replaces parsing `Payment.id` as epoch ms). |
| `amount` | `number` (`double`) | Yes | Positive deposit amount. |
| `note` | `string` | No | Optional payment note/reference. |
| `recordedBy` | `string` | Yes | `uid` of Manager who recorded the deposit. |
| `createdAt` | `timestamp` | Yes | Creation timestamp. |
| `updatedAt` | `timestamp` | Yes | Last edit timestamp. |

---

### 2.7 `groups/{groupId}/expenses/{expenseId}`
Stores shared mess expenses (replaces local `Expense`).

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Document ID. |
| `groupId` | `string` | Yes | Parent group ID. |
| `paidByUserId` | `string` | Yes | Member `uid` who did the shopping/paid for the expense (maps from existing `Expense.memberId`). |
| `date` | `string` | Yes | ISO date string `yyyy-MM-dd`. |
| `monthKey` | `string` | Yes | Accounting month `yyyy-MM` for fast monthly totals and meal-rate calculation. |
| `amount` | `number` (`double`) | Yes | Positive expense amount. |
| `category` | `string` | Yes | Expense category name (e.g., `"Groceries"`, `"Gas"`). |
| `note` | `string` | No | Optional item/bazaar details. |
| `recordedBy` | `string` | Yes | `uid` of Manager who logged the expense. |
| `createdAt` | `timestamp` | Yes | Creation timestamp. |
| `updatedAt` | `timestamp` | Yes | Last edit timestamp. |

---

## 3. Entity Relationships

```mermaid
erDiagram
    USERS ||--o{ MEMBERSHIPS : "belongs to groups via"
    GROUPS ||--|{ MEMBERSHIPS : "has members"
    GROUPS ||--o{ INVITATIONS : "issues"
    USERS ||--o{ INVITATIONS : "sends / receives"
    GROUPS ||--o{ MEALS : "tracks"
    USERS ||--o{ MEALS : "consumes"
    GROUPS ||--o{ DEPOSITS : "collects"
    USERS ||--o{ DEPOSITS : "contributes"
    GROUPS ||--o{ EXPENSES : "incurs"
    USERS ||--o{ EXPENSES : "purchases / records"
```

### Relationship Summary
1. **User ↔ Group (Many-to-Many via `groups/{groupId}/members/{userId}`):**
   - A user can belong to multiple groups (`users/{uid}.groupIds` + `collectionGroup('members')` where `userId == uid`).
   - A group has one or more active members, with at least one `manager`.
2. **Group → Invitations (One-to-Many via `invitations/{invitationId}`):**
   - Managers create invitations referencing `groupId`.
   - Accepting an invitation runs a Firestore transaction that:
     1. Marks `invitations/{invitationId}.status = "accepted"`.
     2. Creates `groups/{groupId}/members/{uid}` with the invited role.
     3. Adds `groupId` to `users/{uid}.groupIds` and increments `groups/{groupId}.memberCount`.
3. **Group + Member → Meals, Deposits, Expenses (One-to-Many):**
   - All financial/meal documents live under `groups/{groupId}/...`, reference `userId` (or `paidByUserId`), and include `monthKey` (`yyyy-MM`) so monthly meal rate, member gross cost, deposits, and due/advance balances compute in one query per subcollection.
   - Removing a member sets `members/{userId}.status = "removed"` rather than hard-deleting historical `meals`, `deposits`, and `expenses`, preserving past monthly reports and audit trails.

---

## 4. Role Permissions Matrix (`Manager` vs `Member`)

| Action | Manager | Member |
| :--- | :---: | :---: |
| Create group | Yes (becomes initial Manager) | Yes (becomes initial Manager of new group) |
| Edit/archive group & categories | Yes | No |
| Send / revoke invitations | Yes | No |
| Promote/demote/remove members | Yes (must retain ≥ 1 Manager) | No (can leave group themselves) |
| Read group meals, deposits, expenses, summary | Yes | Yes |
| Create/edit/delete daily meals for any member | Yes | No *(optional future self-entry toggle)* |
| Create/edit/delete deposits | Yes | No |
| Create/edit/delete expenses | Yes | No |

---

## 5. Core Queries & Composite Indexes

| Use Case | Query | Composite Index Needed |
| :--- | :--- | :--- |
| Load user's groups (fallback to `groupIds`) | `collectionGroup('members').where('userId', ==, uid).where('status', ==, 'active')` | `(userId ASC, status ASC)` on `members` collection group |
| Pending invitations for signed-in user | `invitations.where('inviteeEmail', ==, email).where('status', ==, 'pending')` | `(inviteeEmail ASC, status ASC)` |
| Lookup invite by code | `invitations.where('inviteCode', ==, code).where('status', ==, 'pending')` | `(inviteCode ASC, status ASC)` |
| Monthly meals (Dashboard / Summary / Meal History) | `groups/{gid}/meals.where('monthKey', ==, 'yyyy-MM').orderBy('date')` | `(monthKey ASC, date ASC)` |
| Single day meals (Meal Entry) | `groups/{gid}/meals.where('date', ==, 'yyyy-MM-dd')` | Single-field index (automatic) |
| Monthly deposits (Payments / Summary) | `groups/{gid}/deposits.where('monthKey', ==, 'yyyy-MM').orderBy('depositDate', descending: true)` | `(monthKey ASC, depositDate DESC)` |
| Member deposit history (Contribution History) | `groups/{gid}/deposits.where('userId', ==, uid).orderBy('depositDate', descending: true)` | `(userId ASC, depositDate DESC)` |
| Monthly expenses (Expenses / Summary) | `groups/{gid}/expenses.where('monthKey', ==, 'yyyy-MM').orderBy('date', descending: true)` | `(monthKey ASC, date DESC)` |

---

## 6. Mapping Existing Hive Data (Future Migration Reference)

| Current Hive Key (`HiveConstants`) | Target Firestore Path | Notes |
| :--- | :--- | :--- |
| `members` | `groups/{groupId}/members/{userId}` | Local members without Firebase accounts can be linked via invitation or placeholder member docs during migration. |
| `mealEntries` | `groups/{groupId}/meals/{date}_{userId}` | Derive `monthKey` from `date.substring(0, 7)`. |
| `payments` | `groups/{groupId}/deposits/{depositId}` | Map `month` → `monthKey`; preserve epoch timestamp into `depositDate`. |
| `expenses` | `groups/{groupId}/expenses/{expenseId}` | Map `memberId` → `paidByUserId`; derive `monthKey` from `date.substring(0, 7)`. |
| `categories` | `groups/{groupId}.categories` | Stored directly on the group document. |
| `bazaarSchedule`, `shoppingList` *(later phase)* | `groups/{groupId}/bazaarSchedule`, `groups/{groupId}/shoppingList` | Group-scoped subcollections in a subsequent phase. |
| `notes` *(later phase)* | `users/{uid}/notes` (personal) or `groups/{groupId}/notes` (shared) | Decide scope when migrating Notes feature. |
