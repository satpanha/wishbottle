import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../home/domain/home_snapshot.dart';
import 'profile_state.dart';

AsyncValue<HomeSnapshot> sharedHomeState(
  AsyncValue<HomeSnapshot> home,
  AsyncValue<ProfileState> profile,
) => profile.when(
  data: (state) => home.whenData((snapshot) => snapshot.copyWith(user: state.user)),
  error: (error, stack) => AsyncError(error, stack),
  loading: () => const AsyncLoading(),
);
