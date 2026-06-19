import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/models/extracted_receipt_data.dart';
import '../../domain/models/receipt_item.dart';
import '../../domain/repositories/receipt_extraction_repository.dart';
import '../datasources/receipt_api_client.dart';

part 'receipt_extraction_repository_impl.g.dart';

@riverpod
ReceiptExtractionRepository receiptExtractionRepository(
  Ref ref,
) {
  return ReceiptExtractionRepositoryImpl(ref.watch(receiptApiClientProvider));
}

class ReceiptExtractionRepositoryImpl implements ReceiptExtractionRepository {
  const ReceiptExtractionRepositoryImpl(this._apiClient);

  final ReceiptApiClient _apiClient;

  @override
  Future<ExtractedReceiptData> extractReceipt(String imagePath) async {
    try {
      final response = await _apiClient.extractReceipt(imagePath);
      return _mapResponse(response);
    } on ReceiptApiException catch (error) {
      throw _mapApiException(error);
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on SocketException catch (error) {
      throw _mapSocketException(error);
    } on FileSystemException {
      throw const ReceiptParsingException();
    }
  }

  ExtractedReceiptData _mapResponse(Map<String, dynamic> response) {
    if (response['error'] == 'extraction_failed') {
      throw const ExtractionFailedException();
    }

    final items = response['items'];
    if (items is! List) {
      throw const ReceiptParsingException();
    }

    return ExtractedReceiptData(
      merchant: _stringOrNull(response['merchant']),
      date: _dateOrNull(response['date']),
      items: items.map(_mapItem).toList(growable: false),
      total: _doubleOrNull(response['total']),
      category: _stringOrNull(response['category']),
    );
  }

  ReceiptItem _mapItem(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const ReceiptParsingException();
    }

    return ReceiptItem(
      name: _stringOrNull(value['name']),
      price: _doubleOrNull(value['price']),
    );
  }

  ReceiptExtractionException _mapApiException(ReceiptApiException error) {
    return switch (error.error) {
      ReceiptApiError.noInternet => const NoInternetException(),
      ReceiptApiError.backendUnavailable => const BackendUnavailableException(),
      ReceiptApiError.timeout => const ExtractionTimeoutException(),
      ReceiptApiError.extractionFailed => const ExtractionFailedException(),
      ReceiptApiError.invalidResponse => const ReceiptParsingException(),
    };
  }

  ReceiptExtractionException _mapDioException(DioException error) {
    final responseError = error.response?.data;
    if (responseError is Map && responseError['error'] == 'extraction_failed') {
      return const ExtractionFailedException();
    }

    return switch (error.type) {
      DioExceptionType.connectionError => error.error is SocketException
          ? _mapSocketException(error.error! as SocketException)
          : const BackendUnavailableException(),
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        const ExtractionTimeoutException(),
      DioExceptionType.badResponse => const BackendUnavailableException(),
      DioExceptionType.cancel => const BackendUnavailableException(),
      DioExceptionType.badCertificate => const BackendUnavailableException(),
      DioExceptionType.unknown => error.error is SocketException
          ? _mapSocketException(error.error! as SocketException)
          : const BackendUnavailableException(),
    };
  }

  ReceiptExtractionException _mapSocketException(SocketException error) {
    final message = error.message.toLowerCase();
    if (message.contains('failed host lookup') ||
        message.contains('network is unreachable') ||
        message.contains('no address associated')) {
      return const NoInternetException();
    }

    return const BackendUnavailableException();
  }

  String? _stringOrNull(Object? value) {
    if (value == null) return null;
    if (value is String) return value;
    throw const ReceiptParsingException();
  }

  DateTime? _dateOrNull(Object? value) {
    if (value == null) return null;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    throw const ReceiptParsingException();
  }

  double? _doubleOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    throw const ReceiptParsingException();
  }
}
