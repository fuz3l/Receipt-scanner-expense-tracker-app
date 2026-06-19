import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/models/transaction.dart';

part 'transaction_list_provider.g.dart';

@riverpod
class TransactionList extends _$TransactionList {
  @override
  Future<List<Transaction>> build() {
    return ref.watch(transactionRepositoryProvider).getAll();
  }

  Future<void> save(Transaction transaction) async {
    await ref.read(transactionRepositoryProvider).save(transaction);
    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    await ref.read(transactionRepositoryProvider).delete(id);
    ref.invalidateSelf();
  }
}
