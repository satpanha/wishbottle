import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void setPhone(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
  double scale = 1,
}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void expectWordsWhole(WidgetTester tester, String text, {Finder? finder}) {
  final paragraph = tester.renderObject<RenderParagraph>(
    finder ?? find.text(text),
  );
  for (final match in RegExp(r'\S+').allMatches(text)) {
    final lineY = paragraph
        .getOffsetForCaret(TextPosition(offset: match.start), Rect.zero)
        .dy;
    for (var offset = match.start + 1; offset < match.end; offset++) {
      expect(
        paragraph.getOffsetForCaret(TextPosition(offset: offset), Rect.zero).dy,
        closeTo(lineY, 0.5),
        reason: 'The word "${match.group(0)}" must stay on one line.',
      );
    }
  }
}

void expectBesideOrBelow(
  WidgetTester tester,
  Finder first,
  Finder second,
  bool stacked,
) {
  final firstRect = tester.getRect(first);
  final secondRect = tester.getRect(second);
  if (stacked) {
    expect(secondRect.top, greaterThanOrEqualTo(firstRect.bottom));
  } else {
    expect(secondRect.left, greaterThanOrEqualTo(firstRect.right));
    expect(secondRect.top, lessThan(firstRect.bottom));
  }
}
