import 'package:flutter/material.dart';
import 'package:portafolio_ninosistemas/core/theme/app_colors.dart';

class BackgroundBubbles extends StatelessWidget {
  const BackgroundBubbles({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 80,
            left: -60,
            child: _Bubble(size: 180, opacity: 0.15),
          ),
          Positioned(
            top: 200,
            right: -40,
            child: _Bubble(size: 120, opacity: 0.12),
          ),
          Positioned(
            top: 500,
            left: 100,
            child: _Bubble(size: 90, opacity: 0.1),
          ),
          Positioned(
            top: 900,
            right: 80,
            child: _Bubble(size: 150, opacity: 0.13),
          ),
          Positioned(
            top: 1400,
            left: -30,
            child: _Bubble(size: 110, opacity: 0.11),
          ),
          Positioned(
            top: 1800,
            right: -50,
            child: _Bubble(size: 200, opacity: 0.14),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withValues(alpha: opacity),
      ),
    );
  }
}
