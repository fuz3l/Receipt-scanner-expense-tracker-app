import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

part 'transaction_repository_impl.g.dart';

const transactionsBoxName = 'transactions';

@riverpod
TransactionRepository transactionRepository(Ref ref) {
  return HiveTransactionRepository(Hive.box<String>(transactionsBoxName));
}

class HiveTransactionRepository implements TransactionRepository {
  const HiveTransactionRepository(this._box);

  final Box<String> _box;

  @override
  Future<void> save(Transaction transaction) async {
    await _box.put(transaction.id, jsonEncode(transaction.toJson()));
  }

  @override
  Future<List<Transaction>> getAll() async {
    final transactions = <Transaction>[];

    for (final rawValue in _box.values) {
      final decoded = jsonDecode(rawValue);
      if (decoded is Map<String, dynamic>) {
        transactions.add(Transaction.fromJson(decoded));
      }
    }

    transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return transactions;
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
