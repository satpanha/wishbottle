import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/theme/app_colors.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/core/widgets/app_card.dart';
import 'package:wish_bottle/core/widgets/app_pill.dart';
import 'package:wish_bottle/core/widgets/app_text_field.dart';
import 'package:wish_bottle/core/widgets/section_header.dart';

void main() {
  testWidgets(
    'field preserves typed text and reports validation errors',
    _field,
  );
  testWidgets('tab exposes selected state and supports activation', _tabs);
  testWidgets(
    'card action and stat labels remain available at large text',
    _card,
  );
}

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: appTheme(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

Future<void> _field(WidgetTester tester) async {
  final controller = TextEditingController();
  final form = GlobalKey<FormState>();
  await _pump(
    tester,
    Form(
      key: form,
      child: AppTextField(
        controller: controller,
        label: 'Your wish',
        validator: (v) => v!.isEmpty ? 'Enter a wish' : null,
      ),
    ),
  );
  expect(form.currentState!.validate(), isFalse);
  await tester.pump();
  expect(find.text('Enter a wish'), findsOneWidget);
  await tester.enterText(find.byType(TextFormField), 'Read a book');
  expect(form.currentState!.validate(), isTrue);
  expect(controller.text, 'Read a book');
  await tester.pumpWidget(const SizedBox.shrink());
  controller.dispose();
}

Future<void> _tabs(WidgetTester tester) async {
  final semantics = tester.ensureSemantics();
  try {
    AppTab? selected;
    await _pump(
      tester,
      AppBottomNav(current: AppTab.visions, onSelect: (tab) => selected = tab),
    );
    await tester.tap(find.text('Profile'));
    expect(selected, AppTab.profile);
    expect(find.byTooltip('Profile'), findsOneWidget);
    _expectSelected(tester);
  } finally {
    semantics.dispose();
  }
}

void _expectSelected(WidgetTester tester) => expect(
  tester.getSemantics(find.text('Visions')),
  matchesSemantics(
    label: 'Visions',
    tooltip: 'Visions',
    isButton: true,
    hasSelectedState: true,
    isSelected: true,
    hasTapAction: true,
    isFocusable: true,
    hasFocusAction: true,
  ),
);

Future<void> _card(WidgetTester tester) async {
  var taps = 0;
  await _pump(
    tester,
    MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2)),
      child: AppCard(onTap: () => taps++, child: _stats),
    ),
  );
  await tester.tap(find.text('Today'));
  expect(taps, 1);
  expect(find.text('2 of 3 steps'), findsOneWidget);
  expect(find.text('Level 4'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

const _stats = Column(
  children: [
    SectionHeader(title: 'Today', subtitle: '2 of 3 steps'),
    AppPill(
      icon: Icons.star_outline,
      label: 'Level 4',
      color: AppColors.primaryDark,
      iconColor: AppColors.primary,
    ),
  ],
);
