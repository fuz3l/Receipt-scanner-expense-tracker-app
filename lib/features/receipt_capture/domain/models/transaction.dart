import 'package:freezed_annotation/freezed_annotation.dart';

import 'receipt_item.dart';

part 'transaction.freezed.dart';
part 'transaction.g.dart';

@freezed
class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required String merchant,
    required DateTime? date,
    required List<ReceiptItem> items,
    required double total,
    required String category,
    required String imagePath,
    required DateTime createdAt,
  }) = _Transaction;

  factory Transaction.fromJson(Map<String, dynamic> json) =>
      _$TransactionFromJson(json);
}
