import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

enum AppButtonVariant { primary, secondary }

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  }) : variant = AppButtonVariant.primary;

  const PrimaryButton.secondary({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  }) : variant = AppButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;

  bool get _enabled => onPressed != null && !isLoading;
  bool get _secondary => variant == AppButtonVariant.secondary;

  Color get _foreground => !_enabled
      ? AppColors.inkDisabled
      : _secondary
      ? AppColors.primaryDark
      : AppColors.surface;

  Widget get _child => isLoading
      ? SizedBox.square(
          dimension: AppSizes.spinner,
          child: CircularProgressIndicator(
            strokeWidth: AppSizes.borderWidth,
            color: _secondary ? AppColors.primaryDark : AppColors.primary,
            semanticsLabel: 'Please wait',
          ),
        )
      : Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: AppTextStyles.button.copyWith(color: _foreground),
        );

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: _decoration,
    child: FilledButton(
      onPressed: _enabled ? onPressed : null,
      style: _style,
      child: Semantics(
        label: label,
        value: isLoading ? 'Please wait' : null,
        liveRegion: isLoading,
        excludeSemantics: true,
        child: _child,
      ),
    ),
  );

  BoxDecoration get _decoration => BoxDecoration(
    borderRadius: BorderRadius.circular(AppRadii.card),
    boxShadow: _enabled && !_secondary
        ? AppShadows.primaryButton
        : AppShadows.secondaryButton,
  );

  ButtonStyle get _style => FilledButton.styleFrom(
    backgroundColor: _secondary ? AppColors.surface : AppColors.primary,
    foregroundColor: _foreground,
    disabledBackgroundColor: AppColors.fieldFill,
    disabledForegroundColor: AppColors.inkDisabled,
    minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s16,
      vertical: AppSpacing.s14,
    ),
    textStyle: AppTextStyles.button,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.card),
      side: _secondary ? AppBorder.side : BorderSide.none,
    ),
  );
}
