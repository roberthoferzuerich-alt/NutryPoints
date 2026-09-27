import 'dart:math' as math;
import 'package:flutter/material.dart';

class EkgWaveformWidget extends StatefulWidget {
  const EkgWaveformWidget({super.key});

  @override
  State<EkgWaveformWidget> createState() => _EkgWaveformWidgetState();
}

class _EkgWaveformWidgetState extends State<EkgWaveformWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _syncGalaxyWatch() async {
    setState(() {
      _isSyncing = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _isSyncing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('EKG-Daten von Samsung Health / Galaxy Watch synchronisiert!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E232A),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row (Overflow Protected)
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.favorite_rounded, color: Color(0xFFEF5350), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Galaxy Watch EKG',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Samsung Health Sync',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.5)),
                ),
                child: const Text(
                  'Sinus-Rhythmus',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF34D399)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Animated EKG Waveform Container
          Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: EkgWavePainter(progress: _animController.value),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 8,
                          right: 12,
                          child: Row(
                            children: const [
                              Icon(Icons.monitor_heart_rounded, color: Color(0xFF10B981), size: 16),
                              SizedBox(width: 4),
                              Text(
                                '72 BPM',
                                style: TextStyle(
                                  color: Color(0xFF10B981),
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Details Footer Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Messung: Heute, 08:45 Uhr',
                style: TextStyle(fontSize: 12, color: Colors.white54),
              ),
              InkWell(
                onTap: _isSyncing ? null : _syncGalaxyWatch,
                child: Row(
                  children: [
                    if (_isSyncing)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF10B981)),
                      )
                    else
                      const Icon(Icons.sync_rounded, color: Color(0xFF10B981), size: 16),
                    const SizedBox(width: 4),
                    Text(
                      _isSyncing ? 'Syncing...' : 'Jetzt Sync',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF10B981),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EkgWavePainter extends CustomPainter {
  final double progress;

  EkgWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw Grid Lines
    final gridPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 1.0;

    const gridSpacing = 20.0;
    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw EKG Wave Path
    final wavePaint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    final midY = size.height / 2;
    path.moveTo(0, midY);

    final shiftX = progress * size.width;

    for (double x = 0; x < size.width; x += 1.0) {
      final effectiveX = (x + shiftX) % size.width;
      final cyclePos = (effectiveX / 140.0) % 1.0;

      double yOffset = 0;
      if (cyclePos > 0.35 && cyclePos <= 0.40) {
        // P wave
        yOffset = -math.sin((cyclePos - 0.35) / 0.05 * math.pi) * 8;
      } else if (cyclePos > 0.45 && cyclePos <= 0.48) {
        // Q wave
        yOffset = 6;
      } else if (cyclePos > 0.48 && cyclePos <= 0.53) {
        // R spike
        yOffset = -35;
      } else if (cyclePos > 0.53 && cyclePos <= 0.56) {
        // S wave
        yOffset = 12;
      } else if (cyclePos > 0.62 && cyclePos <= 0.72) {
        // T wave
        yOffset = -14 * math.sin((cyclePos - 0.62) / 0.10 * math.pi);
      }

      path.lineTo(x, midY + yOffset);
    }

    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant EkgWavePainter oldDelegate) => oldDelegate.progress != progress;
}
