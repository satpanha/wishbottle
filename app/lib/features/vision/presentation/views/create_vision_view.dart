import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/bottle_art.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/vision_draft.dart';
import '../widgets/plan_form_fields.dart';
import '../widgets/vision_suggestions.dart';
import '../vision_state.dart';

class CreateVisionView extends ConsumerStatefulWidget {
  const CreateVisionView({super.key});
  @override
  ConsumerState<CreateVisionView> createState() => _CreateVisionViewState();
}

class _CreateVisionViewState extends ConsumerState<CreateVisionView> {
  final _form = GlobalKey<FormState>();
  final _fields = PlanFormControllers();

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createVisionStateProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create vision'),
        leading: IconButton(
          tooltip: 'Back to home',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: _body(state),
      bottomNavigationBar: _footer(state),
    );
  }

  Widget _body(VisionState state) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: formWidth,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _contents(state),
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _contents(VisionState state) => [
    _intro,
    const SizedBox(height: AppSpacing.s18),
    PlanFormFields(
      controllers: _fields,
      enabled: !state.isLoading,
      dateLabel: 'Target date (YYYY-MM-DD)',
      dateError: state.dateError,
      titleHint: 'Learn guitar',
      descriptionHint: 'Why does this matter to you?',
      dateHint: 'YYYY-MM-DD',
    ),
    VisionSuggestions(
      enabled: !state.isLoading,
      onSelected: (title) => _fields.title.text = title,
    ),
    const SizedBox(height: AppSpacing.s24),
    if (state.error != null && state.dateError == null)
      Text(state.error!, semanticsLabel: state.error),
    if (state.isLoading) const Text('Making a kind, practical plan for you…'),
  ];

  Widget _footer(VisionState state) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(border: Border(top: AppBorder.side)),
      padding: EdgeInsets.fromLTRB(20, AppSpacing.s12, 20, 28 + bottomInset),
      child: SafeArea(
        top: false,
        child: PrimaryButton(
          label: 'Make my plan',
          isLoading: state.isLoading,
          onPressed: _submit,
        ),
      ),
    );
  }

  Widget get _intro => Row(
    children: [
      BottleArt.mascot(),
      const SizedBox(width: AppSpacing.s12),
      const Expanded(
        child: AppCard(
          padding: EdgeInsets.all(AppSpacing.s14),
          child: Text(
            'What would you like to move toward? Small beginnings count.',
            style: AppTextStyles.field,
          ),
        ),
      ),
    ],
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    ref
        .read(createVisionViewModelProvider)
        .create(
          VisionDraft(
            title: _fields.title.text,
            description: _fields.description.text,
            targetDate: _fields.date.text,
          ),
        );
  }
}
