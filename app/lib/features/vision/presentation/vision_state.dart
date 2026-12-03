import '../domain/vision.dart';
import '../../complete/domain/complete_result.dart';

class VisionState {
  const VisionState({
    this.vision,
    this.isLoading = false,
    this.error,
    this.dateError,
    this.completion,
    this.isSavingReflection = false,
    this.reflectionError,
  });
  final Vision? vision;
  final bool isLoading;
  final String? error, dateError;
  final CompleteResult? completion;
  final bool isSavingReflection;
  final String? reflectionError;
  bool get isBusy => isLoading || completion != null;

  String? get celebration {
    final result = completion;
    if (result == null) return null;
    final level = result.user.leveledUp ? 'You reached level ${result.user.level}!' : null;
    if (result.bottle.isFull) return 'Your bottle is full!${level == null ? '' : '\n$level'}';
    return level ?? (result.newBadges.isEmpty ? null : 'New badges earned!');
  }

  VisionState copyWith({
    Vision? vision,
    bool? isLoading,
    String? error,
    String? dateError,
    CompleteResult? completion,
    bool clearCompletion = false,
    bool? isSavingReflection,
    String? reflectionError,
  }) => VisionState(
    vision: vision ?? this.vision,
    isLoading: isLoading ?? this.isLoading,
    error: error,
    dateError: dateError,
    completion: clearCompletion ? null : completion ?? this.completion,
    isSavingReflection: isSavingReflection ?? this.isSavingReflection,
    reflectionError: reflectionError,
  );
}

class PlanSaveResult {
  const PlanSaveResult({this.error, this.dateError});
  final String? error, dateError;
  bool get succeeded => error == null;
}
