import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/widgets/primary_button.dart';

class SessionView extends ConsumerWidget {
  const SessionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Wish Bottle')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('You’re signed in. One small step at a time.'),
            const SizedBox(height: 24),
            if (auth.error != null) Text(auth.error!),
            PrimaryButton(
              label: 'Log out',
              isLoading: auth.isLoading,
              onPressed: ref.read(authViewModelProvider).logout,
            ),
          ],
        ),
      ),
    );
  }
}
