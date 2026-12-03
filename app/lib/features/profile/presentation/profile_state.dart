import '../../auth/domain/user.dart';
import 'badge_catalog.dart';

class ProfileState {
  const ProfileState({required this.user, this.isLoggingOut = false, this.error});
  final User user;
  final bool isLoggingOut;
  final String? error;

  double get xpFraction =>
      user.xpForNextLevel > 0 ? (user.xpIntoLevel / user.xpForNextLevel).clamp(0, 1) : 0;
  List<ProfileBadge> get badges => profileBadges(user);

  ProfileState copyWith({User? user, bool? isLoggingOut, String? error}) => ProfileState(
    user: user ?? this.user,
    isLoggingOut: isLoggingOut ?? this.isLoggingOut,
    error: error,
  );
}
