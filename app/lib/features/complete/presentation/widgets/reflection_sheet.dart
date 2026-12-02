import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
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
    return PopScope(
      canPop: !state.isSavingReflection,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
          child: _fields(state),
        ),
      ),
    );
  }

  Widget _fields(VisionState state) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(state.completion?.encouragement ?? '', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      Text(state.completion?.reflectionPrompt ?? ''),
      AppTextField(
        controller: _text,
        label: 'Reflection (optional)',
        maxLines: 3,
        enabled: !state.isSavingReflection,
        errorText: state.reflectionError,
      ),
      const SizedBox(height: 16),
      PrimaryButton(label: 'Save', isLoading: state.isSavingReflection, onPressed: _save),
      TextButton(
        onPressed: state.isSavingReflection ? null : () => Navigator.of(context).pop(),
        child: const Text('Skip'),
      ),
    ],
  );
}
