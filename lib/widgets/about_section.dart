import 'package:flutter/material.dart';
import 'package:portafolio_ninosistemas/core/data/portfolio_data.dart';
import 'package:portafolio_ninosistemas/core/theme/app_colors.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.onContactTap});

  final VoidCallback onContactTap;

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
        vertical: 64,
      ),
      child: isMobile
          ? Column(
              children: [
                _AboutAvatar(isMobile: true),
                const SizedBox(height: 40),
                _AboutContent(
                  textColor: textColor,
                  subColor: subColor,
                  onContactTap: onContactTap,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _AboutAvatar(isMobile: false)),
                const SizedBox(width: 64),
                Expanded(
                  child: _AboutContent(
                    textColor: textColor,
                    subColor: subColor,
                    onContactTap: onContactTap,
                  ),
                ),
              ],
            ),
    );
  }
}

class _AboutAvatar extends StatelessWidget {
  const _AboutAvatar({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final height = isMobile ? 320.0 : 480.0;
    final width = isMobile ? 220.0 : 280.0;

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.accent.withValues(alpha: 0.2),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.business_rounded,
            size: isMobile ? 80 : 100,
            color: AppColors.primary,
          ),
          const SizedBox(height: 16),
          Text(
            PortfolioData.brandName,
            style: TextStyle(
              fontSize: isMobile ? 18 : 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutContent extends StatelessWidget {
  const _AboutContent({
    required this.textColor,
    required this.subColor,
    required this.onContactTap,
  });

  final Color textColor;
  final Color subColor;
  final VoidCallback onContactTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
            children: const [
              TextSpan(text: 'Por qué '),
              TextSpan(
                text: 'elegirme',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          PortfolioData.aboutText1,
          style: TextStyle(fontSize: 15, height: 1.7, color: subColor),
        ),
        const SizedBox(height: 16),
        Text(
          PortfolioData.aboutText2,
          style: TextStyle(fontSize: 15, height: 1.7, color: subColor),
        ),
        const SizedBox(height: 32),
        Row(
          children: PortfolioData.stats
              .map(
                (stat) => Expanded(
                  child: Column(
                    children: [
                      Text(
                        stat.value,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stat.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: subColor,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: onContactTap,
          icon: const Icon(Icons.handshake_rounded),
          label: const Text('Trabajemos juntos'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ],
    );
  }
}
