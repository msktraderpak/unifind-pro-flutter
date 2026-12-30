// File: lib/widgets/custom_painters.dart
// Purpose: Pure Flutter CustomPainter graphics (Barcode, Lost/Found Chart, Team Strip).
// Sections: [PIN] Barcode Painter | [ADMIN] Stats Chart Painter | [TEAM] Team Strip

import 'package:flutter/material.dart';
import '../core/app_theme.dart';

// ===== [PIN] BARCODE PAINTER =====
// Draws a crisp fake-free deterministic barcode from the ticket code
class TicketBarcode extends StatelessWidget {
  final String code;
  const TicketBarcode({super.key, required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 46,
            width: double.infinity,
            child: CustomPaint(painter: _BarcodePainter(code)),
          ),
          const SizedBox(height: 6),
          Text(
            code,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w800,
              letterSpacing: 3,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final String code;
  _BarcodePainter(this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black87;
    final units = code.codeUnits;
    double x = 0;
    int idx = 0;
    while (x < size.width) {
      final val = units[idx % units.length];
      final barW = ((val + idx) % 3 == 0) ? 3.5 : (((val + idx) % 2 == 0) ? 2.0 : 1.2);
      final gapW = ((val * (idx + 1)) % 3 == 0) ? 3.0 : 1.8;
      if (x + barW <= size.width) {
        canvas.drawRect(Rect.fromLTWH(x, 0, barW, size.height), paint);
      }
      x += barW + gapW;
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) =>
      oldDelegate.code != code;
}

// ===== [ADMIN] STATS CHART PAINTER =====
// Draws a clean bar chart comparing Lost, Found, Matched, and Handover counts
class StatsBarChart extends StatelessWidget {
  final int lostCount;
  final int foundCount;
  final int matchedCount;
  final int handoverCount;

  const StatsBarChart({
    super.key,
    required this.lostCount,
    required this.foundCount,
    required this.matchedCount,
    required this.handoverCount,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['Lost', 'Found', 'Matched', 'Handover'];
    final values = [lostCount, foundCount, matchedCount, handoverCount];
    final colors = [
      AppTheme.lostRed,
      AppTheme.foundGreen,
      AppTheme.cyan,
      AppTheme.gold,
    ];

    return SizedBox(
      height: 145,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: const Size(double.infinity, 115),
              painter: _BarChartPainter(values: values, colors: colors),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              4,
              (i) => Text(
                '${labels[i]} (${values[i]})',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;

  _BarChartPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = values.fold<int>(1, (a, b) => a > b ? a : b);
    final slotW = size.width / values.length;
    final barW = slotW * 0.44;
    final baseLine = size.height - 6;

    final axisPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.35)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(0, baseLine), Offset(size.width, baseLine), axisPaint);

    for (int i = 0; i < values.length; i++) {
      final ratio = values[i] / maxVal;
      final barH = (ratio * (size.height - 20)).clamp(6.0, size.height - 20);
      final left = i * slotW + (slotW - barW) / 2;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, baseLine - barH, barW, barH),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = colors[i]);
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}

// ===== [TEAM] REAL-PHOTO HORIZONTAL STRIP =====
// Displays the real team strip asset (Maryam | Shehryar | Bilal)
class TeamPhotoStrip extends StatelessWidget {
  final double height;
  const TeamPhotoStrip({super.key, this.height = 115});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        'assets/images/team_strip.png',
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: height,
          alignment: Alignment.center,
          color: AppTheme.navyLight,
          child: const Text(
            'Maryam (242182) | Shehryar (242148) | Bilal (242181)',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}