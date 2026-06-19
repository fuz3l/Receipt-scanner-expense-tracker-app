import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/extracted_receipt_data.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/receipt_item.dart';
import 'package:receipt_scanner_app/features/receipt_capture/presentation/providers/review_edit_provider.dart';

void main() {
  test('editing item prices recalculates total until manual override', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(reviewEditProvider.notifier);
    notifier.loadExtractedData(
      data: const ExtractedReceiptData(
        merchant: 'Market',
        date: null,
        items: [
          ReceiptItem(name: 'Milk', price: 2),
          ReceiptItem(name: 'Bread', price: 3),
        ],
        total: 5,
        category: 'Groceries',
      ),
      imagePath: '/tmp/receipt.jpg',
    );

    notifier.updateItemPrice(0, '4.25');
    expect(container.read(reviewEditProvider).totalText, '7.25');

    notifier.updateTotal('10.00');
    notifier.updateItemPrice(1, '1.00');
    expect(container.read(reviewEditProvider).totalText, '10.00');
  });
}
