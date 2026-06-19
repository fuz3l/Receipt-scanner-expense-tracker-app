import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/transaction_detail_screen.dart';
import '../../features/receipt_capture/presentation/screens/camera_screen.dart';
import '../../features/receipt_capture/presentation/screens/image_preview_screen.dart';
import '../../features/receipt_capture/presentation/screens/processing_screen.dart';
import '../../features/receipt_capture/presentation/screens/review_edit_screen.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: DashboardScreen.routePath,
    routes: [
      GoRoute(
        path: DashboardScreen.routePath,
        name: DashboardScreen.routeName,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: TransactionDetailScreen.routePath,
        name: TransactionDetailScreen.routeName,
        builder: (context, state) => TransactionDetailScreen(
          transactionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: CameraScreen.routePath,
        name: CameraScreen.routeName,
        builder: (context, state) => const CameraScreen(),
      ),
      GoRoute(
        path: ImagePreviewScreen.routePath,
        name: ImagePreviewScreen.routeName,
        builder: (context, state) => const ImagePreviewScreen(),
      ),
      GoRoute(
        path: ProcessingScreen.routePath,
        name: ProcessingScreen.routeName,
        builder: (context, state) => const ProcessingScreen(),
      ),
      GoRoute(
        path: ReviewEditScreen.routePath,
        name: ReviewEditScreen.routeName,
        builder: (context, state) => const ReviewEditScreen(),
      ),
    ],
  );
}
