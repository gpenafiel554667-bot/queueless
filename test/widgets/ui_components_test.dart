import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/widgets/app_buttons.dart';
import 'package:queueless/core/widgets/app_widgets.dart';
import 'package:queueless/core/widgets/motion.dart';

Widget host(Widget child) => MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  group('PrimaryButton', () {
    testWidgets('shows its label and runs the action when tapped',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
          host(PrimaryButton(label: 'Log in', onPressed: () => taps++)));
      expect(find.text('Log in'), findsOneWidget);
      await tester.tap(find.text('Log in'));
      expect(taps, 1);
    });

    testWidgets('shows a spinner and ignores taps while loading',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(PrimaryButton(
        label: 'Log in',
        loadingLabel: 'Logging in…',
        loading: true,
        onPressed: () => taps++,
      )));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Logging in…'), findsOneWidget);
      await tester.tap(find.text('Logging in…'));
      expect(taps, 0);
    });
  });

  group('AppLink', () {
    testWidgets('is always underlined so people know it is tappable',
        (tester) async {
      await tester.pumpWidget(
          host(AppLink('Forgot password?', onPressed: () {})));
      final text = tester.widget<Text>(find.text('Forgot password?'));
      expect(text.style?.decoration, TextDecoration.underline);
    });

    testWidgets('runs the action when tapped', (tester) async {
      var taps = 0;
      await tester
          .pumpWidget(host(AppLink('Log in', onPressed: () => taps++)));
      await tester.tap(find.text('Log in'));
      expect(taps, 1);
    });
  });

  group('AppTextField', () {
    testWidgets('a password field can be shown and hidden', (tester) async {
      await tester.pumpWidget(host(const SizedBox(
        width: 300,
        child: AppTextField(label: 'Password', password: true),
      )));
      expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
          isTrue);

      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
          isFalse);

      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();
      expect(tester.widget<TextField>(find.byType(TextField)).obscureText,
          isTrue);
    });

    testWidgets('passes the keyboard action and calls onSubmitted',
        (tester) async {
      String? submitted;
      await tester.pumpWidget(host(SizedBox(
        width: 300,
        child: AppTextField(
          label: 'Email',
          textInputAction: TextInputAction.next,
          onSubmitted: (v) => submitted = v,
        ),
      )));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textInputAction, TextInputAction.next);
      await tester.enterText(find.byType(TextField), 'maria@test.com');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      expect(submitted, 'maria@test.com');
    });
  });

  group('banners', () {
    testWidgets('show their message', (tester) async {
      await tester.pumpWidget(host(const Column(children: [
        ErrorBanner('Wrong email or password.'),
        SuccessBanner('Reset link sent.'),
      ])));
      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.text('Reset link sent.'), findsOneWidget);
    });
  });

  group('FadeSlideIn', () {
    testWidgets('shows its child and ends fully visible', (tester) async {
      await tester.pumpWidget(host(const FadeSlideIn(
        delay: Duration(milliseconds: 100),
        child: Text('Hello'),
      )));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 1.0);
    });
  });
}