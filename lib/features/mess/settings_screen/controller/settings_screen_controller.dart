import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/local/hive/hive_backup_service.dart';
import '../../../../data/migration/hive_migration_models.dart';
import '../../../../data/migration/hive_to_firestore_migration_service.dart';
import '../../../../data/models/group_model.dart';
import '../../../../data/models/membership_model.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';
import '../../../notes/controller/notes_controller.dart';
import '../../../notes/screen/notes_screen.dart';
import '../../invitations_screen/controller/invitations_screen_controller.dart';
import '../../invitations_screen/screen/invitations_screen.dart';

class SettingsScreenController extends GetxController {
  SettingsScreenController({
    HiveToFirestoreMigrationService? migrationService,
  }) : _viewModel = Get.find<MessViewModel>(),
       _authViewModel = Get.find<AuthViewModel>(),
       _backupService = HiveBackupService.instance,
       _migrationService =
           migrationService ?? HiveToFirestoreMigrationService();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final HiveBackupService _backupService;
  final HiveToFirestoreMigrationService _migrationService;

  final isBusy = false.obs;
  final editingGroupStatus = GroupStatus.active.obs;
  final lastMigrationStatus = Rxn<MigrationStatusModel>();

  static SettingsScreenController get instance =>
      Get.isRegistered<SettingsScreenController>()
      ? Get.find<SettingsScreenController>()
      : Get.put(SettingsScreenController());

  String get userDisplayName => _authViewModel.displayName;

  String get userEmail => _authViewModel.email;

  String get userRoleLabel => _authViewModel.roleLabel;

  bool get isManager => _authViewModel.isManager;

  GroupModel? get activeGroup => _authViewModel.activeGroup.value;

  GroupSettingsModel? get activeGroupSettings =>
      _authViewModel.activeGroupSettings.value;

  List<GroupModel> get userGroups => _authViewModel.userGroups.toList();

  bool get hasMultipleGroups => _authViewModel.hasMultipleGroups;

  bool get canManageGroups =>
      _authViewModel.hasPermission(AppPermission.manageGroups);

  bool get canManageInvitations =>
      _authViewModel.hasPermission(AppPermission.manageInvitations);

  bool get canTransferManager => _authViewModel.canTransferManager;

  Future<List<MembershipModel>> fetchTransferCandidates() async {
    if (!canTransferManager) return <MembershipModel>[];
    try {
      return await _authViewModel.fetchTransferCandidates();
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return <MembershipModel>[];
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return <MembershipModel>[];
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to load eligible members right now.'),
      );
      return <MembershipModel>[];
    }
  }

  Future<bool> transferManagerRole(MembershipModel target) async {
    if (!canTransferManager || isBusy.value) return false;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Transferring Manager role...'));
    try {
      await _authViewModel.transferManagerRole(targetUserId: target.userId);
      unawaited(
        AppEasyLoading.showSuccess(
          'Manager role transferred to ${target.displayName}.',
        ),
      );
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to transfer Manager role. Please try again.',
        ),
      );
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void openInvitationsScreen() {
    if (!_authViewModel.guardPermission(AppPermission.manageInvitations)) {
      return;
    }
    Get.to(
      () => const InvitationsScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<InvitationsScreenController>(
          () => InvitationsScreenController(),
        );
      }),
    );
  }

  bool get canExportBackup =>
      _authViewModel.hasPermission(AppPermission.exportBackup);

  bool get canManageData =>
      _authViewModel.hasPermission(AppPermission.restoreOrWipeData);

  void prepareEditGroupStatus(GroupStatus currentStatus) {
    editingGroupStatus.value = currentStatus;
  }

  void setEditingGroupStatus(GroupStatus? value) {
    if (value != null) {
      editingGroupStatus.value = value;
    }
  }

  Future<bool> createMessGroup({
    required String name,
    required String currencySymbol,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageGroups)) {
      return false;
    }
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      unawaited(
        AppEasyLoading.showError('Group name must be at least 2 characters.'),
      );
      return false;
    }

    if (isBusy.value) return false;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Creating mess group...'));
    try {
      await _authViewModel.createGroup(
        name: trimmedName,
        currencySymbol: currencySymbol.trim().isEmpty
            ? '৳'
            : currencySymbol.trim(),
      );
      unawaited(AppEasyLoading.showSuccess('Mess group created successfully.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to create mess group. Please try again.',
        ),
      );
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<bool> updateMessGroup({
    required String name,
    required String currencySymbol,
    required GroupStatus status,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageGroups)) {
      return false;
    }
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      unawaited(
        AppEasyLoading.showError('Group name must be at least 2 characters.'),
      );
      return false;
    }

    if (isBusy.value) return false;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Updating group...'));
    try {
      await _authViewModel.updateActiveGroup(
        name: trimmedName,
        status: status,
        currencySymbol: currencySymbol.trim().isEmpty
            ? '৳'
            : currencySymbol.trim(),
      );
      unawaited(AppEasyLoading.showSuccess('Mess group updated.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to update group. Please try again.'),
      );
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> switchGroup(String? groupId) async {
    if (groupId == null || groupId.isEmpty || isBusy.value) return;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Switching group...'));
    try {
      await _authViewModel.switchActiveGroup(groupId);
      unawaited(AppEasyLoading.showSuccess('Active group switched.'));
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to switch group. Please try again.'),
      );
    } finally {
      isBusy.value = false;
    }
  }

  Future<MigrationRunResult?> migrateLocalHiveToFirestore() async {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return null;
    }
    final group = activeGroup;
    final uid = _authViewModel.currentUser.value?.uid;
    if (group == null || uid == null) {
      unawaited(
        AppEasyLoading.showError(
          'Create or select a Mess Group before migrating.',
        ),
      );
      return null;
    }
    if (isBusy.value) return null;

    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Backing up & migrating data...'));
    try {
      final result = await _migrationService.migrateToGroup(
        groupId: group.id,
        managerUid: uid,
        isAuthorizedManager: isManager,
      );
      lastMigrationStatus.value = result.status;
      if (result.isSuccess) {
        final message = result.skippedBecauseAlreadyCompleted
            ? 'Already migrated & verified in Firestore.'
            : 'Migration completed and verified.';
        unawaited(AppEasyLoading.showSuccess(message));
      } else {
        unawaited(
          AppEasyLoading.showError(
            result.status.lastError ?? 'Migration verification failed.',
          ),
        );
      }
      return result;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return null;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Migration interrupted. Local Hive data is untouched; you can safely retry.',
        ),
      );
      return null;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> signOut() async {
    if (isBusy.value) return;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading('Signing out...'));
    try {
      await _authViewModel.signOut();
      if (Get.key.currentState?.canPop() ?? false) {
        Get.until((route) => route.isFirst);
      }
      unawaited(AppEasyLoading.showSuccess('Signed out successfully.'));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to sign out right now. Please try again.',
        ),
      );
    } finally {
      isBusy.value = false;
    }
  }

  void openNotes() {
    Get.to(() => const NotesScreen());
  }

  Future<void> exportBackup() async {
    if (!_authViewModel.guardPermission(AppPermission.exportBackup)) return;
    await _runBusyAction(() async {
      unawaited(AppEasyLoading.showLoading('Preparing backup...'));
      final fileName =
          'meal_khata_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final bytes = Uint8List.fromList(
        utf8.encode(_backupService.encodeBackup()),
      );
      unawaited(AppEasyLoading.dismiss(animation: false));
      final filePath = await FilePicker.saveFile(
        dialogTitle: 'Save backup file',
        fileName: fileName,
        allowedExtensions: const ['json'],
        type: FileType.custom,
        bytes: bytes,
      );

      if (filePath == null) {
        return;
      }

      unawaited(AppEasyLoading.showSuccess('Backup exported to $filePath'));
    });
  }

  Future<void> shareBackup() async {
    if (!_authViewModel.guardPermission(AppPermission.exportBackup)) return;
    await _runBusyAction(() async {
      unawaited(AppEasyLoading.showLoading('Preparing backup...'));
      final file = await _backupService.createTempBackupFile();
      unawaited(AppEasyLoading.dismiss(animation: false));
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Meal Khata backup',
        ),
      );
    });
  }

  Future<void> restoreBackup() async {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return;
    }
    await _runBusyAction(() async {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json'],
        allowMultiple: false,
      );

      final path = result?.files.single.path;
      if (path == null) {
        return;
      }

      unawaited(AppEasyLoading.showLoading('Restoring backup...'));
      final file = File(path);
      final backup = _backupService.decodeBackup(await file.readAsString());
      if (!_backupService.isValidBackup(backup)) {
        unawaited(
          AppEasyLoading.showError(
            'The selected file is not a valid Meal Khata backup.',
          ),
        );
        return;
      }

      _backupService.restoreBackup(backup);
      _viewModel.reload();
      NotesController.reloadIfRegistered();
      unawaited(AppEasyLoading.showSuccess('Backup restored successfully.'));
    });
  }

  void wipeAllData() {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return;
    }
    _viewModel.wipeAllData();
    NotesController.reloadIfRegistered();
    unawaited(AppEasyLoading.showSuccess('All data has been wiped.'));
  }

  Future<void> _runBusyAction(Future<void> Function() action) async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await action();
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Action failed. Please try again with a valid file.',
        ),
      );
    } finally {
      isBusy.value = false;
    }
  }
}
