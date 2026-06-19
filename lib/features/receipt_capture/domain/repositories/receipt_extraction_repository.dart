import '../models/extracted_receipt_data.dart';

abstract class ReceiptExtractionRepository {
  Future<ExtractedReceiptData> extractReceipt(String imagePath);
}

sealed class ReceiptExtractionException implements Exception {
  const ReceiptExtractionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NoInternetException extends ReceiptExtractionException {
  const NoInternetException()
      : super('No internet connection. Check your connection and try again.');
}

class BackendUnavailableException extends ReceiptExtractionException {
  const BackendUnavailableException()
      : super('The receipt extraction service is unreachable. Try again soon.');
}

class ExtractionTimeoutException extends ReceiptExtractionException {
  const ExtractionTimeoutException()
      : super('Receipt extraction timed out. Please try again.');
}

class ExtractionFailedException extends ReceiptExtractionException {
  const ExtractionFailedException()
      : super(
          'Gemini could not read this receipt clearly. Retake it in better lighting and try again.',
        );
}

class ReceiptParsingException extends ReceiptExtractionException {
  const ReceiptParsingException()
      : super('The extraction service returned data in an unexpected format.');
}
