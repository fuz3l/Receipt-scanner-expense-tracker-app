import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_scanner_app/core/theme/app_theme.dart';
import 'package:receipt_scanner_app/features/receipt_capture/data/repositories/transaction_repository_impl.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/extracted_receipt_data.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/receipt_item.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/transaction.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/repositories/transaction_repository.dart';
import 'package:receipt_scanner_app/features/receipt_capture/presentation/providers/review_edit_provider.dart';
import 'package:receipt_scanner_app/features/receipt_capture/presentation/screens/review_edit_screen.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  testWidgets(
    'review edit screen renders extracted fields and disables save when required fields are empty',
    (tester) async {
      final repository = MockTransactionRepository();
      when(() => repository.getAll()).thenAnswer((_) async => <Transaction>[]);

      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      container.read(reviewEditProvider.notifier).loadExtractedData(
            data: const ExtractedReceiptData(
              merchant: 'Corner Store',
              date: null,
              items: [ReceiptItem(name: 'Tea', price: 3.5)],
              total: 3.5,
              category: 'Groceries',
            ),
            imagePath: '/tmp/receipt.jpg',
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const ReviewEditScreen(),
          ),
        ),
      );

      expect(find.text('Corner Store'), findsOneWidget);
      expect(find.text('Tea'), findsOneWidget);
      expect(find.text('3.50'), findsNWidgets(2));

      await tester.enterText(find.byKey(const Key('merchantField')), '');
      await tester.pump();

      final saveButton = tester.widget<FilledButton>(
        find.byKey(const Key('saveTransactionButton')),
      );
      expect(saveButton.onPressed, isNull);
    },
  );
}
