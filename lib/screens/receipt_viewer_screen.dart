import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ReceiptViewerScreen extends StatefulWidget {
  final String imageUrl;

  const ReceiptViewerScreen({super.key, required this.imageUrl});

  @override
  State<ReceiptViewerScreen> createState() => _ReceiptViewerScreenState();
}

class _ReceiptViewerScreenState extends State<ReceiptViewerScreen> {
  final TransformationController _transformationController = TransformationController();
  TapDownDetails? _doubleTapDetails;

  double get _currentScale => _transformationController.value.getMaxScaleOnAxis();

  void _toggleZoom() {
    final tapPosition = _doubleTapDetails?.localPosition;
    if (tapPosition == null) return;

    if (_currentScale > 1.05) {
      _transformationController.value = Matrix4.identity();
      return;
    }

    const double targetScale = 2.5;
    final dx = -tapPosition.dx * (targetScale - 1);
    final dy = -tapPosition.dy * (targetScale - 1);

    _transformationController.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(targetScale, targetScale, 1, 1);
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onDoubleTapDown: (details) => _doubleTapDetails = details,
        onDoubleTap: _toggleZoom,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: 1.0,
                maxScale: 6.0,
                boundaryMargin: EdgeInsets.zero,
                panEnabled: true,
                scaleEnabled: true,
                constrained: true,
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (_, __) => const CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 32),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            const Positioned(
              bottom: 40,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Double tap or pinch to zoom',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}