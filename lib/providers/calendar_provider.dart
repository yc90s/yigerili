import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ViewMode { month, week }

class CalendarState {
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final ViewMode viewMode;

  const CalendarState({
    required this.selectedDate,
    required this.focusedMonth,
    required this.viewMode,
  });

  CalendarState copyWith({
    DateTime? selectedDate,
    DateTime? focusedMonth,
    ViewMode? viewMode,
  }) {
    return CalendarState(
      selectedDate: selectedDate ?? this.selectedDate,
      focusedMonth: focusedMonth ?? this.focusedMonth,
      viewMode: viewMode ?? this.viewMode,
    );
  }
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  CalendarNotifier() : super(_initialState());

  static CalendarState _initialState() {
    final now = DateTime.now();
    return CalendarState(
      selectedDate: now,
      focusedMonth: DateTime(now.year, now.month),
      viewMode: ViewMode.month,
    );
  }

  void selectDate(DateTime date) {
    state = state.copyWith(selectedDate: date);
  }

  void changeMonth(int delta) {
    final newMonth = DateTime(
      state.focusedMonth.year,
      state.focusedMonth.month + delta,
      1,
    );
    state = state.copyWith(focusedMonth: newMonth);
  }

  void goToMonth(DateTime month) {
    state = state.copyWith(
      focusedMonth: DateTime(month.year, month.month, 1),
    );
  }

  void toggleViewMode() {
    state = state.copyWith(
      viewMode:
          state.viewMode == ViewMode.month ? ViewMode.week : ViewMode.month,
    );
  }

  void setViewMode(ViewMode mode) {
    state = state.copyWith(viewMode: mode);
  }

  void goToToday() {
    final now = DateTime.now();
    state = state.copyWith(
      selectedDate: now,
      focusedMonth: DateTime(now.year, now.month, 1),
    );
  }
}

final calendarProvider =
    StateNotifierProvider<CalendarNotifier, CalendarState>(
  (ref) => CalendarNotifier(),
);
