import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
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

  Future<void> changeLanguage(String languageCode) async {
    final localeController = LocaleController.instance;
    if (localeController.languageCode == languageCode) return;
    await localeController.setLanguageCode(languageCode);
    final l10n = LocaleController.currentL10n;
    unawaited(
      AppEasyLoading.showSuccess(
        languageCode == 'bn'
            ? l10n.languageChangedBangla
            : l10n.languageChangedEnglish,
      ),
    );
  }

  Future<List<MembershipModel>> fetchTransferCandidates() async {
    if (!canTransferManager) return <MembershipModel>[];
    final l10n = LocaleController.currentL10n;
    try {
      return await _authViewModel.fetchTransferCandidates();
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return <MembershipModel>[];
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return <MembershipModel>[];
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToLoadEligibleMembers));
      return <MembershipModel>[];
    }
  }

  Future<bool> transferManagerRole(MembershipModel target) async {
    if (!canTransferManager || isBusy.value) return false;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading(l10n.transferringManagerRole));
    try {
      await _authViewModel.transferManagerRole(targetUserId: target.userId);
      unawaited(
        AppEasyLoading.showSuccess(
          l10n.managerRoleTransferred(target.displayName),
        ),
      );
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToTransferManager));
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
    final l10n = LocaleController.currentL10n;
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      unawaited(AppEasyLoading.showError(l10n.groupNameMinLengthError));
      return false;
    }

    if (isBusy.value) return false;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading(l10n.creatingMessGroup));
    try {
      await _authViewModel.createGroup(
        name: trimmedName,
        currencySymbol: currencySymbol.trim().isEmpty
            ? '৳'
            : currencySymbol.trim(),
      );
      unawaited(AppEasyLoading.showSuccess(l10n.messGroupCreated));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToCreateGroup));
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
    final l10n = LocaleController.currentL10n;
    final trimmedName = name.trim();
    if (trimmedName.length < 2) {
      unawaited(AppEasyLoading.showError(l10n.groupNameMinLengthError));
      return false;
    }

    if (isBusy.value) return false;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading(l10n.updatingGroup));
    try {
      await _authViewModel.updateActiveGroup(
        name: trimmedName,
        status: status,
        currencySymbol: currencySymbol.trim().isEmpty
            ? '৳'
            : currencySymbol.trim(),
      );
      unawaited(AppEasyLoading.showSuccess(l10n.messGroupUpdated));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToUpdateGroup));
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> switchGroup(String? groupId) async {
    if (groupId == null || groupId.isEmpty || isBusy.value) return;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading(l10n.switchingGroup));
    try {
      await _authViewModel.switchActiveGroup(groupId);
      unawaited(AppEasyLoading.showSuccess(l10n.activeGroupSwitched));
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToSwitchGroup));
    } finally {
      isBusy.value = false;
    }
  }

  Future<MigrationRunResult?> migrateLocalHiveToFirestore() async {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return null;
    }
    final l10n = LocaleController.currentL10n;
    final group = activeGroup;
    final uid = _authViewModel.currentUser.value?.uid;
    if (group == null || uid == null) {
      unawaited(AppEasyLoading.showError(l10n.selectGroupBeforeMigrating));
      return null;
    }
    if (isBusy.value) return null;

    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading(l10n.migratingData));
    try {
      final result = await _migrationService.migrateToGroup(
        groupId: group.id,
        managerUid: uid,
        isAuthorizedManager: isManager,
      );
      lastMigrationStatus.value = result.status;
      if (result.isSuccess) {
        final message = result.skippedBecauseAlreadyCompleted
            ? l10n.alreadyMigrated
            : l10n.migrationCompleted;
        unawaited(AppEasyLoading.showSuccess(message));
      } else {
        unawaited(
          AppEasyLoading.showError(
            result.status.lastError ?? l10n.migrationVerificationFailed,
          ),
        );
      }
      return result;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return null;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.migrationInterrupted));
      return null;
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> signOut() async {
    if (isBusy.value) return;
    final l10n = LocaleController.currentL10n;
    isBusy.value = true;
    unawaited(AppEasyLoading.showLoading(l10n.msgSigningOut));
    try {
      await _authViewModel.signOut();
      if (Get.key.currentState?.canPop() ?? false) {
        Get.until((route) => route.isFirst);
      }
      unawaited(AppEasyLoading.showSuccess(l10n.msgSignedOutSuccess));
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.msgSignOutFailed));
    } finally {
      isBusy.value = false;
    }
  }

  void openNotes() {
    Get.to(() => const NotesScreen());
  }

  Future<void> exportBackup() async {
    if (!_authViewModel.guardPermission(AppPermission.exportBackup)) return;
    final l10n = LocaleController.currentL10n;
    await _runBusyAction(() async {
      unawaited(AppEasyLoading.showLoading(l10n.preparingBackup));
      final fileName =
          'meal_khata_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final bytes = Uint8List.fromList(
        utf8.encode(_backupService.encodeBackup()),
      );
      unawaited(AppEasyLoading.dismiss(animation: false));
      final filePath = await FilePicker.saveFile(
        dialogTitle: l10n.saveBackupFileTitle,
        fileName: fileName,
        allowedExtensions: const ['json'],
        type: FileType.custom,
        bytes: bytes,
      );

      if (filePath == null) {
        return;
      }

      unawaited(AppEasyLoading.showSuccess(l10n.backupExportedTo(filePath)));
    });
  }

  Future<void> shareBackup() async {
    if (!_authViewModel.guardPermission(AppPermission.exportBackup)) return;
    final l10n = LocaleController.currentL10n;
    await _runBusyAction(() async {
      unawaited(AppEasyLoading.showLoading(l10n.preparingBackup));
      final file = await _backupService.createTempBackupFile();
      unawaited(AppEasyLoading.dismiss(animation: false));
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: l10n.mealKhataBackupText,
        ),
      );
    });
  }

  Future<void> restoreBackup() async {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return;
    }
    final l10n = LocaleController.currentL10n;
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

      unawaited(AppEasyLoading.showLoading(l10n.restoringBackup));
      final file = File(path);
      final backup = _backupService.decodeBackup(await file.readAsString());
      if (!_backupService.isValidBackup(backup)) {
        unawaited(AppEasyLoading.showError(l10n.invalidBackupFile));
        return;
      }

      _backupService.restoreBackup(backup);
      _viewModel.reload();
      NotesController.reloadIfRegistered();
      unawaited(AppEasyLoading.showSuccess(l10n.backupRestoredSuccess));
    });
  }

  void wipeAllData() {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return;
    }
    final l10n = LocaleController.currentL10n;
    _viewModel.wipeAllData();
    NotesController.reloadIfRegistered();
    unawaited(AppEasyLoading.showSuccess(l10n.allDataWiped));
  }

  Future<void> _runBusyAction(Future<void> Function() action) async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      await action();
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          LocaleController.currentL10n.actionFailedValidFile,
        ),
      );
    } finally {
      isBusy.value = false;
    }
  }
}
