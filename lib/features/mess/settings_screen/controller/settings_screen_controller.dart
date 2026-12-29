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
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';
import '../../../notes/controller/notes_controller.dart';
import '../../../notes/screen/notes_screen.dart';

class SettingsScreenController extends GetxController {
  SettingsScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>(),
      _backupService = HiveBackupService.instance;

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final HiveBackupService _backupService;

  final isBusy = false.obs;

  static SettingsScreenController get instance =>
      Get.isRegistered<SettingsScreenController>()
      ? Get.find<SettingsScreenController>()
      : Get.put(SettingsScreenController());

  String get userDisplayName => _authViewModel.displayName;

  String get userEmail => _authViewModel.email;

  String get userRoleLabel => _authViewModel.roleLabel;

  bool get isManager => _authViewModel.isManager;

  bool get canExportBackup =>
      _authViewModel.hasPermission(AppPermission.exportBackup);

  bool get canManageData =>
      _authViewModel.hasPermission(AppPermission.restoreOrWipeData);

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
