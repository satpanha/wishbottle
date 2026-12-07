import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wish_bottle/core/theme/app_colors.dart';
import 'package:wish_bottle/core/theme/app_text_styles.dart';
import 'package:wish_bottle/core/theme/app_theme.dart';
import 'package:wish_bottle/core/theme/app_tokens.dart';
import 'package:wish_bottle/core/widgets/app_bottom_nav.dart';
import 'package:wish_bottle/core/widgets/app_card.dart';
import 'package:wish_bottle/core/widgets/app_pill.dart';
import 'package:wish_bottle/core/widgets/app_text_field.dart';
import 'package:wish_bottle/core/widgets/bottle_art.dart';
import 'package:wish_bottle/core/widgets/primary_button.dart';
import 'package:wish_bottle/core/widgets/section_header.dart';
import 'package:wish_bottle/features/vision/domain/bottle.dart';

import 'theme_harness.dart';

void main() {
  test('theme uses the mock colours, font and field shape', _theme);
  testWidgets('primary and secondary buttons use uppercase labels', _buttons);
  testWidgets('bottom nav reports the selected tab', _nav);
  testWidgets('loading button is disabled and shows progress', _loading);
  testWidgets('card, section header and decorative bottle render', _art);
  testWidgets('pill and field expose their labels', _field);
}

void _theme() {
  final theme = appTheme();
  expect(theme.scaffoldBackgroundColor, AppColors.surface);
  expect(theme.colorScheme.primary, AppColors.primary);
  expect(theme.textTheme.bodyMedium?.fontFamily, AppTextStyles.fontFamily);
  expect(theme.textTheme.bodyMedium?.fontSize, 14);
  expect(theme.textTheme.bodyMedium?.fontWeight, FontWeight.w700);
  expect(theme.inputDecorationTheme.fillColor, AppColors.fieldFill);
  final border = theme.inputDecorationTheme.border! as OutlineInputBorder;
  expect(border.borderSide.width, AppSizes.borderWidth);
  expect(border.borderRadius, BorderRadius.circular(AppRadii.card));
}

Future<void> _buttons(WidgetTester tester) async {
  await pumpThemedWidget(
    tester,
    Column(
      children: [
        PrimaryButton(label: 'Save', onPressed: () {}),
        PrimaryButton.secondary(label: 'Cancel', onPressed: () {}),
      ],
    ),
  );
  expect(find.text('SAVE'), findsOneWidget);
  expect(find.text('CANCEL'), findsOneWidget);
  expect(find.byType(FilledButton), findsNWidgets(2));
}

Future<void> _nav(WidgetTester tester) async {
  AppTab? selected;
  await pumpThemedWidget(
    tester,
    AppBottomNav(current: AppTab.home, onSelect: (tab) => selected = tab),
  );
  await tester.tap(find.text('Visions'));
  expect(selected, AppTab.visions);
}

Future<void> _loading(WidgetTester tester) async {
  var taps = 0;
  await pumpThemedWidget(
    tester,
    PrimaryButton(label: 'Save', isLoading: true, onPressed: () => taps++),
  );
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  await tester.tap(find.byType(FilledButton));
  expect(taps, 0);
}

Future<void> _art(WidgetTester tester) async {
  await pumpThemedWidget(
    tester,
    const Column(
      children: [
        SectionHeader(title: 'Today', subtitle: '0 of 0 steps'),
        _decorative,
      ],
    ),
  );
  expect(find.text('Today'), findsOneWidget);
  expect(find.text('0 of 0 steps'), findsOneWidget);
  expect(find.byType(BottleArt), findsOneWidget);
}

const _decorative = AppCard(
  child: BottleArt(
    bottle: Bottle(color: '#1CB0F6', capacity: 10, balls: 0, isFull: false),
    decorative: true,
    fill: .4,
  ),
);

Future<void> _field(WidgetTester tester) async {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await pumpThemedWidget(
    tester,
    Column(
      children: [
        const AppPill(
          icon: Icons.local_fire_department_outlined,
          label: '3 days',
          color: AppColors.amberDark,
          iconColor: AppColors.amber,
        ),
        AppTextField(controller: controller, label: 'Email'),
      ],
    ),
  );
  expect(find.text('3 days'), findsOneWidget);
  expect(find.text('EMAIL'), findsOneWidget);
  expect(find.byType(TextFormField), findsOneWidget);
}
