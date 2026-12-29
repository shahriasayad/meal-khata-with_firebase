# Meal Khata — Firestore Schema & Group Relationships

This document defines the Cloud Firestore data model for **Meal Khata**, supporting single-group operation out of the box while scaling natively to multiple groups per user without schema changes.

---

## 1. Collection Hierarchy

```text
firestore (root)
├── users/{uid}
├── invitations/{invitationId}
└── groups/{groupId}                 # Firestore auto-generated document ID
    ├── members/{userId}             # Document ID = Firebase Auth UID
    ├── settings/general             # Group configuration & expense categories
    ├── meals/{mealId}               # Deterministic ID: {yyyy-MM-dd}_{userId}
    ├── deposits/{depositId}
    └── expenses/{expenseId}
```

### Design Principles
- **Group isolation:** Every group's members, settings, meals, deposits, and expenses live under `groups/{groupId}/...`, allowing O(1) authorization checks on `groups/{groupId}/members/$(request.auth.uid)`.
- **Multi-group ready without extra screens:** `users/{uid}` tracks `activeGroupId` and `groupIds` (`array<string>`), while `groups/{groupId}/members/{uid}` enables `collectionGroup('members')` queries. When a user belongs to 1 group, `AuthViewModel` auto-binds it silently with no group-picker screen; when `userGroups.length > 1`, an inline group selector activates automatically.
- **No duplicate collections:** Group settings live in `groups/{groupId}/settings/general` (`GroupSettingsModel`), keeping `groups/{groupId}` (`GroupModel`) lean.

---

## 2. Collection Schemas

### 2.1 `users/{uid}` (`UserModel`)
| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `uid` | `string` | Yes | Firebase Auth UID (matches document ID). |
| `displayName` | `string` | Yes | User display name. |
| `email` | `string` | Yes | Lowercased email from Firebase Auth. |
| `role` | `string` | Yes | `"member"` on public registration (immutable from client; `"manager"` only when provisioned via Admin SDK / Console). |
| `phoneNumber` | `string?` | No | Optional phone number. |
| `photoUrl` | `string?` | No | Optional avatar URL. |
| `activeGroupId` | `string?` | No | Currently selected `groups/{groupId}`. |
| `groupIds` | `array<string>` | Yes | Group IDs the user belongs to. |
| `createdAt` | `timestamp` | Yes | Profile creation time. |
| `updatedAt` | `timestamp` | Yes | Last update time. |

---

### 2.2 `groups/{groupId}` (`GroupModel`)
Created with a Firestore-generated document ID via an atomic `WriteBatch` alongside founder membership and `settings/general`.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `id` | `string` | Yes | Firestore-generated document ID. |
| `name` | `string` | Yes | Group / mess name (minimum 2 characters). |
| `managerUid` | `string` | Yes | Primary owner / authorized Manager Firebase Auth UID. |
| `createdBy` | `string` | Yes | Creator's Firebase Auth UID (immutable). |
| `status` | `string` | Yes | `"active"`, `"inactive"`, or `"archived"` (`GroupStatus`). |
| `memberCount` | `int` | Yes | Active member count (initialized to `1`). |
| `createdAt` | `timestamp` | Yes | Creation timestamp (immutable). |
| `updatedAt` | `timestamp` | Yes | Last update timestamp. |

---

### 2.3 `groups/{groupId}/members/{userId}` (`MembershipModel`)
Document ID equals the member's Firebase Auth `uid`, enforcing one membership record per user per group.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `groupId` | `string` | Yes | Parent group ID (supports `collectionGroup('members')` queries). |
| `userId` | `string` | Yes | Member's Firebase Auth `uid` (matches document ID). |
| `displayName` | `string` | Yes | Denormalized member name snapshot. |
| `email` | `string?` | No | Denormalized email snapshot. |
| `role` | `string` | Yes | `"manager"` or `"member"` (`MemberRole`). |
| `status` | `string` | Yes | `"pending"`, `"active"`, `"inactive"`, or `"removed"` (`MembershipStatus`). |
| `sortOrder` | `int` | Yes | Display order. |
| `invitedBy` | `string?` | No | Manager `uid` who added/invited/approved the member. |
| `invitationId` | `string?` | No | Linked `invitations/{invitationId}` when joined via invitation. |
| `joinedAt` | `timestamp` | Yes | Membership join timestamp. |
| `updatedAt` | `timestamp` | Yes | Last update timestamp. |

---

### 2.4 `groups/{groupId}/settings/general` (`GroupSettingsModel`)
Stores configurable mess rules and expense categories for the group.

| Field | Type | Required | Description |
| :--- | :--- | :---: | :--- |
| `groupId` | `string` | Yes | Parent group ID. |
| `currencySymbol` | `string` | Yes | Currency display symbol (default `"৳"`). |
| `expenseCategories` | `array<string>` | Yes | Allowed expense categories (defaults to `['Groceries', 'Gas', 'Utilities', 'Miscellaneous']`). |
| `allowFractionalMeals` | `bool` | Yes | Whether fractional meal counts (`0.5`, `1.5`) are allowed (default `true`). |
| `allowMemberJoinRequests` | `bool` | Yes | Whether users may submit `pending` join requests (default `true`). |
| `updatedBy` | `string` | Yes | Manager `uid` who last saved settings. |
| `updatedAt` | `timestamp` | Yes | Last settings update timestamp. |

---

### 2.5 `invitations/{invitationId}` (`InvitationModel`)
Tracks targeted email/UID invitations issued by a Group Manager (`pending`, `accepted`, `declined`, `revoked`, `expired`).

---

### 2.6 `groups/{groupId}/meals/{mealId}`, `deposits/{depositId}`, `expenses/{expenseId}`
Group-scoped operational and financial subcollections partitioned by `monthKey` (`yyyy-MM`) for future data migration phases while Hive local storage remains unchanged in Step 4.

---

## 3. Collection Relationships

```mermaid
erDiagram
    USERS ||--o{ MEMBERSHIPS : "joins 1..N groups via"
    GROUPS ||--|{ MEMBERSHIPS : "contains members"
    GROUPS ||--|| GROUP_SETTINGS : "configured by settings/general"
    USERS ||--o{ GROUPS : "manages (managerUid)"
    GROUPS ||--o{ INVITATIONS : "issues"
    GROUPS ||--o{ MEALS : "tracks"
    GROUPS ||--o{ DEPOSITS : "collects"
    GROUPS ||--o{ EXPENSES : "incurs"
```

1. **`users` ↔ `groups` (Many-to-Many via `groups/{groupId}/members/{uid}`):**
   - Creating a group executes an atomic `WriteBatch` writing `groups/{groupId}`, `groups/{groupId}/members/{managerUid}` (`role: "manager", status: "active"`), `groups/{groupId}/settings/general`, and updating `users/{managerUid}` (`activeGroupId`, `groupIds`).
   - A Manager can manage multiple Members in one group and can create or belong to multiple groups across `groupIds`.
2. **`groups` → `groups/{groupId}/settings` (One-to-One via `settings/general`):**
   - Readable by any active member of `groupId`; writable only by active Managers of `groupId`.
3. **Ownership & Role Protection (`firestore.rules`):**
   - Only provisioned Managers (`users/{uid}.role == 'manager'`) can create new groups.
   - Members cannot modify `managerUid`, group metadata, settings, or memberships.
   - Co-managers cannot hijack `managerUid`; only the current `resource.data.managerUid` can transfer ownership to another active Manager of the same group.
   - Users outside `groups/{groupId}/members` (or with `status != 'active'`) cannot read `groups/{groupId}`, `settings`, `meals`, `deposits`, or `expenses`.

---

## 4. Trusted Backend / Cloud Functions & Billing Note

All Step 4 group creation, atomic founder-membership + settings initialization, ownership protection, and membership checks run purely on **Firestore Security Rules** (`exists`, `get`, `existsAfter`, `getAfter`) without Cloud Functions—compatible with the free **Firebase Spark plan** (no Blaze billing required).

Cloud Functions (which require upgrading Firebase to the **Blaze pay-as-you-go plan**) would only be needed in future phases if implementing anonymous join-code lookup without exposing pending invite docs, server-side cascade deletion of archived groups, or push/email notifications.
