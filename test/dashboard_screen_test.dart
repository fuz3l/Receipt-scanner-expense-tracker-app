import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:receipt_scanner_app/core/theme/app_theme.dart';
import 'package:receipt_scanner_app/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:receipt_scanner_app/features/receipt_capture/data/repositories/transaction_repository_impl.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/models/transaction.dart';
import 'package:receipt_scanner_app/features/receipt_capture/domain/repositories/transaction_repository.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  testWidgets('dashboard screen shows first launch empty state', (tester) async {
    final repository = MockTransactionRepository();
    when(() => repository.getAll()).thenAnswer((_) async => <Transaction>[]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const DashboardScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No receipts yet'), findsOneWidget);
    expect(find.text('Scan receipt'), findsWidgets);
  });
}
