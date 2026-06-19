import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/captured_receipt.dart';

part 'capture_provider.g.dart';

enum CaptureSource {
  camera,
  gallery,
}

class CaptureState {
  const CaptureState({
    required this.receipt,
    required this.source,
  });

  const CaptureState.empty()
      : receipt = null,
        source = null;

  final CapturedReceipt? receipt;
  final CaptureSource? source;

  bool get hasReceipt => receipt != null;
}

@riverpod
class Capture extends _$Capture {
  @override
  CaptureState build() {
    return const CaptureState.empty();
  }

  Future<CapturedReceipt> saveCapture({
    required String sourcePath,
    required CaptureSource source,
  }) async {
    final savedImagePath = await _copyImageToAppDirectory(sourcePath);
    final receipt = CapturedReceipt(
      imagePath: savedImagePath,
      capturedAt: DateTime.now(),
    );

    state = CaptureState(receipt: receipt, source: source);
    return receipt;
  }

  void clear() {
    state = const CaptureState.empty();
  }

  Future<String> _copyImageToAppDirectory(String sourcePath) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final receiptsDirectory = Directory(
      p.join(appDirectory.path, 'captured_receipts'),
    );

    if (!receiptsDirectory.existsSync()) {
      await receiptsDirectory.create(recursive: true);
    }

    final extension = p.extension(sourcePath).isEmpty
        ? '.jpg'
        : p.extension(sourcePath).toLowerCase();
    final fileName =
        'receipt_${DateTime.now().microsecondsSinceEpoch}$extension';
    final destinationPath = p.join(receiptsDirectory.path, fileName);

    return File(sourcePath).copy(destinationPath).then((file) => file.path);
  }
}
