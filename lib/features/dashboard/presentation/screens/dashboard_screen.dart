import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../receipt_capture/presentation/screens/camera_screen.dart';
import '../providers/dashboard_filter_provider.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/spending_trend_chart.dart';
import '../widgets/transaction_list_tile.dart';
import 'transaction_detail_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  static const routeName = 'dashboard';
  static const routePath = '/';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    final filter = ref.watch(dashboardFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipts'),
        actions: [
          IconButton(
            tooltip: 'Scan receipt',
            onPressed: () => context.goNamed(CameraScreen.routeName),
            icon: const Icon(Icons.document_scanner_outlined),
          ),
        ],
      ),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text(error.toString())),
        data: (data) {
          if (data.hasNoTransactions) {
            return _EmptyFirstLaunch(
              onScan: () => context.goNamed(CameraScreen.routeName),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _TimeFilters(selected: filter.timeFilter),
              const SizedBox(height: 18),
              CategoryPieChart(
                categoryTotals: data.categoryTotals,
                selectedCategory: filter.category,
                onCategorySelected: (category) {
                  ref.read(dashboardFilterProvider.notifier).setCategory(category);
                },
              ),
              const SizedBox(height: 18),
              SpendingTrendChart(buckets: data.trendBuckets),
              const SizedBox(height: 18),
              if (filter.category != null)
                InputChip(
                  label: Text(filter.category!),
                  onDeleted: () {
                    ref.read(dashboardFilterProvider.notifier).setCategory(null);
                  },
                ),
              if (data.hasNoFilteredResults)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: Center(child: Text('No receipts match this filter.')),
                )
              else
                for (final transaction in data.filteredTransactions)
                  TransactionListTile(
                    transaction: transaction,
                    onTap: () => context.goNamed(
                      TransactionDetailScreen.routeName,
                      pathParameters: {'id': transaction.id},
                    ),
                  ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.goNamed(CameraScreen.routeName),
        tooltip: 'Scan receipt',
        child: const Icon(Icons.add_a_photo_outlined),
      ),
    );
  }
}

class _TimeFilters extends ConsumerWidget {
  const _TimeFilters({required this.selected});

  final DashboardTimeFilter selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 8,
      children: [
        for (final filter in DashboardTimeFilter.values)
          ChoiceChip(
            label: Text(_labelFor(filter)),
            selected: selected == filter,
            onSelected: (_) {
              ref.read(dashboardFilterProvider.notifier).setTimeFilter(filter);
            },
          ),
      ],
    );
  }

  String _labelFor(DashboardTimeFilter filter) {
    return switch (filter) {
      DashboardTimeFilter.thisMonth => 'This month',
      DashboardTimeFilter.lastMonth => 'Last month',
      DashboardTimeFilter.allTime => 'All time',
    };
  }
}

class _EmptyFirstLaunch extends StatelessWidget {
  const _EmptyFirstLaunch({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 56),
            const SizedBox(height: 16),
            Text(
              'No receipts yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Scan your first receipt to start tracking spending.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onScan,
              icon: const Icon(Icons.document_scanner_outlined),
              label: const Text('Scan receipt'),
            ),
          ],
        ),
      ),
    );
  }
}
