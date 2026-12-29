import '../../data/models/membership_model.dart';

enum AppPermission {
  viewGroupData,
  viewReports,
  manageGroups,
  manageMeals,
  manageDeposits,
  manageExpenses,
  manageBazaar,
  manageMembers,
  approveMembershipRequests,
  manageInvitations,
  manageCategories,
  exportBackup,
  restoreOrWipeData,
}

class RolePermissionService {
  static const Set<AppPermission> _memberPermissions = <AppPermission>{
    AppPermission.viewGroupData,
    AppPermission.viewReports,
  };

  static const Set<AppPermission> _managerPermissions = <AppPermission>{
    AppPermission.viewGroupData,
    AppPermission.viewReports,
    AppPermission.manageGroups,
    AppPermission.manageMeals,
    AppPermission.manageDeposits,
    AppPermission.manageExpenses,
    AppPermission.manageBazaar,
    AppPermission.manageMembers,
    AppPermission.approveMembershipRequests,
    AppPermission.manageInvitations,
    AppPermission.manageCategories,
    AppPermission.exportBackup,
    AppPermission.restoreOrWipeData,
  };

  static bool hasPermission({
    required bool isAuthenticated,
    required MemberRole role,
    required AppPermission permission,
    MembershipStatus? membershipStatus,
  }) {
    if (!isAuthenticated) {
      return false;
    }

    if (membershipStatus != null && !membershipStatus.isActive) {
      return false;
    }

    if (role.isManager) {
      return _managerPermissions.contains(permission);
    }

    return _memberPermissions.contains(permission);
  }

  static bool canAccessGroup({
    required bool isAuthenticated,
    required String targetGroupId,
    required MembershipModel? membership,
  }) {
    if (!isAuthenticated || targetGroupId.trim().isEmpty) {
      return false;
    }
    if (membership == null) {
      return false;
    }
    return membership.groupId == targetGroupId && membership.isActive;
  }

  static bool canManageGroup({
    required bool isAuthenticated,
    required String targetGroupId,
    required MembershipModel? membership,
  }) {
    return canAccessGroup(
          isAuthenticated: isAuthenticated,
          targetGroupId: targetGroupId,
          membership: membership,
        ) &&
        membership!.role.isManager;
  }

  RolePermissionService._();
}
