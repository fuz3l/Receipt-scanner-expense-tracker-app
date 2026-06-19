import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../receipt_capture/domain/models/transaction.dart';
import '../../../receipt_capture/presentation/providers/review_edit_provider.dart';
import '../../../receipt_capture/presentation/providers/transaction_list_provider.dart';
import '../../../receipt_capture/presentation/screens/review_edit_screen.dart';
import 'dashboard_screen.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({
    required this.transactionId,
    super.key,
  });

  static const routeName = 'transaction-detail';
  static const routePath = '/transactions/:id';

  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Receipt detail')),
      body: transactions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text(error.toString())),
        data: (items) {
          Transaction? transaction;
          for (final item in items) {
            if (item.id == transactionId) {
              transaction = item;
              break;
            }
          }
          if (transaction == null) {
            return Center(
              child: FilledButton(
                onPressed: () => context.goNamed(DashboardScreen.routeName),
                child: const Text('Back to dashboard'),
              ),
            );
          }

          return _TransactionDetail(transaction: transaction);
        },
      ),
    );
  }
}

class _TransactionDetail extends ConsumerWidget {
  const _TransactionDetail({required this.transaction});

  final Transaction transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatter = DateFormat.yMMMd();
    final date = transaction.date ?? transaction.createdAt;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(transaction.merchant, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text('${transaction.category} • ${formatter.format(date)}'),
        const SizedBox(height: 18),
        Text('Total ${transaction.total.toStringAsFixed(2)}'),
        const SizedBox(height: 24),
        Text('Items', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (transaction.items.isEmpty)
          const Text('No item breakdown saved.')
        else
          for (final item in transaction.items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item.name ?? 'Unnamed item'),
              trailing: Text(
                item.price == null ? '-' : item.price!.toStringAsFixed(2),
              ),
            ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () {
            ref.read(reviewEditProvider.notifier).loadTransaction(transaction);
            context.goNamed(ReviewEditScreen.routeName);
          },
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Edit'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _confirmDelete(context, ref),
          icon: const Icon(Icons.delete_outline),
          label: const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete receipt?'),
        content: const Text('This saved transaction will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(transactionListProvider.notifier).delete(transaction.id);
    if (context.mounted) {
      context.goNamed(DashboardScreen.routeName);
    }
  }
}
