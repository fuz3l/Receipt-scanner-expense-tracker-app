import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'receipt_api_client.g.dart';

const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

@riverpod
Dio receiptDio(Ref ref) {
  return Dio(
    BaseOptions(
      baseUrl: _apiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: const {
        'Content-Type': 'application/json',
      },
    ),
  );
}

@riverpod
ReceiptApiClient receiptApiClient(Ref ref) {
  return ReceiptApiClient(ref.watch(receiptDioProvider));
}

class ReceiptApiClient {
  const ReceiptApiClient(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> extractReceipt(String imagePath) async {
    if (_apiBaseUrl.isEmpty) {
      throw const ReceiptApiException(
        ReceiptApiError.backendUnavailable,
        'API_BASE_URL is not configured.',
      );
    }

    final imageFile = File(imagePath);
    final bytes = await imageFile.readAsBytes();
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/extract-receipt',
      data: {
        'imageBase64': base64Encode(bytes),
        'mimeType': _mimeTypeForPath(imagePath),
      },
    );

    final data = response.data;
    if (data == null) {
      throw const ReceiptApiException(
        ReceiptApiError.invalidResponse,
        'Backend returned an empty response.',
      );
    }

    return data;
  }

  String _mimeTypeForPath(String imagePath) {
    return switch (p.extension(imagePath).toLowerCase()) {
      '.png' => 'image/png',
      '.webp' => 'image/webp',
      '.heic' => 'image/heic',
      '.heif' => 'image/heif',
      _ => 'image/jpeg',
    };
  }
}

enum ReceiptApiError {
  noInternet,
  backendUnavailable,
  timeout,
  extractionFailed,
  invalidResponse,
}

class ReceiptApiException implements Exception {
  const ReceiptApiException(this.error, this.message);

  final ReceiptApiError error;
  final String message;

  @override
  String toString() => message;
}
