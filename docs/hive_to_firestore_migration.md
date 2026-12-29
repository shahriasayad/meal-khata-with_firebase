# Meal Khata — Hive to Cloud Firestore Migration & Recovery Guide (Step 6)

## 1. Inspected Hive Storage Architecture

All local data is stored in a single Hive box named **`messData`** (`HiveConstants.boxName`) without binary `TypeAdapter`s. Each key stores a JSON-encoded array string (`HiveService`):

| Hive Key | Model (`lib/data/models/`) | Key Relationships |
| :--- | :--- | :--- |
| `members` | `Member(id, name)` | Referenced by `MealEntry.memberId`, `Expense.memberId`, `Payment.memberId`, `BazaarScheduleEntry.memberId`; list order defines `sortOrder`. |
| `mealEntries` | `MealEntry(memberId, date, meals)` | `date` is `yyyy-MM-dd`; monthly meals filter by `date.startsWith(yyyy-MM)`. |
| `payments` | `Payment(id, memberId, month, amount, note)` | `id` is epoch-ms string parsed for `Payment.date`; `month` is `yyyy-MM`. |
| `expenses` | `Expense(id, date, amount, category, memberId, note)` | `date` is `yyyy-MM-dd`; `memberId` records purchaser; `category` matches `categories`. |
| `categories` | `List<String>` | Expense categories (defaults to `Groceries`, `Gas`, `Utilities`, `Miscellaneous`). |
| `notes` | `Note(id, title, content, createdAt, updatedAt)` | Preserves ISO-8601 `createdAt` and `updatedAt` timestamps. |
| `bazaarSchedule` | `BazaarScheduleEntry(date, memberId)` | Unique per `date` (`yyyy-MM-dd`). |
| `shoppingList` | `ShoppingItem(id, name, quantity, isCompleted)` | Unique per `id`. |

---

## 2. Old-to-New Firestore Mapping

All records are scoped to the Manager's active Firestore group (`groups/{groupId}/...`) with **deterministic document IDs** so repeated runs never create duplicates:

| Hive Source | Target Firestore Path | Deterministic Doc ID | Preserved Fields & Relationships |
| :--- | :--- | :--- | :--- |
| `members[i]` | `groups/{groupId}/members/{id}` | `member.id` | `userId = member.id`, `displayName = member.name`, `role = 'member'`, `status = 'inactive'` (non-Auth legacy member; keeps RBAC safe while preserving all foreign keys), `sortOrder = i`. |
| `mealEntries` | `groups/{groupId}/meals/{date}_{memberId}` | `${entry.date}_${entry.memberId}` | `groupId`, `userId = memberId`, `date`, `monthKey = date.substring(0, 7)`, exact `double` `meals`, `recordedBy`. |
| `payments` | `groups/{groupId}/deposits/{id}` | `payment.id` | `id`, `groupId`, `userId = memberId`, `monthKey = month`, `depositDate` (`Timestamp` from epoch-ms `id`), exact `double` `amount`, `note`, `recordedBy`. |
| `expenses` | `groups/{groupId}/expenses/{id}` | `expense.id` | `id`, `groupId`, `paidByUserId = memberId`, `date`, `monthKey = date.substring(0, 7)`, exact `double` `amount`, `category`, `note`, `recordedBy`. |
| `categories` | `groups/{groupId}/settings/general` | `general` | Merged into `GroupSettingsModel.expenseCategories` (no duplicates). |
| `notes` | `groups/{groupId}/notes/{id}` | `note.id` | `id`, `groupId`, `title`, `content`, `createdAt` (`Timestamp`), `updatedAt` (`Timestamp`), `recordedBy`. |
| `bazaarSchedule` | `groups/{groupId}/bazaarSchedule/{date}` | `entry.date` | `groupId`, `date`, `memberId`, `updatedBy`. |
| `shoppingList` | `groups/{groupId}/shoppingList/{id}` | `item.id` | `id`, `groupId`, `name`, `quantity`, `isCompleted`, `updatedBy`. |
| Migration state | `groups/{groupId}/settings/migration` | `migration` | `MigrationStatusModel` (`status`, `snapshotHash`, `backupFilePath`, `completedCollections`, `uploadedCounts`, `verified`, `errorLog`). |

---

## 3. Backup & Recovery Procedure

1. **Automatic Pre-Migration Backup:**
   - Before uploading any document, `HiveToFirestoreMigrationService.createVerifiedPreMigrationBackup()` exports the entire Hive `messData` box via `HiveBackupService`, writes a timestamped JSON file, re-reads it, and validates `isValidBackup(...)`.
   - The backup file path is recorded in `groups/{groupId}/settings/migration.backupFilePath`.
   - **Original Hive data is never modified or deleted during Step 6.**
2. **Manual Backup (Recommended Before Running Migration):**
   - Open **Menu → Settings → Backup & Restore → Save Backup** to store an extra copy in user-accessible storage.
3. **Recovery Procedure (if Migration Fails or Local Data Needs Restore):**
   - Because Hive records remain untouched during migration, local app operation continues normally if migration fails or is interrupted.
   - To restore from any saved backup JSON file: open **Menu → Settings → Backup & Restore → Restore Backup** (or programmatically via `HiveBackupService.instance.restoreFromJsonFile(file)` followed by `MessViewModel.reload()` and `NotesController.reloadIfRegistered()`).

---

## 4. Safety, Idempotency & Data Integrity Verification

- **Frozen Snapshot Against Concurrent Edits:** At migration start, `captureFrozenSnapshot()` creates an immutable in-memory snapshot and computes its SHA-256 `snapshotHash` so edits during upload cannot produce cross-collection inconsistencies.
- **Chunked Batching & Retries:** Uploads run in deterministic batches of 200 writes (well below Firestore's 500-write batch limit) with automatic retry/backoff and persistent error logging.
- **Safe Resumption & Re-runs:** `completedCollections` + `snapshotHash` let interrupted migrations resume without re-uploading completed collections, and already-completed identical snapshots skip redundant writes and re-run verification.
- **Mandatory Post-Migration Verification (`MigrationIntegrityVerifier`):**
  - Migration is **never** marked `completed` until Firestore read-back passes 100% against the frozen Hive snapshot on:
    - Record counts & exact document ID sets across all 8 collections.
    - Exact meal counts, deposit amounts/timestamps, expense amounts/categories, and `groupId` associations.
    - Per-month meal rates, active report days, and per-member balances (`grossCost - paid`) matching `MessViewModel` formulas.
