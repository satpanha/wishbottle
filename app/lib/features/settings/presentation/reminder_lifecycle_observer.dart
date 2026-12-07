import 'package:flutter/widgets.dart';

class ReminderLifecycleObserver with WidgetsBindingObserver {
  ReminderLifecycleObserver(this.onResume);
  final VoidCallback onResume;
  WidgetsBinding? _binding;

  void start() {
    try {
      _binding = WidgetsBinding.instance;
    } on Error {
      return;
    }
    _binding!.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResume();
  }

  void dispose() => _binding?.removeObserver(this);
}
