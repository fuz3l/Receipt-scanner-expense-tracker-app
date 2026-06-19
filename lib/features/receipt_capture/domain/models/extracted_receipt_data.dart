import 'package:freezed_annotation/freezed_annotation.dart';

import 'receipt_item.dart';

part 'extracted_receipt_data.freezed.dart';

@freezed
class ExtractedReceiptData with _$ExtractedReceiptData {
  const factory ExtractedReceiptData({
    required String? merchant,
    required DateTime? date,
    required List<ReceiptItem> items,
    required double? total,
    required String? category,
  }) = _ExtractedReceiptData;
}
