# Meal Khata

**Meal Khata** is a Flutter mess and shared-meal management application built with **GetX**, **Firebase Authentication**, and **Cloud Firestore**. It helps shared households, student hostels, and bachelor messes track daily meals, member deposits, bazaar expenses, monthly meal rates, member balances, and PDF reports with role-based access control.

---

## Key Features

### Mess & Financial Management
- **Daily Meal Entry:** Record, edit, and delete daily meal counts (including fractional meals) per member with real-time Firestore synchronization and previous-day copy.
- **Deposit & Payment Tracking:** Record, edit, and delete member deposits, view per-member contribution history, and filter by member, month, year, or date range.
- **Expense Tracking:** Log and categorize shared mess expenses (e.g., Bazaar, Gas, Utilities) with member attribution and monthly totals.
- **Automated Monthly Calculations:** Real-time calculation of total meals, total expenses, meal rate (`totalExpenses / totalMeals`), per-member gross cost, total paid, remaining mess balance, and individual due/advance balances.
- **Reports & PDF Export:** Monthly summary screen, spreadsheet-style Meal History report, and printable/shareable PDF exports for monthly mess reports, meal history, and bazaar schedules.
- **Bazaar Schedule, Shopping List & Notes:** Auto-generate rotating bazaar duty schedules, maintain a shared shopping list, and keep mess notes.

### Authentication, Roles & Groups
- **Firebase Authentication:** Email/password sign-in, registration, logout, password reset, and persistent session handling.
- **Role-Based Access Control (RBAC):**
  - **Manager:** Full control over group settings, member approvals, invitations, meal entries, deposits, expenses, backups, and migration.
  - **Member:** Read access to authorized group records, balances, and reports; write access to protected financial records is blocked in both the app and Firestore Security Rules.
- **Multi-Group Ready Architecture:** Supports single-group auto-binding today and multiple groups per account without database redesign.
- **Secure Invitation Onboarding:** Managers generate 60-bit random invitation codes stored only as SHA-256 hashes in Firestore, with optional expiration, revocation, email binding, one-time atomic redemption, and Manager approval gating.

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.10.4`)
- **State Management & Navigation:** GetX (`get`)
- **Backend & Auth:** Firebase Core, Firebase Authentication, Cloud Firestore
- **Local Storage / Backup:** Hive (`hive_flutter`)
- **UI Feedback:** `flutter_easyloading`
- **Reports & Utilities:** `pdf`, `printing`, `intl`, `crypto`, `file_picker`, `share_plus`

---

## Project Structure

```text
lib/
├── core/               # Theme, colors, permissions, shared widgets, utilities
├── data/
│   ├── local/hive/     # Hive initialization, local storage, backup/restore
│   ├── migration/      # Hive-to-Firestore migration & integrity verification
│   ├── models/         # User, Membership, Group, Invitation, Meal, Deposit, Expense, Note
│   ├── remote/firebase/# Firebase initialization, service layer, error mapping
│   └── repositories/   # Auth, Role, Group, Meal, Deposit, Expense, Mess, Notes
└── features/
    ├── auth/           # AuthGate, Login, Register, Forgot Password, Onboarding
    ├── mess/           # Dashboard, Meal Entry, Expenses, Payments, Summary, Reports,
    │                   # Contribution History, Bazaar, Invitations, Settings
    └── notes/          # Mess notes
```

### Firestore Collections

- `users/{uid}` — User profiles and active group references
- `invitations/{codeHash}` — SHA-256 hashed one-time group invitations
- `groups/{groupId}` — Group metadata and ownership
  - `members/{memberUid}` — Role (`manager` / `member`) and status (`pending` / `active` / `inactive` / `removed`)
  - `settings/general` & `settings/migration` — Group settings and migration checkpoints
  - `meals/{date}_{userId}` — Daily meal records
  - `deposits/{depositId}` — Member deposit/payment records
  - `expenses/{expenseId}` — Shared expense records
  - `notes/{noteId}`, `bazaarSchedule/{date}`, `shoppingList/{itemId}` — Migrated group utility records

---

## Data Source Status

- **Cloud Firestore (Active Source of Truth):** Authentication profiles, roles, groups, invitations, meals, deposits, expenses, monthly calculations, dashboard, and reports.
- **Hive (Backup & Remaining Local Features):** Original local Hive data is preserved as a read-only backup for migrated financial records; `members` list, `categories`, `bazaarSchedule`, `shoppingList`, and `notes` still use Hive locally until fully transitioned.

---

## Documentation

- [Firestore Schema](docs/firestore_schema.md)
- [Roles & Permissions](docs/roles_and_permissions.md)
- [Manager Provisioning](docs/manager_provisioning.md)
- [Invitation Security & Backend Notes](docs/invitation_security_and_backend.md)
- [Hive-to-Firestore Migration Guide](docs/hive_to_firestore_migration.md)

---

## Getting Started

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```
2. **Deploy Firestore rules and indexes (Firebase CLI):**
   ```bash
   firebase deploy --only firestore
   ```
3. **Run static analysis and tests:**
   ```bash
   dart analyze
   flutter test
   ```
4. **Run the app:**
   ```bash
   flutter run
   ```
