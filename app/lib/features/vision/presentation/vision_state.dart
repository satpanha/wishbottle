import '../domain/vision.dart';

class VisionState {
  const VisionState({this.vision, this.isLoading = false, this.error});
  final Vision? vision;
  final bool isLoading;
  final String? error;

  VisionState copyWith({Vision? vision, bool? isLoading, String? error}) => VisionState(
    vision: vision ?? this.vision,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}
