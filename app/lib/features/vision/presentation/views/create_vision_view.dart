import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/vision_draft.dart';
import '../widgets/plan_form_fields.dart';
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
    child: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _intro(context),
            const SizedBox(height: 22),
            PlanFormFields(
              controllers: _fields,
              enabled: !state.isLoading,
              dateLabel: 'Target date (YYYY-MM-DD)',
              dateError: state.dateError,
            ),
            _suggestions(state.isLoading),
            if (state.error != null && state.dateError == null) _error(state.error!),
            if (state.isLoading) _loadingMessage,
          ],
        ),
      ),
    ),
  );

  Widget _intro(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: WishBottleColors.lavender,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: Colors.white,
          child: Icon(Icons.lightbulb_outline_rounded, color: WishBottleColors.darkPurple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'What would you like to move toward? Small beginnings count.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _suggestions(bool busy) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _suggestion('Learn guitar', 'Practice guitar a little each day.', busy),
      _suggestion('Run 5K', 'Build up to running five kilometres.', busy),
      _suggestion('Read more', 'Build a steady daily reading habit.', busy),
    ],
  );

  Widget _suggestion(String title, String description, bool busy) => ActionChip(
    label: Text(title),
    onPressed: busy ? null : () => _applySuggestion(title, description),
  );

  void _applySuggestion(String title, String description) {
    _fields.title.text = title;
    _fields.description.text = description;
  }

  Widget _error(String message) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(message, style: const TextStyle(color: Color(0xffb3261e))),
  );

  Widget get _loadingMessage => const Padding(
    padding: EdgeInsets.only(top: 12),
    child: Text('Making a kind, practical plan for you…'),
  );

  Widget _footer(VisionState state) => SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: WishBottleColors.border, width: 2)),
      ),
      child: PrimaryButton(
        label: 'Make my plan',
        isLoading: state.isLoading,
        onPressed: state.isLoading ? null : _submit,
      ),
    ),
  );

  void _submit() {
    if (!_form.currentState!.validate()) return;
    ref.read(createVisionViewModelProvider).create(
      VisionDraft(
        title: _fields.title.text,
        description: _fields.description.text,
        targetDate: _fields.date.text,
      ),
    );
  }
}
