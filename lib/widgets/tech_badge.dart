import 'package:flutter/material.dart';
import 'package:portafolio_ninosistemas/core/data/portfolio_data.dart';

class TechBadge extends StatelessWidget {
  const TechBadge({
    super.key,
    required this.tech,
    this.compact = false,
    this.size = 96,
  });

  final TechItem tech;
  final bool compact;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TechIcon(tech: tech, size: 56),
            const SizedBox(width: 8),
            Text(
              tech.name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
          ],
        ),
      );
    }

    return _TechIcon(tech: tech, size: size);
  }
}

class _TechIcon extends StatelessWidget {
  const _TechIcon({required this.tech, required this.size});

  final TechItem tech;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasImage = tech.imageAsset != null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: hasImage
            ? (isDark ? const Color(0xFF1E293B) : Colors.white)
            : tech.color,
        shape: BoxShape.circle,
        border: hasImage
            ? Border.all(
                color: tech.color.withValues(alpha: 0.25),
                width: 1.5,
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: tech.color.withValues(alpha: hasImage ? 0.2 : 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: hasImage
          ? Padding(
              padding: EdgeInsets.all(size * 0.06),
              child: Image.asset(
                tech.imageAsset!,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            )
          : Icon(
              tech.icon,
              color: Colors.white,
              size: size * 0.45,
            ),
    );
  }
}
