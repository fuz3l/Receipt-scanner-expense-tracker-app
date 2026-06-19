import '../models/transaction.dart';

abstract class TransactionRepository {
  Future<void> save(Transaction transaction);
  Future<List<Transaction>> getAll();
  Future<void> delete(String id);
}
