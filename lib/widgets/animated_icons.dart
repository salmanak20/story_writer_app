import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A pulsing glow icon — scales up/down with a soft glow ring.
/// Great for CTA buttons and hero sections.
class PulseIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final Duration duration;

  const PulseIcon({
    super.key,
    required this.icon,
    this.size = 22,
    this.color = AppColors.accentPrimary,
    this.duration = const Duration(milliseconds: 1800),
  });

  @override
  State<PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<PulseIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);
    _scale = Tween(begin: 1.0, end: 1.18).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
    _glow = Tween(begin: 0.0, end: 0.5).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.scale(
        scale: _scale.value,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _glow.value),
                blurRadius: 16,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(widget.icon, size: widget.size, color: widget.color),
        ),
      ),
    );
  }
}

/// A bouncing icon — bounces gently on the Y axis.
class BounceIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final Duration duration;

  const BounceIcon({
    super.key,
    required this.icon,
    this.size = 22,
    this.color = AppColors.accentPrimary,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<BounceIcon> createState() => _BounceIconState();
}

class _BounceIconState extends State<BounceIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _offset;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);
    _offset = Tween(begin: 0.0, end: -6.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _offset.value),
        child: Icon(widget.icon, size: widget.size, color: widget.color),
      ),
    );
  }
}

/// A slow-spinning icon — rotates continuously.
/// Great for loading states and magical/sparkle icons.
class SpinIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final Duration duration;

  const SpinIcon({
    super.key,
    required this.icon,
    this.size = 22,
    this.color = AppColors.accentPrimary,
    this.duration = const Duration(milliseconds: 3000),
  });

  @override
  State<SpinIcon> createState() => _SpinIconState();
}

class _SpinIconState extends State<SpinIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.rotate(
        angle: _ctrl.value * 2 * pi,
        child: Icon(widget.icon, size: widget.size, color: widget.color),
      ),
    );
  }
}

/// A shimmer/twinkle icon — fades in and out like a twinkling star.
class TwinkleIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final Duration duration;

  const TwinkleIcon({
    super.key,
    required this.icon,
    this.size = 22,
    this.color = AppColors.accentPrimary,
    this.duration = const Duration(milliseconds: 2000),
  });

  @override
  State<TwinkleIcon> createState() => _TwinkleIconState();
}

class _TwinkleIconState extends State<TwinkleIcon> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration)..repeat(reverse: true);
    _opacity = Tween(begin: 0.4, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Opacity(
        opacity: _opacity.value,
        child: Icon(widget.icon, size: widget.size, color: widget.color),
      ),
    );
  }
}

/// A glowing container with an animated icon — has a gradient glow ring
/// that pulses behind the icon. Use for feature cards and section headers.
class GlowIconBox extends StatefulWidget {
  final IconData icon;
  final double size;
  final Color color;
  final double boxSize;

  const GlowIconBox({
    super.key,
    required this.icon,
    this.size = 22,
    this.color = AppColors.accentPrimary,
    this.boxSize = 44,
  });

  @override
  State<GlowIconBox> createState() => _GlowIconBoxState();
}

class _GlowIconBoxState extends State<GlowIconBox> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _glow = Tween(begin: 0.08, end: 0.25).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: widget.boxSize,
        height: widget.boxSize,
        decoration: BoxDecoration(
          color: widget.color.withValues(alpha: _glow.value),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: widget.color.withValues(alpha: _glow.value * 0.6),
              blurRadius: 12,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(widget.icon, color: widget.color, size: widget.size),
      ),
    );
  }
}
