import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/plan_entry.dart';
import 'plan_entry_dialog.dart';

class PlanEntryActions extends ConsumerWidget {
  const PlanEntryActions({super.key, required this.entry, required this.visionId});
  final PlanEntry entry;
  final String visionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(visionStateProvider(visionId).select((state) => state.isLoading));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Edit ${entry.title}',
          onPressed: busy ? null : () => _edit(context, ref),
          icon: const Icon(Icons.edit_outlined),
        ),
        IconButton(
          tooltip: 'Delete ${entry.title}',
          onPressed: busy ? null : () => _delete(context, ref),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final changed = await showDialog<PlanEntry>(
      context: context,
      builder: (_) => PlanEntryDialog(entry: entry),
    );
    if (changed != null && context.mounted) {
      await ref.read(visionViewModelProvider(visionId)).update(changed);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${entry.title}?'),
        content: const Text(
          'This removes this item and everything inside it. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(visionViewModelProvider(visionId)).delete(entry);
    }
  }
}
