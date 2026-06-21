import 'package:flutter/material.dart';

class TechItem {
  const TechItem({
    required this.name,
    required this.color,
    this.icon,
    this.imageAsset,
  }) : assert(
          icon != null || imageAsset != null,
          'TechItem necesita icon o imageAsset',
        );

  final String name;
  final Color color;
  final IconData? icon;
  final String? imageAsset;
}

class StatItem {
  const StatItem({required this.value, required this.label});

  final String value;
  final String label;
}

class ServiceItem {
  const ServiceItem({
    required this.title,
    required this.description,
    required this.features,
    required this.priceFrom,
    required this.icon,
    required this.highlighted,
  });

  final String title;
  final String description;
  final List<String> features;
  final String priceFrom;
  final IconData icon;
  final bool highlighted;
}

class ProjectItem {
  const ProjectItem({
    required this.title,
    required this.problem,
    required this.solution,
    required this.tech,
    required this.icon,
  });

  final String title;
  final String problem;
  final String solution;
  final List<TechItem> tech;
  final IconData icon;
}

class NavItem {
  const NavItem({required this.label, required this.key});

  final String label;
  final GlobalKey key;
}

class PortfolioData {
  static const brandName = 'Nino Sistemas';
  static const brandTagline = 'Desarrollo de Software Freelance';

  static const heroGreeting = 'Transformo ideas en';
  static const heroTitle = 'software funcional';
  static const heroSubtitle =
      'Desarrollo apps móviles, APIs y sistemas a medida para '
      'emprendedores y negocios. Trabajo con Flutter, Go, PostgreSQL '
      'y AWS para entregar soluciones rápidas, seguras y escalables.';

  static const aboutText1 =
      'Nino Sistemas es mi marca freelance dedicada a crear '
      'soluciones digitales de punta a punta. Desde la app que usa '
      'tu cliente hasta el servidor que procesa los datos, me encargo '
      'de todo el ciclo de desarrollo.';
  static const aboutText2 =
      'Trabajo de forma directa contigo: sin intermediarios, con '
      'comunicación clara y entregas por etapas. Cada proyecto se '
      'adapta a tu presupuesto y necesidades reales de negocio.';

  static const techStack = [
    TechItem(
      name: 'Flutter',
      color: Color(0xFF02569B),
      imageAsset: 'assets/flutter.png',
    ),
    TechItem(
      name: 'Dart',
      color: Color(0xFF0175C2),
      imageAsset: 'assets/dart.png',
    ),
    TechItem(
      name: 'Golang',
      color: Color(0xFF00ADD8),
      imageAsset: 'assets/golang.png',
    ),
    TechItem(
      name: 'PostgreSQL',
      color: Color(0xFF336791),
      imageAsset: 'assets/postgres.png',
    ),
    TechItem(
      name: 'Docker',
      color: Color(0xFF2496ED),
      imageAsset: 'assets/docker.png',
    ),
    TechItem(
      name: 'GitHub',
      color: Color(0xFF181717),
      imageAsset: 'assets/github.png',
    ),
    TechItem(
      name: 'AWS',
      color: Color(0xFFFF9900),
      imageAsset: 'assets/aws.png',
    ),
  ];

  static const stats = [
    StatItem(value: '100%', label: 'Compromiso\ncon tu proyecto'),
    StatItem(value: '7', label: 'Tecnologías\ndominadas'),
    StatItem(value: '24h', label: 'Respuesta\na consultas'),
  ];

  static const services = [
    ServiceItem(
      title: 'App Móvil Flutter',
      description:
          'Aplicación para Android e iOS con una sola base de código.',
      features: [
        'Diseño moderno y responsive',
        'Publicación en stores',
        'Integración con APIs',
      ],
      priceFrom: '800',
      icon: Icons.phone_android_rounded,
      highlighted: false,
    ),
    ServiceItem(
      title: 'API Backend en Go',
      description:
          'Servidor rápido y seguro para conectar tu app o sitio web.',
      features: [
        'API REST documentada',
        'Autenticación JWT',
        'Despliegue en la nube',
      ],
      priceFrom: '600',
      icon: Icons.dns_rounded,
      highlighted: true,
    ),
    ServiceItem(
      title: 'Base de Datos PostgreSQL',
      description:
          'Diseño, migraciones y optimización de tu base de datos.',
      features: [
        'Modelado de datos',
        'Consultas SQL optimizadas',
        'Backups y seguridad',
      ],
      priceFrom: '300',
      icon: Icons.storage_rounded,
      highlighted: false,
    ),
    ServiceItem(
      title: 'Proyecto Full Stack',
      description:
          'Solución completa: app + backend + base de datos integrados.',
      features: [
        'App Flutter + API Go',
        'PostgreSQL incluido',
        'Soporte post-lanzamiento',
      ],
      priceFrom: '1,500',
      icon: Icons.rocket_launch_rounded,
      highlighted: false,
    ),
    ServiceItem(
      title: 'Mantenimiento Mensual',
      description:
          'Soporte continuo, correcciones y mejoras para tu sistema.',
      features: [
        'Corrección de bugs',
        'Actualizaciones menores',
        'Monitoreo básico',
      ],
      priceFrom: '150',
      icon: Icons.support_agent_rounded,
      highlighted: false,
    ),
  ];

  static List<ProjectItem> get projects => [
        ProjectItem(
          title: 'App de Gestión Empresarial',
          problem: 'Un negocio necesitaba digitalizar inventario y ventas.',
          solution:
              'App Flutter con panel admin, reportes en tiempo real y '
              'sincronización offline.',
          tech: [techStack[0], techStack[1], techStack[3]],
          icon: Icons.storefront_rounded,
        ),
        ProjectItem(
          title: 'Sistema de Ventas Online',
          problem: 'Tienda local quería vender por internet con stock real.',
          solution:
              'API en Go con PostgreSQL, pagos integrados y panel '
              'de pedidos automatizado.',
          tech: [techStack[2], techStack[3], techStack[4]],
          icon: Icons.shopping_cart_rounded,
        ),
        ProjectItem(
          title: 'Dashboard Administrativo',
          problem: 'Empresa necesitaba visualizar métricas de operación.',
          solution:
              'Dashboard web + app móvil conectados a un backend '
              'centralizado en Go.',
          tech: [techStack[0], techStack[2], techStack[5]],
          icon: Icons.analytics_rounded,
        ),
      ];

  static const navLabels = [
    'Inicio',
    'Servicios',
    'Proyectos',
    'Sobre mí',
    'Contacto',
  ];

  static const currency = 'USD';
  static const email = 'contacto@ninosistemas.com';
  static const whatsapp = '51999999999';
  static const whatsappMessage =
      'Hola, vi tu portafolio en Nino Sistemas y me interesa cotizar un proyecto.';
  static const githubUrl = 'https://github.com/ninosistemas';

  static String get whatsappUrl =>
      'https://wa.me/$whatsapp?text=${Uri.encodeComponent(whatsappMessage)}';
}
