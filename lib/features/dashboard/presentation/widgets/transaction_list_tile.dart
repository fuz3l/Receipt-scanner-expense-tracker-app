import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../receipt_capture/domain/models/transaction.dart';

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    required this.transaction,
    required this.onTap,
    super.key,
  });

  final Transaction transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat.yMMMd();
    final date = transaction.date ?? transaction.createdAt;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      title: Text(transaction.merchant),
      subtitle: Text('${transaction.category} • ${formatter.format(date)}'),
      trailing: Text(
        transaction.total.toStringAsFixed(2),
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
