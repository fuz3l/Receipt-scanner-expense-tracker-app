import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../receipt_capture/domain/models/transaction.dart';
import '../../../receipt_capture/presentation/providers/transaction_list_provider.dart';

part 'dashboard_filter_provider.g.dart';

enum DashboardTimeFilter {
  thisMonth,
  lastMonth,
  allTime,
}

class DashboardFilterState {
  const DashboardFilterState({
    required this.timeFilter,
    required this.category,
  });

  const DashboardFilterState.initial()
      : timeFilter = DashboardTimeFilter.thisMonth,
        category = null;

  final DashboardTimeFilter timeFilter;
  final String? category;

  DashboardFilterState copyWith({
    DashboardTimeFilter? timeFilter,
    String? category,
    bool clearCategory = false,
  }) {
    return DashboardFilterState(
      timeFilter: timeFilter ?? this.timeFilter,
      category: clearCategory ? null : category ?? this.category,
    );
  }
}

class DashboardTrendBucket {
  const DashboardTrendBucket({
    required this.label,
    required this.total,
  });

  final String label;
  final double total;
}

class DashboardSummary {
  const DashboardSummary({
    required this.allTransactions,
    required this.filteredTransactions,
    required this.categoryTotals,
    required this.trendBuckets,
  });

  final List<Transaction> allTransactions;
  final List<Transaction> filteredTransactions;
  final Map<String, double> categoryTotals;
  final List<DashboardTrendBucket> trendBuckets;

  bool get hasNoTransactions => allTransactions.isEmpty;
  bool get hasNoFilteredResults =>
      allTransactions.isNotEmpty && filteredTransactions.isEmpty;
}

@riverpod
class DashboardFilter extends _$DashboardFilter {
  @override
  DashboardFilterState build() {
    return const DashboardFilterState.initial();
  }

  void setTimeFilter(DashboardTimeFilter filter) {
    state = state.copyWith(timeFilter: filter, clearCategory: true);
  }

  void setCategory(String? category) {
    state = category == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(category: category);
  }
}

@riverpod
Future<DashboardSummary> dashboardSummary(Ref ref) async {
  final transactions = await ref.watch(transactionListProvider.future);
  final filter = ref.watch(dashboardFilterProvider);
  return buildDashboardSummary(transactions, filter);
}

DashboardSummary buildDashboardSummary(
  List<Transaction> transactions,
  DashboardFilterState filter,
) {
  final byTime = _filterByTime(transactions, filter.timeFilter);
  final categoryTotals = _categoryTotals(byTime);
  final byCategory = filter.category == null
      ? byTime
      : byTime
          .where((transaction) => transaction.category == filter.category)
          .toList(growable: false);

  return DashboardSummary(
    allTransactions: transactions,
    filteredTransactions: byCategory,
    categoryTotals: categoryTotals,
    trendBuckets: _trendBuckets(byCategory, filter.timeFilter),
  );
}

List<Transaction> _filterByTime(
  List<Transaction> transactions,
  DashboardTimeFilter filter,
) {
  final now = DateTime.now();
  final thisMonthStart = DateTime(now.year, now.month);
  final nextMonthStart = DateTime(now.year, now.month + 1);
  final lastMonthStart = DateTime(now.year, now.month - 1);

  return transactions.where((transaction) {
    final date = transaction.date ?? transaction.createdAt;
    return switch (filter) {
      DashboardTimeFilter.allTime => true,
      DashboardTimeFilter.thisMonth =>
        !date.isBefore(thisMonthStart) && date.isBefore(nextMonthStart),
      DashboardTimeFilter.lastMonth =>
        !date.isBefore(lastMonthStart) && date.isBefore(thisMonthStart),
    };
  }).toList(growable: false);
}

Map<String, double> _categoryTotals(List<Transaction> transactions) {
  final totals = <String, double>{};
  for (final transaction in transactions) {
    totals.update(
      transaction.category,
      (value) => value + transaction.total,
      ifAbsent: () => transaction.total,
    );
  }
  return totals;
}

List<DashboardTrendBucket> _trendBuckets(
  List<Transaction> transactions,
  DashboardTimeFilter filter,
) {
  final totals = <String, double>{};

  for (final transaction in transactions) {
    final date = transaction.date ?? transaction.createdAt;
    final label = filter == DashboardTimeFilter.allTime
        ? '${date.year}-${date.month.toString().padLeft(2, '0')}'
        : '${date.day}/${date.month}';

    totals.update(
      label,
      (value) => value + transaction.total,
      ifAbsent: () => transaction.total,
    );
  }

  return totals.entries
      .map((entry) => DashboardTrendBucket(label: entry.key, total: entry.value))
      .toList(growable: false);
}
