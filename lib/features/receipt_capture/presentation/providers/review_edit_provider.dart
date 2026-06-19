import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/extracted_receipt_data.dart';
import '../../domain/models/receipt_item.dart';
import '../../domain/models/transaction.dart';

part 'review_edit_provider.g.dart';

const receiptCategories = [
  'Food',
  'Transport',
  'Shopping',
  'Groceries',
  'Entertainment',
  'Bills',
  'Other',
];

class ReviewItemForm {
  const ReviewItemForm({
    required this.name,
    required this.priceText,
  });

  factory ReviewItemForm.fromItem(ReceiptItem item) {
    return ReviewItemForm(
      name: item.name ?? '',
      priceText: item.price == null ? '' : _formatNumber(item.price!),
    );
  }

  final String name;
  final String priceText;

  ReviewItemForm copyWith({
    String? name,
    String? priceText,
  }) {
    return ReviewItemForm(
      name: name ?? this.name,
      priceText: priceText ?? this.priceText,
    );
  }
}

class ReviewEditState {
  const ReviewEditState({
    required this.editingId,
    required this.imagePath,
    required this.createdAt,
    required this.merchant,
    required this.date,
    required this.items,
    required this.totalText,
    required this.category,
    required this.totalManuallyEdited,
    required this.clarityWarning,
  });

  const ReviewEditState.empty()
      : editingId = null,
        imagePath = '',
        createdAt = null,
        merchant = '',
        date = null,
        items = const [],
        totalText = '',
        category = null,
        totalManuallyEdited = false,
        clarityWarning = null;

  final String? editingId;
  final String imagePath;
  final DateTime? createdAt;
  final String merchant;
  final DateTime? date;
  final List<ReviewItemForm> items;
  final String totalText;
  final String? category;
  final bool totalManuallyEdited;
  final String? clarityWarning;

  bool get canSave {
    return merchant.trim().isNotEmpty && _parseAmount(totalText) != null;
  }

  double get itemsTotal {
    return items.fold(0, (sum, item) => sum + (_parseAmount(item.priceText) ?? 0));
  }

  ReviewEditState copyWith({
    String? editingId,
    String? imagePath,
    DateTime? createdAt,
    String? merchant,
    DateTime? date,
    List<ReviewItemForm>? items,
    String? totalText,
    String? category,
    bool? totalManuallyEdited,
    String? clarityWarning,
    bool clearDate = false,
    bool clearCategory = false,
    bool clearClarityWarning = false,
  }) {
    return ReviewEditState(
      editingId: editingId ?? this.editingId,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      merchant: merchant ?? this.merchant,
      date: clearDate ? null : date ?? this.date,
      items: items ?? this.items,
      totalText: totalText ?? this.totalText,
      category: clearCategory ? null : category ?? this.category,
      totalManuallyEdited: totalManuallyEdited ?? this.totalManuallyEdited,
      clarityWarning:
          clearClarityWarning ? null : clarityWarning ?? this.clarityWarning,
    );
  }
}

@riverpod
class ReviewEdit extends _$ReviewEdit {
  @override
  ReviewEditState build() {
    return const ReviewEditState.empty();
  }

  void loadExtractedData({
    required ExtractedReceiptData data,
    required String imagePath,
  }) {
    final hasLowClaritySignal = data.items.isEmpty || (data.total ?? 0) == 0;
    state = ReviewEditState(
      editingId: null,
      imagePath: imagePath,
      createdAt: null,
      merchant: data.merchant ?? '',
      date: data.date,
      items: data.items.map(ReviewItemForm.fromItem).toList(),
      totalText: data.total == null ? '' : _formatNumber(data.total!),
      category: receiptCategories.contains(data.category) ? data.category : null,
      totalManuallyEdited: false,
      clarityWarning: hasLowClaritySignal
          ? 'This receipt may be unclear. Retake it with better lighting or a straighter angle if the fields look wrong.'
          : null,
    );
  }

  void loadTransaction(Transaction transaction) {
    state = ReviewEditState(
      editingId: transaction.id,
      imagePath: transaction.imagePath,
      createdAt: transaction.createdAt,
      merchant: transaction.merchant,
      date: transaction.date,
      items: transaction.items.map(ReviewItemForm.fromItem).toList(),
      totalText: _formatNumber(transaction.total),
      category: receiptCategories.contains(transaction.category)
          ? transaction.category
          : null,
      totalManuallyEdited: true,
      clarityWarning: null,
    );
  }

  void updateMerchant(String value) {
    state = state.copyWith(merchant: value);
  }

  void updateDate(DateTime? value) {
    state = value == null ? state.copyWith(clearDate: true) : state.copyWith(date: value);
  }

  void updateCategory(String? value) {
    state = value == null
        ? state.copyWith(clearCategory: true)
        : state.copyWith(category: value);
  }

  void updateTotal(String value) {
    state = state.copyWith(totalText: value, totalManuallyEdited: true);
  }

  void addItem() {
    state = state.copyWith(
      items: [...state.items, const ReviewItemForm(name: '', priceText: '')],
    );
  }

  void removeItem(int index) {
    final items = [...state.items]..removeAt(index);
    state = _withItemsAndMaybeRecalculatedTotal(items);
  }

  void updateItemName(int index, String value) {
    final items = [...state.items];
    items[index] = items[index].copyWith(name: value);
    state = state.copyWith(items: items);
  }

  void updateItemPrice(int index, String value) {
    final items = [...state.items];
    items[index] = items[index].copyWith(priceText: value);
    state = _withItemsAndMaybeRecalculatedTotal(items);
  }

  ReviewEditState _withItemsAndMaybeRecalculatedTotal(
    List<ReviewItemForm> items,
  ) {
    final itemTotal = items.fold<double>(
      0,
      (sum, item) => sum + (_parseAmount(item.priceText) ?? 0),
    );

    return state.copyWith(
      items: items,
      totalText: state.totalManuallyEdited ? state.totalText : _formatNumber(itemTotal),
    );
  }
}

double? reviewParseAmount(String value) => _parseAmount(value);

String _formatNumber(double value) {
  return value.toStringAsFixed(2);
}

double? _parseAmount(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}
