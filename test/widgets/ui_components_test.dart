import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless/core/theme/app_theme.dart';
import 'package:queueless/core/widgets/app_buttons.dart';
import 'package:queueless/core/widgets/app_widgets.dart';
import 'package:queueless/core/widgets/empty_state.dart';
import 'package:queueless/core/widgets/motion.dart';

Widget host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  testWidgets('uses QueueLess page transitions for pushed pages', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: QueueLessPageTransitionsBuilder(),
            },
          ),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('Next page')),
                ),
              ),
              child: const Text('Open page'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open page'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Next page'), findsOneWidget);
    expect(find.byType(FadeTransition), findsWidgets);
    expect(find.byType(SlideTransition), findsWidgets);
  });

  testWidgets('skips QueueLess page transitions when animations are disabled', (
    tester,
  ) async {
    const nextPage = Scaffold(body: Text('Next page'));
    const transitionBuilder = QueueLessPageTransitionsBuilder();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {TargetPlatform.android: transitionBuilder},
          ),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push<void>(MaterialPageRoute<void>(builder: (_) => nextPage)),
              child: const Text('Open page'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open page'));
    await tester.pumpAndSettle();

    expect(find.text('Next page'), findsOneWidget);
    expect(find.byType(FadeTransition), findsNothing);
    expect(find.byType(SlideTransition), findsNothing);
  });

  group('PrimaryButton', () {
    testWidgets('shows its label and runs the action when tapped', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        host(PrimaryButton(label: 'Log in', onPressed: () => taps++)),
      );
      expect(find.text('Log in'), findsOneWidget);
      await tester.tap(find.text('Log in'));
      expect(taps, 1);
    });

    testWidgets('shows a spinner and ignores taps while loading', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          PrimaryButton(
            label: 'Log in',
            loadingLabel: 'Logging in…',
            loading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Logging in…'), findsOneWidget);
      await tester.tap(find.text('Logging in…'));
      expect(taps, 0);
    });
  });

  group('AppLink', () {
    testWidgets('is always underlined so people know it is tappable', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(AppLink('Forgot password?', onPressed: () {})),
      );
      final text = tester.widget<Text>(find.text('Forgot password?'));
      expect(text.style?.decoration, TextDecoration.underline);
    });

    testWidgets('runs the action when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(AppLink('Log in', onPressed: () => taps++)));
      await tester.tap(find.text('Log in'));
      expect(taps, 1);
    });
  });

  group('AppTextField', () {
    testWidgets('a password field can be shown and hidden', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 300,
            child: AppTextField(label: 'Password', password: true),
          ),
        ),
      );
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );

      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );

      await tester.tap(find.byTooltip('Hide password'));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
    });

    testWidgets('passes the keyboard action and calls onSubmitted', (
      tester,
    ) async {
      String? submitted;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: AppTextField(
              label: 'Email',
              textInputAction: TextInputAction.next,
              onSubmitted: (v) => submitted = v,
            ),
          ),
        ),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.textInputAction, TextInputAction.next);
      await tester.enterText(find.byType(TextField), 'maria@test.com');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      expect(submitted, 'maria@test.com');
    });
  });

  group('banners', () {
    testWidgets('show their message', (tester) async {
      await tester.pumpWidget(
        host(
          const Column(
            children: [
              ErrorBanner('Wrong email or password.'),
              SuccessBanner('Reset link sent.'),
            ],
          ),
        ),
      );
      expect(find.text('Wrong email or password.'), findsOneWidget);
      expect(find.text('Reset link sent.'), findsOneWidget);
    });
  });

  testWidgets('EmptyState uses a painted queue ticket illustration', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const EmptyState(
          title: 'No places found',
          message: 'Try changing your search.',
        ),
      ),
    );

    expect(find.text('No places found'), findsOneWidget);
    expect(find.text('Try changing your search.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.size == const Size(168, 128),
      ),
      findsOneWidget,
    );
  });

  group('FadeSlideIn', () {
    testWidgets('shows its child and ends fully visible', (tester) async {
      await tester.pumpWidget(
        host(
          const FadeSlideIn(
            delay: Duration(milliseconds: 100),
            child: Text('Hello'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      final opacity = tester.widget<Opacity>(find.byType(Opacity));
      expect(opacity.opacity, 1.0);
    });

    testWidgets('shows its child without animation when disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: FadeSlideIn(child: Text('Hello')),
          ),
        ),
      );

      expect(find.text('Hello'), findsOneWidget);
      expect(find.byType(Opacity), findsNothing);
    });
  });

  testWidgets('stops the skeleton shimmer when animations are disabled', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: SkeletonBox(),
        ),
      ),
    );
    final before = tester.widget<Container>(find.byType(Container)).decoration;

    await tester.pump(const Duration(seconds: 2));

    final after = tester.widget<Container>(find.byType(Container)).decoration;
    expect(after, before);
  });
}
