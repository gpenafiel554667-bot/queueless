import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/widgets/app_widgets.dart';

double contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  testWidgets('text-field placeholder meets WCAG AA contrast', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(),
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              child: AppTextField(label: 'Email', hint: 'name@example.com'),
            ),
          ),
        ),
      ),
    );

    final decoration = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!;
    final hintColor = decoration.hintStyle!.color!;
    final backgroundColor = decoration.fillColor!;

    expect(hintColor, const Color(0xFF64748B));
    expect(
      contrastRatio(hintColor, backgroundColor),
      greaterThanOrEqualTo(4.5),
    );
  });

  testWidgets('text field stays usable at 1.5x and 2x text on 360x640', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final scale in [1.5, 2.0]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: AppTextField(label: 'Email', hint: 'name@example.com'),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Email'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'text scale $scale');
    }
  });
}
