import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portafolio_ninosistemas/core/data/portfolio_data.dart';
import 'package:portafolio_ninosistemas/providers/visitor_chat_provider.dart';
import 'package:portafolio_ninosistemas/widgets/about_section.dart';
import 'package:portafolio_ninosistemas/widgets/background_bubbles.dart';
import 'package:portafolio_ninosistemas/widgets/chat/chat_fab.dart';
import 'package:portafolio_ninosistemas/widgets/chat/chat_overlay.dart';
import 'package:portafolio_ninosistemas/widgets/contact_section.dart';
import 'package:portafolio_ninosistemas/widgets/hero_section.dart';
import 'package:portafolio_ninosistemas/widgets/nav_bar.dart';
import 'package:portafolio_ninosistemas/widgets/projects_section.dart';
import 'package:portafolio_ninosistemas/widgets/services_section.dart';
import 'package:portafolio_ninosistemas/widgets/tech_ribbon.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    required this.isDark,
    required this.onThemeToggle,
  });

  final bool isDark;
  final VoidCallback onThemeToggle;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();

  late final List<NavItem> _navItems = [
    NavItem(label: PortfolioData.navLabels[0], key: GlobalKey()),
    NavItem(label: PortfolioData.navLabels[1], key: GlobalKey()),
    NavItem(label: PortfolioData.navLabels[2], key: GlobalKey()),
    NavItem(label: PortfolioData.navLabels[3], key: GlobalKey()),
    NavItem(label: PortfolioData.navLabels[4], key: GlobalKey()),
  ];

  void _scrollToSection(int index) {
    final context = _navItems[index].key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    }
  }

  void _openChat() {
    ref.read(visitorChatProvider.notifier).openChat();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const ChatFab(),
      body: ChatOverlay(
        child: Stack(
          children: [
            const BackgroundBubbles(),
            CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: NavBar(
                    navItems: _navItems,
                    onNavTap: _scrollToSection,
                    isDark: widget.isDark,
                    onThemeToggle: widget.onThemeToggle,
                  ),
                ),
                SliverToBoxAdapter(
                  key: _navItems[0].key,
                  child: HeroSection(
                    onContactTap: _openChat,
                    onServicesTap: () => _scrollToSection(1),
                  ),
                ),
                const SliverToBoxAdapter(child: TechRibbon()),
                SliverToBoxAdapter(
                  key: _navItems[1].key,
                  child: ServicesSection(
                    onContactTap: _openChat,
                  ),
                ),
                SliverToBoxAdapter(
                  key: _navItems[2].key,
                  child: const ProjectsSection(),
                ),
                SliverToBoxAdapter(
                  key: _navItems[3].key,
                  child: AboutSection(onContactTap: _openChat),
                ),
                SliverToBoxAdapter(
                  key: _navItems[4].key,
                  child: const ContactSection(),
                ),
                const SliverToBoxAdapter(child: Footer()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
