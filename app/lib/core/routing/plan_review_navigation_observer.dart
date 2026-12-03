import 'package:material_ui/material_ui.dart';

class PlanReviewNavigationObserver extends NavigatorObserver {
  PlanReviewNavigationObserver(this.openDetail, {required this.refreshHome});
  static const reviewRouteName = 'plan-review';
  static const detailRouteName = 'vision-detail';
  final ValueChanged<String> openDetail;
  final VoidCallback refreshHome;

  @override
  void didPop(Route<Object?> route, Route<Object?>? previousRoute) => _detailClosed(route);

  @override
  void didRemove(Route<Object?> route, Route<Object?>? previousRoute) => _detailClosed(route);

  void _detailClosed(Route<Object?> route) {
    if (route.settings.name != detailRouteName) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigator?.mounted == true) refreshHome();
    });
  }

  @override
  void didPush(Route<Object?> route, Route<Object?>? previousRoute) {
    final id = previousRoute?.settings.arguments;
    if (previousRoute?.settings.name != reviewRouteName ||
        id is! String ||
        route is! MaterialPageRoute<void> ||
        route.settings.name != null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigator?.mounted == true && route.isCurrent) openDetail(id);
    });
  }
}
