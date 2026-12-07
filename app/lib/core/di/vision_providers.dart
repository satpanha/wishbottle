import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../features/vision/data/vision_remote_data_source.dart';
import '../../features/vision/data/vision_repository_impl.dart';
import '../../features/vision/data/platform_achievement_sharing.dart';
import '../../features/vision/domain/vision.dart';
import '../../features/vision/domain/vision_repository.dart';
import '../../features/vision/domain/achievement_sharing.dart';
import '../../features/vision/presentation/create_vision_view_model.dart';
import '../../features/vision/presentation/vision_state.dart';
import '../../features/vision/presentation/vision_view_model.dart';
import 'auth_providers.dart';
import 'home_providers.dart';
import 'network_providers.dart';
import 'profile_providers.dart';
import 'routing_providers.dart';

final visionRemoteDataSourceProvider = Provider(
  (ref) => VisionRemoteDataSource(ref.watch(apiClientProvider)),
);
final visionRepositoryProvider = Provider<VisionRepository>((ref) {
  ref.watch(authStateProvider.select((auth) => auth.user?.id));
  return VisionRepositoryImpl(ref.watch(visionRemoteDataSourceProvider));
});

typedef _VisionDependencies = ({
  VisionRepository repository,
  void Function() changed,
  void Function() deleted,
  void Function() reflected,
  void Function(Vision) created,
  AchievementSharing sharing,
});
final _visionDependenciesProvider = Provider<_VisionDependencies>(
  (ref) => (
    repository: ref.watch(visionRepositoryProvider),
    sharing: ref.watch(achievementSharingProvider),
    changed: () => ref.invalidate(homeRepositoryProvider),
    deleted: () => ref.read(routerProvider).go('/'),
    reflected: () => ref.read(profileViewModelProvider).refresh(),
    created: (vision) {
      ref.invalidate(homeRepositoryProvider);
      ref.read(routerProvider).go('/visions/${vision.id}/review');
    },
  ),
);
final _createNotifierProvider = NotifierProvider.autoDispose
    .family<CreateVisionViewModel, VisionState, _VisionDependencies>(
      (dependencies) => CreateVisionViewModel(dependencies.repository, dependencies.created),
    );
final createVisionStateProvider = Provider.autoDispose(
  (ref) => ref.watch(_createNotifierProvider(ref.watch(_visionDependenciesProvider))),
);
final createVisionViewModelProvider = Provider.autoDispose(
  (ref) => ref.watch(_createNotifierProvider(ref.watch(_visionDependenciesProvider)).notifier),
);

final _visionNotifierProvider = NotifierProvider.autoDispose
    .family<VisionViewModel, VisionState, (_VisionDependencies, String)>((dependencies) {
      final (wiring, id) = dependencies;
      return VisionViewModel(
        wiring.repository,
        id,
        wiring.changed,
        wiring.deleted,
        wiring.sharing,
        wiring.reflected,
      );
    });
final visionStateProvider = Provider.autoDispose.family<VisionState, String>((ref, id) {
  final provider = _visionNotifierProvider((ref.watch(_visionDependenciesProvider), id));
  ref.listen(provider, (before, after) {
    final result = after.completion;
    if (result != null && result != before?.completion) {
      ref.read(profileViewModelProvider).applyCompletion(result);
    }
  });
  return ref.watch(provider);
});
final visionViewModelProvider = Provider.autoDispose.family<VisionViewModel, String>(
  (ref, id) =>
      ref.watch(_visionNotifierProvider((ref.watch(_visionDependenciesProvider), id)).notifier),
);

final achievementSharingProvider = Provider<AchievementSharing>(
  (ref) => PlatformAchievementSharing(SharePlus.instance),
);
