import '../../../core/utils/json.dart';
import 'today_item.dart';

class TodayResult {
  TodayResult({
    required this.date,
    required this.completedToday,
    required this.totalToday,
    required List<TodayItem> items,
  }) : items = List.unmodifiable(items);
  final String date;
  final int completedToday, totalToday;
  final List<TodayItem> items;

  factory TodayResult.fromJson(Json json) => TodayResult(
    date: json['date'] as String,
    completedToday: json['completedToday'] as int,
    totalToday: json['totalToday'] as int,
    items: parseList(json['items'], TodayItem.fromJson),
  );
}
