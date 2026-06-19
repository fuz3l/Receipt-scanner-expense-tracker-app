import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../providers/capture_provider.dart';
import '../widgets/camera_preview_widget.dart';
import 'image_preview_screen.dart';

enum _CameraLoadState {
  loading,
  ready,
  denied,
  noCamera,
  error,
}

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  static const routeName = 'camera';
  static const routePath = '/camera';

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  CameraController? _cameraController;
  _CameraLoadState _loadState = _CameraLoadState.loading;
  String? _message;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initializeCamera());
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    setState(() {
      _loadState = _CameraLoadState.loading;
      _message = null;
    });

    try {
      final permission = await Permission.camera.request();

      if (!permission.isGranted) {
        if (!mounted) return;
        setState(() {
          _loadState = _CameraLoadState.denied;
          _message = 'Camera permission is required to scan receipts.';
        });
        return;
      }

      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _loadState = _CameraLoadState.noCamera;
          _message = 'No camera is available on this device.';
        });
        return;
      }

      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }

      await _cameraController?.dispose();
      setState(() {
        _cameraController = controller;
        _loadState = _CameraLoadState.ready;
      });
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadState = error.code == 'CameraAccessDenied'
            ? _CameraLoadState.denied
            : _CameraLoadState.error;
        _message = error.description ?? 'Unable to start the camera.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadState = _CameraLoadState.error;
        _message = 'Unable to start the camera. $error';
      });
    }
  }

  Future<void> _capturePhoto() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized || _isBusy) {
      return;
    }

    setState(() => _isBusy = true);
    try {
      final image = await controller.takePicture();
      await _saveAndPreview(image.path, CaptureSource.camera);
    } catch (error) {
      _showSnackBar('Could not capture photo. $error');
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _pickImage() async {
    if (_isBusy) return;

    setState(() => _isBusy = true);
    try {
      final image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      await _saveAndPreview(image.path, CaptureSource.gallery);
    } catch (error) {
      _showSnackBar('Could not pick photo. $error');
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _saveAndPreview(String path, CaptureSource source) async {
    try {
      await ref.read(captureProvider.notifier).saveCapture(
            sourcePath: path,
            source: source,
          );

      if (!mounted) return;
      context.goNamed(ImagePreviewScreen.routeName);
    } catch (error) {
      _showSnackBar('Could not save photo. $error');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: _buildBody()),
            if (_loadState == _CameraLoadState.ready)
              Positioned(
                left: 0,
                right: 0,
                bottom: 28,
                child: _CameraControls(
                  isBusy: _isBusy,
                  onCapture: _capturePhoto,
                  onPickImage: _pickImage,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    final controller = _cameraController;

    return switch (_loadState) {
      _CameraLoadState.loading => const Center(
          child: CircularProgressIndicator(),
        ),
      _CameraLoadState.ready when controller != null => CameraPreviewWidget(
          controller: controller,
        ),
      _CameraLoadState.denied => _CameraMessage(
          icon: Icons.camera_alt_outlined,
          title: 'Camera permission denied',
          message: _message ?? 'Camera permission is required.',
          actionLabel: 'Open settings',
          onAction: openAppSettings,
          secondaryActionLabel: 'Pick from gallery',
          onSecondaryAction: _pickImage,
        ),
      _CameraLoadState.noCamera => _CameraMessage(
          icon: Icons.no_photography_outlined,
          title: 'No camera found',
          message: _message ?? 'This device does not have an available camera.',
          actionLabel: 'Pick from gallery',
          onAction: _pickImage,
        ),
      _ => _CameraMessage(
          icon: Icons.error_outline,
          title: 'Camera unavailable',
          message: _message ?? 'The camera could not be started.',
          actionLabel: 'Try again',
          onAction: _initializeCamera,
          secondaryActionLabel: 'Pick from gallery',
          onSecondaryAction: _pickImage,
        ),
    };
  }
}

class _CameraControls extends StatelessWidget {
  const _CameraControls({
    required this.isBusy,
    required this.onCapture,
    required this.onPickImage,
  });

  final bool isBusy;
  final VoidCallback onCapture;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.filledTonal(
          onPressed: isBusy ? null : onPickImage,
          tooltip: 'Pick from gallery',
          icon: const Icon(Icons.photo_library_outlined),
        ),
        const SizedBox(width: 32),
        SizedBox.square(
          dimension: 76,
          child: IconButton(
            onPressed: isBusy ? null : onCapture,
            tooltip: 'Capture receipt',
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              disabledBackgroundColor: Colors.white38,
              shape: const CircleBorder(),
            ),
            icon: isBusy
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  )
                : const Icon(Icons.camera_alt, size: 34),
          ),
        ),
        const SizedBox(width: 72),
      ],
    );
  }
}

class _CameraMessage extends StatelessWidget {
  const _CameraMessage({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: Colors.white70),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: onAction,
              child: Text(actionLabel),
            ),
            if (secondaryActionLabel != null && onSecondaryAction != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onSecondaryAction,
                child: Text(secondaryActionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
