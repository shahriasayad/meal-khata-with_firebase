import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/localization/locale_controller.dart';
import '../../../../data/models/mess_models.dart';
import '../../view_models/mess_view_model.dart';

class ContributionHistoryController extends GetxController {
  ContributionHistoryController() : _viewModel = Get.find<MessViewModel>();

  static const int pageSize = 25;

  final MessViewModel _viewModel;

  final selectedMemberId = RxnString();
  final selectedMonth = RxnString();
  final selectedYear = RxnString();
  final dateRange = Rxn<DateTimeRange>();

  // Paginated multi-month Firestore history (loaded on demand so opening the
  // screen for the active month costs zero extra reads).
  final paginatedHistory = <Payment>[].obs;
  final isShowingAllHistory = false.obs;
  final isLoadingHistory = false.obs;
  final isLoadingMore = false.obs;
  final hasMoreHistory = false.obs;
  final historyError = RxnString();
  Object? _lastCursor;

  static ContributionHistoryController get instance =>
      Get.isRegistered<ContributionHistoryController>()
      ? Get.find<ContributionHistoryController>()
      : Get.put(ContributionHistoryController());

  List<Member> get members => _viewModel.members.toList();

  String get currencySymbol => _viewModel.currencySymbol.value;

  String get activeMonthLabel => _viewModel.monthLabel;

  bool get isUsingFirestore => _viewModel.isUsingFirestoreDeposits;

  bool get isLoadingDeposits =>
      isShowingAllHistory.value
      ? isLoadingHistory.value
      : _viewModel.isDepositsLoading.value;

  String? get depositsError =>
      isShowingAllHistory.value
      ? historyError.value
      : _viewModel.depositsError.value;

  void retrySync() {
    if (isShowingAllHistory.value) {
      unawaited(loadAllHistory(refresh: true));
    } else {
      _viewModel.retryDepositsSync();
    }
  }

  void resetSessionState() {
    clearFilters();
    paginatedHistory.clear();
    isShowingAllHistory.value = false;
    isLoadingHistory.value = false;
    isLoadingMore.value = false;
    hasMoreHistory.value = false;
    historyError.value = null;
    _lastCursor = null;
  }

  Future<void> loadAllHistory({bool refresh = false}) async {
    if (!_viewModel.isUsingFirestoreDeposits) return;
    if (isLoadingHistory.value) return;
    if (!refresh && isShowingAllHistory.value && paginatedHistory.isNotEmpty) {
      return;
    }

    isShowingAllHistory.value = true;
    isLoadingHistory.value = true;
    historyError.value = null;
    _lastCursor = null;

    try {
      final resolvedMonthKey =
          (selectedYear.value != null && selectedMonth.value != null)
          ? '${selectedYear.value}-${selectedMonth.value}'
          : null;
      final page = await _viewModel.fetchDepositsPage(
        limit: pageSize,
        memberId: selectedMemberId.value,
        monthKey: resolvedMonthKey,
      );
      paginatedHistory.assignAll(page.items);
      _lastCursor = page.lastCursor;
      hasMoreHistory.value = page.hasMore;
    } catch (_) {
      historyError.value =
          LocaleController.currentL10n.unableToLoadContributions;
    } finally {
      isLoadingHistory.value = false;
    }
  }

  Future<void> loadMoreHistory() async {
    if (!_viewModel.isUsingFirestoreDeposits ||
        !isShowingAllHistory.value ||
        !hasMoreHistory.value ||
        isLoadingMore.value ||
        isLoadingHistory.value) {
      return;
    }

    isLoadingMore.value = true;
    historyError.value = null;
    try {
      final resolvedMonthKey =
          (selectedYear.value != null && selectedMonth.value != null)
          ? '${selectedYear.value}-${selectedMonth.value}'
          : null;
      final page = await _viewModel.fetchDepositsPage(
        limit: pageSize,
        startAfterCursor: _lastCursor,
        memberId: selectedMemberId.value,
        monthKey: resolvedMonthKey,
      );
      final existingIds = paginatedHistory.map((p) => p.id).toSet();
      final additions = page.items
          .where((p) => !existingIds.contains(p.id))
          .toList();
      paginatedHistory.addAll(additions);
      _lastCursor = page.lastCursor;
      hasMoreHistory.value = page.hasMore;
    } catch (_) {
      historyError.value =
          LocaleController.currentL10n.unableToLoadOlderContributions;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void switchToActiveMonthOnly() {
    isShowingAllHistory.value = false;
    historyError.value = null;
  }

  void ensureHistoryLoadedForFilters() {
    if (!_viewModel.isUsingFirestoreDeposits) return;
    final needsCrossMonth =
        selectedYear.value != null ||
        selectedMonth.value != null ||
        dateRange.value != null;
    if (needsCrossMonth) {
      unawaited(loadAllHistory(refresh: true));
    }
  }

  List<Payment> get _sourcePayments {
    if (isShowingAllHistory.value && _viewModel.isUsingFirestoreDeposits) {
      // Merge active month's live payments so newly added/edited deposits in
      // the active month appear immediately alongside paginated history.
      final byId = <String, Payment>{
        for (final p in paginatedHistory) p.id: p,
      };
      for (final p in _viewModel.payments) {
        byId[p.id] = p;
      }
      return byId.values.toList();
    }
    return _viewModel.payments.toList();
  }

  List<String> get availableYears {
    final currentYear = DateTime.now().year;
    final years = <String>{
      ..._sourcePayments.map((p) => p.date.year.toString()),
      currentYear.toString(),
      (currentYear - 1).toString(),
    }.toList()
      ..sort((a, b) => b.compareTo(a));
    return years;
  }

  List<String> get availableMonths {
    return const [
      '01',
      '02',
      '03',
      '04',
      '05',
      '06',
      '07',
      '08',
      '09',
      '10',
      '11',
      '12',
    ];
  }

  List<Payment> get filteredContributions {
    var list = _sourcePayments;

    if (selectedMemberId.value != null && selectedMemberId.value!.isNotEmpty) {
      list = list.where((p) => p.memberId == selectedMemberId.value).toList();
    }
    if (selectedYear.value != null && selectedYear.value!.isNotEmpty) {
      list = list
          .where((p) => p.date.year.toString() == selectedYear.value)
          .toList();
    }
    if (selectedMonth.value != null && selectedMonth.value!.isNotEmpty) {
      list = list
          .where(
            (p) =>
                p.date.month.toString().padLeft(2, '0') == selectedMonth.value,
          )
          .toList();
    }
    if (dateRange.value != null) {
      final rawStart = dateRange.value!.start;
      final rawEnd = dateRange.value!.end;
      final startDay = DateTime(rawStart.year, rawStart.month, rawStart.day);
      final endExclusive = DateTime(rawEnd.year, rawEnd.month, rawEnd.day + 1);
      list = list
          .where(
            (p) => !p.date.isBefore(startDay) && p.date.isBefore(endExclusive),
          )
          .toList();
    }

    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  double get totalContribution =>
      filteredContributions.fold(0.0, (sum, p) => sum + p.amount);

  String getMemberName(String id) {
    final match = members.firstWhereOrNull((m) => m.id == id);
    return match?.name ?? LocaleController.currentL10n.formerMember;
  }

  void clearFilters() {
    selectedMemberId.value = null;
    selectedMonth.value = null;
    selectedYear.value = null;
    dateRange.value = null;
  }
}
