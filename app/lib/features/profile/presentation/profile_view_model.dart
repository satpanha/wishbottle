import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/error_message.dart';
import '../../auth/domain/user.dart';
import '../../complete/domain/complete_result.dart';
import '../domain/completion_user.dart';
import '../domain/profile_repository.dart';
import 'profile_state.dart';

class ProfileViewModel extends AsyncNotifier<ProfileState> {
  ProfileViewModel(this.repository);
  final ProfileRepository repository;
  int _revision = 0;
  CompleteResult? _latestCompletion;

  @override
  Future<ProfileState> build() async => ProfileState(user: _merge(await repository.load()));

  User _merge(User user) {
    final completion = _latestCompletion;
    return completion != null && user.xp < completion.user.xp
        ? completionUser(user, completion)
        : user;
  }

  Future<void> refresh() async {
    final revision = ++_revision;
    final previous = state.asData?.value;
    if (previous == null) state = const AsyncLoading();
    try {
      final user = await repository.load();
      if (ref.mounted && revision == _revision) state = AsyncData(ProfileState(user: _merge(user)));
    } catch (error, stack) {
      if (!ref.mounted || revision != _revision) return;
      state = previous == null
          ? AsyncError(error, stack)
          : AsyncData(previous.copyWith(error: errorMessage(error)));
    }
  }

  void applyCompletion(CompleteResult result) {
    final previous = state.asData?.value;
    final currentXp = previous?.user.xp ?? _latestCompletion?.user.xp;
    if (currentXp != null && currentXp > result.user.xp) return;
    _latestCompletion = result;
    _revision++;
    if (previous != null) {
      state = AsyncData(previous.copyWith(user: completionUser(previous.user, result)));
    }
    unawaited(refresh());
  }

  Future<void> logout() async {
    final previous = state.asData?.value;
    if (previous == null || previous.isLoggingOut) return;
    state = AsyncData(previous.copyWith(isLoggingOut: true));
    try {
      await repository.logout();
      if (ref.mounted) state = AsyncData(previous);
    } catch (error) {
      if (ref.mounted) state = AsyncData(previous.copyWith(error: errorMessage(error)));
    }
  }
}
