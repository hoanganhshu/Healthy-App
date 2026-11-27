import '../../../../models/daily_log.dart';

enum HomeStatus { loading, ready, failure }

class HomeState {
  const HomeState({
    required this.selectedDate,
    required this.logs,
    this.status = HomeStatus.loading,
    this.errorMessage,
  });

  final DateTime selectedDate;
  final Map<String, DailyLog> logs;
  final HomeStatus status;
  final String? errorMessage;

  DailyLog get currentLog => logs[_key(selectedDate)]!;
  bool get isLoaded => status == HomeStatus.ready;

  HomeState copyWith({
    DateTime? selectedDate,
    Map<String, DailyLog>? logs,
    HomeStatus? status,
    String? errorMessage,
  }) => HomeState(
    selectedDate: selectedDate ?? this.selectedDate,
    logs: logs ?? this.logs,
    status: status ?? this.status,
    errorMessage: errorMessage,
  );

  static String _key(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
