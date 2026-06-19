import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/capture_provider.dart';
import '../providers/receipt_extraction_provider.dart';
import '../providers/review_edit_provider.dart';
import 'camera_screen.dart';
import 'review_edit_screen.dart';

class ProcessingScreen extends ConsumerStatefulWidget {
  const ProcessingScreen({super.key});

  static const routeName = 'processing';
  static const routePath = '/processing';

  @override
  ConsumerState<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends ConsumerState<ProcessingScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_started) return;
    _started = true;

    final receipt = ref.read(captureProvider).receipt;
    if (receipt == null) return;

    Future.microtask(() {
      ref.read(receiptExtractionProvider.notifier).extract(receipt.imagePath);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(receiptExtractionProvider, (previous, next) {
      final data = next.valueOrNull;
      if (data != null) {
        final receipt = ref.read(captureProvider).receipt;
        if (receipt == null) return;
        ref.read(reviewEditProvider.notifier).loadExtractedData(
              data: data,
              imagePath: receipt.imagePath,
            );
        context.goNamed(ReviewEditScreen.routeName);
      }
    });

    final receipt = ref.watch(captureProvider).receipt;
    final extraction = ref.watch(receiptExtractionProvider);

    if (receipt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reading receipt')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.goNamed(CameraScreen.routeName),
            child: const Text('Capture a receipt'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Reading receipt')),
      body: extraction.when(
        loading: () => const _LoadingReceipt(),
        data: (_) => const _LoadingReceipt(),
        error: (error, stackTrace) => _ProcessingError(
          message: error.toString(),
          onRetry: () => ref.read(receiptExtractionProvider.notifier).retry(),
          onRetake: () => context.goNamed(CameraScreen.routeName),
        ),
      ),
    );
  }
}

class _LoadingReceipt extends StatelessWidget {
  const _LoadingReceipt();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 18),
          Text('Reading your receipt...'),
        ],
      ),
    );
  }
}

class _ProcessingError extends StatelessWidget {
  const _ProcessingError({
    required this.message,
    required this.onRetry,
    required this.onRetake,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onRetake;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onRetake,
              child: const Text('Retake photo'),
            ),
          ],
        ),
      ),
    );
  }
}
