import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'appcolors.dart';
import 'stockdata.dart';

class PriceSparkline extends StatelessWidget {
  const PriceSparkline({super.key, required this.points});

  final List<StockData> points;

  @override
  Widget build(BuildContext context) {
    final visible = points.where((point) => point.sales.isFinite).toList()
      ..sort((a, b) => a.minute.compareTo(b.minute));
    if (visible.length < 2) {
      return const SizedBox(
        height: 160,
        child: Center(child: Text('No demo price history')),
      );
    }
    return Semantics(
      label: 'Demo price history, ${visible.length} data points',
      child: SizedBox(
        width: double.infinity,
        height: 160,
        child: CustomPaint(painter: _SparklinePainter(visible)),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter(this.points);
  final List<StockData> points;

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 8.0;
    final width = math.max(0.0, size.width - padding * 2);
    final height = math.max(0.0, size.height - padding * 2);
    final minPrice = points.map((p) => p.sales).reduce(math.min);
    final maxPrice = points.map((p) => p.sales).reduce(math.max);
    final firstTime = points.first.minute.millisecondsSinceEpoch;
    final timeSpan = math.max(
      1,
      points.last.minute.millisecondsSinceEpoch - firstTime,
    );
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final x =
          padding +
          width * (point.minute.millisecondsSinceEpoch - firstTime) / timeSpan;
      final y =
          padding +
          height *
              (maxPrice == minPrice
                  ? 0.5
                  : (maxPrice - point.sales) / (maxPrice - minPrice));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.purpleTheme
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_SparklinePainter oldDelegate) =>
      oldDelegate.points != points;
}
