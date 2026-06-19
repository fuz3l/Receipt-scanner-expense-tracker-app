import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../domain/models/receipt_item.dart';
import '../../domain/models/transaction.dart';
import '../providers/review_edit_provider.dart';
import '../providers/transaction_list_provider.dart';

class ReviewEditScreen extends ConsumerWidget {
  const ReviewEditScreen({super.key});

  static const routeName = 'review-edit';
  static const routePath = '/review';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reviewEditProvider);
    final notifier = ref.read(reviewEditProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Review receipt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (state.clarityWarning != null)
            _WarningBanner(message: state.clarityWarning!),
          TextFormField(
            key: const Key('merchantField'),
            initialValue: state.merchant,
            decoration: const InputDecoration(labelText: 'Merchant'),
            textInputAction: TextInputAction.next,
            onChanged: notifier.updateMerchant,
          ),
          const SizedBox(height: 12),
          _DateField(
            date: state.date,
            onChanged: notifier.updateDate,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('categoryDropdown'),
            value: state.category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: receiptCategories
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  ),
                )
                .toList(),
            onChanged: notifier.updateCategory,
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('totalField'),
            initialValue: state.totalText,
            decoration: const InputDecoration(labelText: 'Total'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            onChanged: notifier.updateTotal,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Items',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton.filledTonal(
                onPressed: notifier.addItem,
                tooltip: 'Add item',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < state.items.length; index++)
            _ItemEditor(
              key: ValueKey('item-$index-${state.items[index].hashCode}'),
              item: state.items[index],
              onNameChanged: (value) => notifier.updateItemName(index, value),
              onPriceChanged: (value) => notifier.updateItemPrice(index, value),
              onRemove: () => notifier.removeItem(index),
            ),
          if (state.items.isEmpty)
            Text(
              'No items found. Add the visible receipt items before saving.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('saveTransactionButton'),
            onPressed: state.canSave ? () => _save(context, ref, state) : null,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    ReviewEditState state,
  ) async {
    final total = reviewParseAmount(state.totalText);
    if (total == null) return;

    final transaction = Transaction(
      id: state.editingId ?? const Uuid().v4(),
      merchant: state.merchant.trim(),
      date: state.date,
      items: state.items
          .map(
            (item) => ReceiptItem(
              name: item.name.trim().isEmpty ? null : item.name.trim(),
              price: reviewParseAmount(item.priceText),
            ),
          )
          .toList(growable: false),
      total: total,
      category: state.category ?? 'Other',
      imagePath: state.imagePath,
      createdAt: state.createdAt ?? DateTime.now(),
    );

    await ref.read(transactionListProvider.notifier).save(transaction);
    if (context.mounted) {
      context.goNamed(DashboardScreen.routeName);
    }
  }
}

class _WarningBanner extends StatelessWidget {
  const _WarningBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.14),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.6)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_outlined, color: Colors.amber),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.date,
    required this.onChanged,
  });

  final DateTime? date;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat.yMMMd();

    return InputDecorator(
      decoration: const InputDecoration(labelText: 'Date'),
      child: Row(
        children: [
          Expanded(
            child: Text(date == null ? 'No date selected' : formatter.format(date!)),
          ),
          IconButton(
            tooltip: 'Pick date',
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: date ?? now,
                firstDate: DateTime(now.year - 10),
                lastDate: DateTime(now.year + 1),
              );
              onChanged(picked);
            },
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Clear date',
            onPressed: () => onChanged(null),
            icon: const Icon(Icons.clear),
          ),
        ],
      ),
    );
  }
}

class _ItemEditor extends StatelessWidget {
  const _ItemEditor({
    required this.item,
    required this.onNameChanged,
    required this.onPriceChanged,
    required this.onRemove,
    super.key,
  });

  final ReviewItemForm item;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onPriceChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item.name,
              decoration: const InputDecoration(labelText: 'Item'),
              onChanged: onNameChanged,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: item.priceText,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: onPriceChanged,
            ),
          ),
          IconButton(
            tooltip: 'Remove item',
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
