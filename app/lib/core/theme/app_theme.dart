import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';
import 'app_tokens.dart';

ThemeData appTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: _scheme,
    fontFamily: AppTextStyles.fontFamily,
    scaffoldBackgroundColor: AppColors.surface,
    textTheme: _textTheme,
    appBarTheme: _appBarTheme,
    iconTheme: const IconThemeData(color: AppColors.inkMuted),
    inputDecorationTheme: _inputTheme,
    filledButtonTheme: FilledButtonThemeData(style: _filledButtonStyle),
    textButtonTheme: TextButtonThemeData(style: _textButtonStyle),
    textSelectionTheme: _textSelectionTheme,
    dividerTheme: _dividerTheme,
    progressIndicatorTheme: _progressTheme,
    dialogTheme: _dialogTheme,
  );
}

const _dialogTheme = DialogThemeData(
  backgroundColor: AppColors.surface,
  surfaceTintColor: AppColors.transparent,
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadii.card)),
    side: AppBorder.side,
  ),
);

const _scheme = ColorScheme.light(
  primary: AppColors.primary,
  onPrimary: AppColors.surface,
  secondary: AppColors.sky,
  onSecondary: AppColors.skyInk,
  surface: AppColors.surface,
  onSurface: AppColors.ink,
  error: AppColors.error,
  onError: AppColors.surface,
);

const _appBarTheme = AppBarTheme(
  backgroundColor: AppColors.surface,
  foregroundColor: AppColors.ink,
  surfaceTintColor: AppColors.transparent,
  elevation: 0,
  scrolledUnderElevation: 0,
  centerTitle: false,
  titleTextStyle: AppTextStyles.sectionTitle,
);

const _textSelectionTheme = TextSelectionThemeData(
  cursorColor: AppColors.primary,
  selectionColor: AppColors.primaryTint,
  selectionHandleColor: AppColors.primary,
);

const _dividerTheme = DividerThemeData(
  color: AppColors.border,
  thickness: AppSizes.borderWidth,
  space: AppSizes.borderWidth,
);

const _progressTheme = ProgressIndicatorThemeData(
  color: AppColors.primary,
  linearTrackColor: AppColors.border,
  linearMinHeight: AppSizes.xpBarHeight,
  circularTrackColor: AppColors.border,
);

final _textButtonStyle = TextButton.styleFrom(
  foregroundColor: AppColors.primaryDark,
  textStyle: AppTextStyles.link,
);

final _textTheme = TextTheme(
  displayLarge: AppTextStyles.authTitle,
  displayMedium: AppTextStyles.greeting,
  displaySmall: AppTextStyles.profileName,
  headlineLarge: AppTextStyles.sectionTitle,
  headlineMedium: AppTextStyles.sectionTitle,
  headlineSmall: AppTextStyles.sectionTitle,
  titleLarge: AppTextStyles.cardTitle,
  titleMedium: AppTextStyles.statValue,
  titleSmall: AppTextStyles.body,
  bodyLarge: AppTextStyles.body,
  bodyMedium: AppTextStyles.body,
  bodySmall: AppTextStyles.meta,
  labelLarge: AppTextStyles.button,
  labelMedium: AppTextStyles.navLabel,
  labelSmall: AppTextStyles.smallMeta,
);

final _filledButtonStyle = FilledButton.styleFrom(
  backgroundColor: AppColors.primary,
  foregroundColor: AppColors.surface,
  disabledBackgroundColor: AppColors.fieldFill,
  disabledForegroundColor: AppColors.inkDisabled,
  minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
  textStyle: AppTextStyles.button,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.card)),
);

final _inputTheme = InputDecorationTheme(
  filled: true,
  fillColor: AppColors.fieldFill,
  contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s16),
  hintStyle: AppTextStyles.field.copyWith(color: AppColors.inkMuted),
  errorStyle: AppTextStyles.smallMeta.copyWith(color: AppColors.error),
  border: _border(AppColors.controlBorder),
  enabledBorder: _border(AppColors.controlBorder),
  focusedBorder: _border(AppColors.primary),
  disabledBorder: _border(AppColors.controlBorder),
  errorBorder: _border(AppColors.error),
  focusedErrorBorder: _border(AppColors.error),
);

OutlineInputBorder _border(Color color) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(AppRadii.card),
  borderSide: BorderSide(color: color, width: AppSizes.borderWidth),
);
