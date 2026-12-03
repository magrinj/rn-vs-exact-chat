import 'package:flutter/widgets.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final messages = find.byKey(const ValueKey('messages'));
  // Bouncing at the ends of the list, as on the iPhone.
  final iOS = TargetPlatformVariant.only(.iOS);

  Future<void> launch(WidgetTester tester) async {
    // An iPhone 17 Pro's screen.
    tester.view
      ..physicalSize = const Size(1206, 2622)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: MainApp()));
  }

  ScrollPosition position(WidgetTester tester) => tester
      .state<ScrollableState>(
        find.descendant(of: messages, matching: find.byType(Scrollable)),
      )
      .position;

  bool visible(WidgetTester tester, Finder finder) {
    final list = tester.getRect(messages);
    final rect = tester.getRect(finder);
    return rect.top >= list.top && rect.bottom <= list.bottom;
  }

  /// Scrolls up into the history, slowly enough not to fling.
  Future<void> readHistory(WidgetTester tester) async {
    await tester.timedDrag(
      messages,
      const Offset(0, 500),
      const Duration(seconds: 1),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Pulls the list up past its bottom and lets go: it bounces back.
  Future<void> bounce(WidgetTester tester) async {
    await tester.drag(messages, const Offset(0, -60));
    await tester.pump(const Duration(milliseconds: 16));
    expect(position(tester).pixels, lessThan(position(tester).minScrollExtent));
  }

  /// Lets the list settle, frame by frame.
  Future<void> settle(WidgetTester tester) async {
    for (var frame = 0; frame < 60; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Matcher atBottom(WidgetTester tester) =>
      closeTo(position(tester).minScrollExtent, 0.5);

  testWidgets('shows the newest messages on the first frame', (tester) async {
    await launch(tester);

    expect(visible(tester, find.textContaining('Bien vu')), isTrue);
  });

  testWidgets('follows new messages at the bottom', (tester) async {
    await launch(tester);

    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text("Aujourd'hui"), findsOneWidget);
    expect(visible(tester, find.text("Aujourd'hui")), isTrue);
    expect(position(tester).pixels, position(tester).minScrollExtent);
  });

  testWidgets('keeps the reading position when a message comes in', (
    tester,
  ) async {
    await launch(tester);
    await readHistory(tester);
    final pixels = position(tester).pixels;
    // The oldest row laid out: in the history, above the new messages.
    final row = find
        .descendant(of: messages, matching: find.byType(RichText))
        .last;
    final rect = tester.getRect(row);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();

    expect(position(tester).pixels, pixels);
    expect(tester.getRect(row), rect);
    expect(position(tester).minScrollExtent, lessThan(-8));
  });

  testWidgets('shows my message when I send it from the history', (
    tester,
  ) async {
    await launch(tester);
    await readHistory(tester);
    await readHistory(tester);

    await tester.enterText(find.byKey(const ValueKey('composer')), ' Salut ');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('send')));
    await tester.pump();
    await tester.pump();

    final sent = find.textContaining('Salut');
    expect(sent, findsOneWidget);
    expect(visible(tester, sent), isTrue);
    expect(find.byKey(const ValueKey('send')), findsNothing);
  });

  testWidgets('follows a photo that comes in while the list bounces back', (
    tester,
  ) async {
    await launch(tester);
    await tester.pump(const Duration(milliseconds: 8800));
    await tester.pump();

    await bounce(tester);
    // The 9th message, a photo, comes in during the bounce.
    await tester.pump(const Duration(milliseconds: 200));
    await settle(tester);

    expect(position(tester).pixels, atBottom(tester));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(position(tester).pixels, atBottom(tester));
  }, variant: iOS);

  testWidgets('shows my message when I send it while the list bounces back', (
    tester,
  ) async {
    await launch(tester);
    await tester.pump(const Duration(milliseconds: 100));

    await bounce(tester);
    await tester.enterText(
      find.byKey(const ValueKey('composer')),
      List.filled(6, 'Une longue ligne de texte').join('\n'),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('send')));
    await settle(tester);

    expect(position(tester).pixels, atBottom(tester));
  }, variant: iOS);

  testWidgets('shows my message when one comes in just after I send it', (
    tester,
  ) async {
    await launch(tester);
    await readHistory(tester);
    await readHistory(tester);
    await tester.pump(const Duration(milliseconds: 900));

    await tester.enterText(find.byKey(const ValueKey('composer')), 'Salut');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('send')));
    // The next message comes in before the frame that shows mine.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(position(tester).pixels, atBottom(tester));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(position(tester).pixels, atBottom(tester));
  });

  testWidgets('shows the newest row when the keyboard opens near it', (
    tester,
  ) async {
    await launch(tester);
    final bottom = position(tester).minScrollExtent;
    position(tester).jumpTo(bottom + 60);
    await tester.pump();

    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await tester.pump();

    expect(position(tester).pixels, bottom);
  });

  testWidgets('keeps the reading position when the keyboard opens', (
    tester,
  ) async {
    await launch(tester);
    await readHistory(tester);
    final pixels = position(tester).pixels;

    tester.view.viewInsets = const FakeViewPadding(bottom: 336 * 3);
    await tester.pump();

    expect(position(tester).pixels, pixels);
  });

  testWidgets('grows the text field up to 120pt, and the list follows', (
    tester,
  ) async {
    await launch(tester);
    final field = find.byKey(const ValueKey('composer'));
    expect(tester.getSize(field).height, 35);

    await tester.enterText(field, 'Une\ndeux');
    await tester.pump();
    final twoLines = tester.getSize(field).height;
    expect(twoLines, greaterThan(35));
    expect(position(tester).pixels, position(tester).minScrollExtent);

    await tester.enterText(field, List.filled(12, 'ligne').join('\n'));
    await tester.pump();
    expect(tester.getSize(field).height, 120);
    expect(position(tester).pixels, position(tester).minScrollExtent);
  });

  testWidgets('reaches the first message', (tester) async {
    await launch(tester);

    // The list learns its height as it lays rows out: jump to the top
    // until the top stays put.
    var top = 0.0;
    while (position(tester).maxScrollExtent != top) {
      top = position(tester).maxScrollExtent;
      position(tester).jumpTo(top);
      await tester.pump();
    }

    expect(visible(tester, find.textContaining("J'ai hâte !")), isTrue);
    expect(find.textContaining('6 janv.'), findsOneWidget);
  });
}
