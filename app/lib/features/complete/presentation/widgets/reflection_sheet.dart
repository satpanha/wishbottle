import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../vision/presentation/vision_state.dart';

class ReflectionSheet extends ConsumerStatefulWidget {
  const ReflectionSheet({super.key, required this.visionId});
  final String visionId;

  @override
  ConsumerState<ReflectionSheet> createState() => _ReflectionSheetState();
}

class _ReflectionSheetState extends ConsumerState<ReflectionSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await ref
        .read(visionViewModelProvider(widget.visionId))
        .saveReflection(_text.text);
    if (mounted && saved) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(visionStateProvider(widget.visionId));
    return PopScope(canPop: !state.isSavingReflection, child: _sheet(state));
  }

  Widget _sheet(VisionState state) => Material(
    color: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.hero)),
      side: AppBorder.side,
    ),
    clipBehavior: Clip.antiAlias,
    child: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24,
          AppSpacing.s24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _fields(state),
      ),
    ),
  );

  Widget _fields(VisionState state) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        header: true,
        liveRegion: true,
        child: Text(state.completion?.encouragement ?? '', style: AppTextStyles.profileName),
      ),
      const SizedBox(height: AppSpacing.s16),
      Text(state.completion?.reflectionPrompt ?? ''),
      AppTextField(
        controller: _text,
        label: 'Reflection (optional)',
        maxLines: 3,
        enabled: !state.isSavingReflection,
        errorText: state.reflectionError,
      ),
      const SizedBox(height: AppSpacing.s16),
      _actions(state),
    ],
  );

  Widget _actions(VisionState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PrimaryButton(label: 'Save', isLoading: state.isSavingReflection, onPressed: _save),
      TextButton(
        onPressed: state.isSavingReflection ? null : () => Navigator.of(context).pop(),
        child: const Text('Skip'),
      ),
    ],
  );
}
