import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../domain/entities/place.dart';

/// Simulated map widget (PRD §FR-HOME-001)
/// Renders a styled canvas map with animated current-location pulse,
/// pickup and drop pins when set. No real GPS or map SDK required.
class SimulatedMapWidget extends StatefulWidget {
  final Place? pickup;
  final Place? destination;

  const SimulatedMapWidget({
    super.key,
    this.pickup,
    this.destination,
  });

  @override
  State<SimulatedMapWidget> createState() => _SimulatedMapWidgetState();
}

class _SimulatedMapWidgetState extends State<SimulatedMapWidget>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  late AnimationController _routeController;
  late Animation<double> _routeAnim;

  // Simulated current-location dot position (relative, 0–1)
  final Offset _currentLocationRel = const Offset(0.5, 0.55);

  @override
  void initState() {
    super.initState();

    // Pulse animation for current-location marker
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeOut),
    );

    // Route draw-in animation
    _routeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _routeAnim = CurvedAnimation(
      parent: _routeController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void didUpdateWidget(covariant SimulatedMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Animate route when both pickup and destination are set
    if (widget.pickup != null && widget.destination != null) {
      _routeController.forward(from: 0.0);
    } else {
      _routeController.reverse();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _routeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseAnim, _routeAnim]),
      builder: (context, _) {
        return Semantics(
          label: widget.pickup != null && widget.destination != null 
              ? 'Interactive map showing route from ${widget.pickup!.name} to ${widget.destination!.name}'
              : 'Interactive map showing current location',
          child: CustomPaint(
            painter: _MapPainter(
              isDark: isDark,
              pulseValue: _pulseAnim.value,
              routeProgress: _routeAnim.value,
              currentLocationRel: _currentLocationRel,
              hasRoute:
                  widget.pickup != null && widget.destination != null,
            ),
          child: Stack(
            children: [
              // ─── Compass ──────────────────────────────────────────────
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: (isDark
                            ? AppColors.surfaceDark
                            : AppColors.surfaceLight)
                        .withOpacity(0.92),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(Icons.navigation_rounded,
                      size: 18,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight),
                ),
              ),

              // ─── Attribution label ────────────────────────────────────
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (isDark
                            ? AppColors.surfaceDark
                            : AppColors.surfaceLight)
                        .withOpacity(0.78),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'RideFlow Maps',
                    style: AppTypography.caption.copyWith(
                      fontSize: 9,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Custom Painter ────────────────────────────────────────────────────────────

class _MapPainter extends CustomPainter {
  final bool isDark;
  final double pulseValue;
  final double routeProgress;
  final Offset currentLocationRel;
  final bool hasRoute;

  const _MapPainter({
    required this.isDark,
    required this.pulseValue,
    required this.routeProgress,
    required this.currentLocationRel,
    required this.hasRoute,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);
    _drawGrid(canvas, size);
    _drawRoads(canvas, size);
    _drawBlocks(canvas, size);
    if (hasRoute) _drawRoute(canvas, size);
    _drawCurrentLocation(canvas, size);
    if (hasRoute) {
      _drawPin(canvas, size, const Offset(0.3, 0.4), AppColors.accent, isPickup: true);
      _drawPin(canvas, size, const Offset(0.7, 0.65), AppColors.error, isPickup: false);
    }
  }

  void _drawBackground(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? const Color(0xFF1A2033) : const Color(0xFFE8EDF5);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.04)
      ..strokeWidth = 0.5;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawBlocks(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? const Color(0xFF242B3D) : const Color(0xFFD4DCE8);
    final rng = Random(42);
    for (int i = 0; i < 18; i++) {
      final x = rng.nextDouble() * size.width * 0.85;
      final y = rng.nextDouble() * size.height * 0.85;
      final w = 28 + rng.nextDouble() * 40;
      final h = 20 + rng.nextDouble() * 28;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(3)),
        paint,
      );
    }
  }

  void _drawRoads(Canvas canvas, Size size) {
    // Major roads
    final majorPaint = Paint()
      ..color = isDark ? const Color(0xFF2C3550) : const Color(0xFFCDD5E0)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    // Minor roads
    final minorPaint = Paint()
      ..color = isDark ? const Color(0xFF252C42) : const Color(0xFFD8E0EA)
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;

    // Horizontal major
    canvas.drawLine(Offset(0, size.height * 0.35), Offset(size.width, size.height * 0.35), majorPaint);
    canvas.drawLine(Offset(0, size.height * 0.62), Offset(size.width, size.height * 0.62), majorPaint);

    // Vertical major
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), majorPaint);
    canvas.drawLine(Offset(size.width * 0.72, 0), Offset(size.width * 0.72, size.height), majorPaint);

    // Minor roads
    canvas.drawLine(Offset(0, size.height * 0.5), Offset(size.width, size.height * 0.5), minorPaint);
    canvas.drawLine(Offset(size.width * 0.5, 0), Offset(size.width * 0.5, size.height), minorPaint);
    canvas.drawLine(Offset(size.width * 0.15, 0), Offset(size.width * 0.15, size.height), minorPaint);
    canvas.drawLine(Offset(size.width * 0.87, 0), Offset(size.width * 0.87, size.height), minorPaint);
  }

  void _drawRoute(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.3, size.height * 0.4);
    final end = Offset(size.width * 0.7, size.height * 0.65);

    // Shadow
    final shadowPaint = Paint()
      ..color = AppColors.routePolyline.withOpacity(0.18)
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Route line
    final routePaint = Paint()
      ..color = AppColors.routePolyline
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(start.dx, start.dy);
    final mid = Offset((start.dx + end.dx) / 2, start.dy);
    path.quadraticBezierTo(mid.dx, mid.dy, end.dx, end.dy);

    // Compute partial path based on routeProgress
    final metrics = path.computeMetrics().first;
    final totalLength = metrics.length;
    final partial = metrics.extractPath(0, totalLength * routeProgress);

    canvas.drawPath(partial, shadowPaint);
    canvas.drawPath(partial, routePaint);
  }

  void _drawCurrentLocation(Canvas canvas, Size size) {
    final center = Offset(
      size.width * currentLocationRel.dx,
      size.height * currentLocationRel.dy,
    );

    // Pulse rings
    for (int i = 0; i < 2; i++) {
      final delay = i * 0.4;
      final progress = ((pulseValue + delay) % 1.0);
      final radius = 16 + progress * 24;
      final opacity = (1.0 - progress) * 0.3;
      final pulsePaint = Paint()
        ..color = AppColors.accent.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, radius, pulsePaint);
    }

    // White border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 12, borderPaint);

    // Inner dot
    final dotPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, dotPaint);
  }

  void _drawPin(Canvas canvas, Size size, Offset relPos, Color color,
      {required bool isPickup}) {
    final pos = Offset(size.width * relPos.dx, size.height * relPos.dy);
    const pinWidth = 14.0;
    const pinHeight = 20.0;

    final paint = Paint()..color = color;
    final shadowPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Shadow
    canvas.drawCircle(pos + const Offset(0, 2), pinWidth * 0.6, shadowPaint);

    // Pin body (teardrop)
    final path = Path();
    path.addOval(Rect.fromCenter(
        center: pos - Offset(0, pinHeight * 0.4),
        width: pinWidth,
        height: pinWidth));
    path.moveTo(pos.dx - pinWidth * 0.3, pos.dy - pinHeight * 0.4);
    path.lineTo(pos.dx, pos.dy);
    path.lineTo(pos.dx + pinWidth * 0.3, pos.dy - pinHeight * 0.4);
    canvas.drawPath(path, paint);

    // Inner dot
    final dotPaint = Paint()..color = Colors.white;
    canvas.drawCircle(pos - Offset(0, pinHeight * 0.4), 3.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) {
    return oldDelegate.pulseValue != pulseValue ||
        oldDelegate.routeProgress != routeProgress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.hasRoute != hasRoute;
  }
}
