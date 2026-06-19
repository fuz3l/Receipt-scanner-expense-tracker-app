import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_scanner_app/features/dashboard/presentation/providers/dashboard_filter_provider.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/transaction.dart';

void main() {
  test('dashboard aggregation computes category sums and trend buckets', () {
    final transactions = [
      Transaction(
        id: '1',
        merchant: 'Cafe',
        date: DateTime(2026, 1, 2),
        items: const [],
        total: 12,
        category: 'Food',
        imagePath: '/tmp/1.jpg',
        createdAt: DateTime(2026, 1, 2),
      ),
      Transaction(
        id: '2',
        merchant: 'Train',
        date: DateTime(2026, 1, 2),
        items: const [],
        total: 8,
        category: 'Transport',
        imagePath: '/tmp/2.jpg',
        createdAt: DateTime(2026, 1, 2),
      ),
      Transaction(
        id: '3',
        merchant: 'Diner',
        date: DateTime(2026, 1, 3),
        items: const [],
        total: 20,
        category: 'Food',
        imagePath: '/tmp/3.jpg',
        createdAt: DateTime(2026, 1, 3),
      ),
    ];

    final summary = buildDashboardSummary(
      transactions,
      const DashboardFilterState(
        timeFilter: DashboardTimeFilter.allTime,
        category: null,
      ),
    );

    expect(summary.categoryTotals['Food'], 32);
    expect(summary.categoryTotals['Transport'], 8);
    expect(summary.trendBuckets.map((bucket) => bucket.total), [40]);
  });
}
