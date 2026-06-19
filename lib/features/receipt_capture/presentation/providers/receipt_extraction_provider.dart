import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/repositories/receipt_extraction_repository_impl.dart';
import '../../domain/models/extracted_receipt_data.dart';

part 'receipt_extraction_provider.g.dart';

@Riverpod(keepAlive: true)
class ReceiptExtraction extends _$ReceiptExtraction {
  String? _lastImagePath;

  @override
  FutureOr<ExtractedReceiptData?> build() {
    return null;
  }

  Future<void> extract(String imagePath) async {
    _lastImagePath = imagePath;
    state = const AsyncLoading();

    state = await AsyncValue.guard(() {
      return ref
          .read(receiptExtractionRepositoryProvider)
          .extractReceipt(imagePath);
    });
  }

  Future<void> retry() async {
    final imagePath = _lastImagePath;
    if (imagePath == null) return;

    await extract(imagePath);
  }
}
