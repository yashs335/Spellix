import 'dart:math';

import 'package:flutter/material.dart';

class LinePainter extends CustomPainter {
  final List<String> chars;
  final double radius;
  final List<int> selectedIndexes;
  final Offset? dragPosition;

  LinePainter(this.chars, this.radius, this.selectedIndexes, this.dragPosition);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);

    final points = selectedIndexes.map((i) {
      final angle = (2 * pi / chars.length) * i;
      return Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
    }).toList();

    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }

    if (points.isNotEmpty && dragPosition != null) {
      canvas.drawLine(points.last, dragPosition!, paint);
    }
  }

  @override
  bool shouldRepaint(covariant LinePainter old) => true;
}
