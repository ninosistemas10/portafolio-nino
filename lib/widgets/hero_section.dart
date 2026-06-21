import 'dart:math' show cos, pi, sin;

import 'package:flutter/material.dart';
import 'package:portafolio_ninosistemas/core/data/portfolio_data.dart';
import 'package:portafolio_ninosistemas/core/theme/app_colors.dart';
import 'package:portafolio_ninosistemas/widgets/tech_badge.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
    required this.onContactTap,
    required this.onServicesTap,
  });

  final VoidCallback onContactTap;
  final VoidCallback onServicesTap;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 80,
        vertical: isMobile ? 32 : 64,
      ),
      child: isMobile
          ? Column(
              children: [
                _HeroText(
                  textColor: textColor,
                  subColor: subColor,
                  onContactTap: onContactTap,
                  onServicesTap: onServicesTap,
                  centered: true,
                ),
                const SizedBox(height: 40),
                Center(child: _HeroAvatar(isMobile: true)),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _HeroText(
                    textColor: textColor,
                    subColor: subColor,
                    onContactTap: onContactTap,
                    onServicesTap: onServicesTap,
                  ),
                ),
                const SizedBox(width: 48),
                Expanded(
                  child: Center(
                    child: _HeroAvatar(isMobile: false),
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText({
    required this.textColor,
    required this.subColor,
    required this.onContactTap,
    required this.onServicesTap,
    this.centered = false,
  });

  final Color textColor;
  final Color subColor;
  final VoidCallback onContactTap;
  final VoidCallback onServicesTap;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            PortfolioData.brandTagline,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        RichText(
          textAlign: centered ? TextAlign.center : TextAlign.start,
          text: TextSpan(
            style: TextStyle(
              fontSize: centered ? 34 : 46,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.2,
            ),
            children: [
              TextSpan(text: '${PortfolioData.heroGreeting}\n'),
              TextSpan(
                text: PortfolioData.heroTitle,
                style: const TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          PortfolioData.heroSubtitle,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            fontSize: 16,
            height: 1.6,
            color: subColor,
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          children: [
            FilledButton.icon(
              onPressed: onServicesTap,
              icon: const Icon(Icons.design_services_rounded, size: 20),
              label: const Text('Ver servicios'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onContactTap,
              icon: const Icon(Icons.chat_rounded, size: 20),
              label: const Text('Cotizar proyecto'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary, width: 2),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroAvatar extends StatefulWidget {
  const _HeroAvatar({required this.isMobile});

  final bool isMobile;

  @override
  State<_HeroAvatar> createState() => _HeroAvatarState();
}

class _HeroAvatarState extends State<_HeroAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final techItems = PortfolioData.techStack;
    const badgeSize = 96.0;
    const orbitGap = 8.0;

    final circleSize = widget.isMobile ? 210.0 : 285.0;
    final orbitRadius = circleSize / 2 + badgeSize / 2 + orbitGap;
    final boxSize = orbitRadius * 2 + badgeSize;

    return SizedBox(
      height: boxSize,
      width: boxSize,
      child: AnimatedBuilder(
        animation: _orbitController,
        builder: (context, child) {
          final rotationOffset = 2 * pi * _orbitController.value;

          return Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            fit: StackFit.loose,
            children: [
              child!,
              ...List.generate(techItems.length, (index) {
                final angle = (2 * pi * index / techItems.length) -
                    (pi / 2) +
                    rotationOffset;
                final dx = cos(angle) * orbitRadius;
                final dy = sin(angle) * orbitRadius;

                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: TechBadge(tech: techItems[index], size: badgeSize),
                );
              }),
            ],
          );
        },
        child: Container(
          width: circleSize,
          height: circleSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: 0.15),
                AppColors.accent.withValues(alpha: 0.25),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Icon(
            Icons.code_rounded,
            size: circleSize * 0.35,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
