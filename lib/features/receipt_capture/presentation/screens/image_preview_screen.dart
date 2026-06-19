import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:go_router/go_router.dart';

import '../providers/capture_provider.dart';
import 'camera_screen.dart';
import 'processing_screen.dart';

class ImagePreviewScreen extends ConsumerWidget {
  const ImagePreviewScreen({super.key});

  static const routeName = 'image-preview';
  static const routePath = '/preview';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final captureState = ref.watch(captureProvider);
    final receipt = captureState.receipt;

    if (receipt == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Preview')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.goNamed(CameraScreen.routeName),
            child: const Text('Capture a receipt'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.file(
                File(receipt.imagePath),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Text('Unable to load captured image.'),
                  );
                },
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 24,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        ref.read(captureProvider.notifier).clear();
                        context.goNamed(CameraScreen.routeName);
                      },
                      child: const Text('Retake'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        final canProcess = await _canProcessOnline(context);
                        if (canProcess && context.mounted) {
                          context.goNamed(ProcessingScreen.routeName);
                        }
                      },
                      child: const Text('Use this photo'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _canProcessOnline(BuildContext context) async {
    while (context.mounted) {
      final results = await Connectivity().checkConnectivity();
      if (!results.contains(ConnectivityResult.none)) {
        return true;
      }

      if (!context.mounted) return false;

      final shouldWait = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Internet needed'),
          content: const Text(
            'This photo needs an internet connection before it can be processed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Wait'),
            ),
          ],
        ),
      );

      if (shouldWait != true) return false;
    }

    return false;
  }
}
