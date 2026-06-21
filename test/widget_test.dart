import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portafolio_ninosistemas/main.dart';

void main() {
  testWidgets('Nino Sistemas app loads', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const ProviderScope(child: PortfolioApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cotizar proyecto'), findsOneWidget);
    expect(find.text('Ver servicios'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
  });
}
