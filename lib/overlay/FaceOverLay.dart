import 'dart:math';

import 'package:flutter/material.dart';

class FaceScannerOverlay extends StatefulWidget {
  final Rect rect;
  final List<Point<int>>? meshPoints;
  final Size previewSize;

  const FaceScannerOverlay({
    super.key,
    required this.rect,
    required this.previewSize,
    this.meshPoints,
  });

  @override
  State<FaceScannerOverlay> createState() => _FaceScannerOverlayState();
}

class _FaceScannerOverlayState extends State<FaceScannerOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, __) {
          return CustomPaint(
            painter: _AIFacePainter(
              rect: widget.rect,
              meshPoints: widget.meshPoints,
              progress: controller.value,
              previewSize: widget.previewSize,
              screenSize: MediaQuery.of(context).size,
            ),
          );
        },
      ),
    );
  }
}




class _AIFacePainter extends CustomPainter {
  final Rect rect;
  final List<Point<int>>? meshPoints;
  final double progress;
  final Size previewSize;
  final Size screenSize;

  _AIFacePainter({
    required this.rect,
    required this.meshPoints,
    required this.progress,
    required this.previewSize,
    required this.screenSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (meshPoints == null || meshPoints!.isEmpty) return;

    final meshPaint = Paint()
      ..color = Colors.cyanAccent
      ..strokeWidth = 1.2;

    final glowPaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final scaleX = screenSize.width / previewSize.height;
    final scaleY = screenSize.height / previewSize.width;

    final points = <Offset>[];

    // ============================
    // CONVERT MESH POINTS
    // ============================
    for (final p in meshPoints!) {
      double x = p.x * scaleX;
      double y = p.y * scaleY;

      // mirror front camera
      x = screenSize.width - x;

      points.add(Offset(x, y));
    }

    // ============================
    // DRAW GLOW DOTS
    // ============================
    for (final p in points) {
      canvas.drawCircle(p, 1.5, glowPaint);
      canvas.drawCircle(p, 0.8, meshPaint);
    }

    // ============================
    // DRAW CONNECTION LINES
    // ============================
    final linePaint = Paint()
      ..color = Colors.cyanAccent.withOpacity(0.6)
      ..strokeWidth = 0.8;

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], linePaint);
    }

    // ============================
    // SCAN LINE ANIMATION
    // ============================
    final scanY = rect.top + rect.height * progress;

    final scanPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Colors.cyanAccent.withOpacity(0.8),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromLTWH(rect.left, scanY - 20, rect.width, 40),
      );

    canvas.drawRect(
      Rect.fromLTWH(rect.left, scanY - 2, rect.width, 4),
      scanPaint,
    );

  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}







//

