import 'package:fake_true_news/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Interactive background showcasing a newspaper & online-news cuttings collage
/// with subtle cursor-driven parallax and a soft radial highlight.
class NewsroomBackdrop extends StatefulWidget {
  final Widget child;
  final bool showTicker;

  const NewsroomBackdrop({
    super.key,
    required this.child,
    this.showTicker = false,
  });

  @override
  State<NewsroomBackdrop> createState() => _NewsroomBackdropState();
}

class _NewsroomBackdropState extends State<NewsroomBackdrop> {
  Offset _normalizedPointer = const Offset(0.5, 0.35);

  void _updatePointer(Offset localPos, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double nx = (localPos.dx / size.width).clamp(0.0, 1.0);
    final double ny = (localPos.dy / size.height).clamp(0.0, 1.0);
    setState(() {
      _normalizedPointer = Offset(nx, ny);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final double dx = _normalizedPointer.dx - 0.5;
        final double dy = _normalizedPointer.dy - 0.5;

        return MouseRegion(
          onHover: (event) => _updatePointer(event.localPosition, size),
          child: Listener(
            onPointerMove: (event) => _updatePointer(event.localPosition, size),
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Base gradient fallback
                Container(
                  decoration: const BoxDecoration(
                    gradient: AppTheme.brandGradient,
                  ),
                ),

                // Clearly visible newspaper & online news cuttings collage with parallax
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(dx * -24, dy * -18, 0)
                    ..scaleByDouble(1.07, 1.07, 1.0, 1.0),
                  transformAlignment: Alignment.center,
                  child: Image.asset(
                    'assets/images/news_collage_bg.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.brandGradient,
                      ),
                    ),
                  ),
                ),

                // Balanced royal-indigo to crimson tint so collage stays vivid & text stays crisp
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.deepIndigo.withValues(alpha: 0.58),
                        AppTheme.inkDark.withValues(alpha: 0.45),
                        AppTheme.crimsonRose.withValues(alpha: 0.52),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),

                // Soft interactive spotlight following cursor
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(dx * 2.0, dy * 2.0),
                      radius: 0.85,
                      colors: [
                        Colors.white.withValues(alpha: 0.14),
                        AppTheme.accentGold.withValues(alpha: 0.06),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),

                // Screen content
                widget.child,
              ],
            ),
          ),
        );
      },
    );
  }
}
