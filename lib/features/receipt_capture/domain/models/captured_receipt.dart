import 'package:freezed_annotation/freezed_annotation.dart';

part 'captured_receipt.freezed.dart';

@freezed
class CapturedReceipt with _$CapturedReceipt {
  const factory CapturedReceipt({
    required String imagePath,
    required DateTime capturedAt,
  }) = _CapturedReceipt;
}
