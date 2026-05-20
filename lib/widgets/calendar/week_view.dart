import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/date_utils.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/birthdays_provider.dart';
import 'day_cell.dart';

class WeekView extends ConsumerStatefulWidget {
  const WeekView({super.key});

  @override
  ConsumerState<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends ConsumerState<WeekView> {
  static const int _initialPage = 1200;
  late PageController _pageController;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPage);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Compute correct initial page from selectedDate before first frame renders
    if (!_hasInitialized) {
      _hasInitialized = true;
      final selectedDate = ref.read(calendarProvider).selectedDate;
      final targetPage = _getPageIndexFromDate(selectedDate);
      if (targetPage != _initialPage) {
        _pageController.dispose();
        _pageController = PageController(initialPage: targetPage);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime _getWeekStartFromIndex(int index) {
    final now = DateTime.now();
    final currentWeekStart = now.startOfWeek;
    return currentWeekStart.add(Duration(days: (index - _initialPage) * 7));
  }

  int _getPageIndexFromDate(DateTime date) {
    final now = DateTime.now();
    final currentWeekStart = now.startOfWeek;
    final targetWeekStart = date.startOfWeek;
    final diff = targetWeekStart.difference(currentWeekStart).inDays ~/ 7;
    return _initialPage + diff;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Sync page controller with selectedDate changes (arrow presses, "today" button)
    ref.listen<CalendarState>(calendarProvider, (prev, next) {
      if (prev?.selectedDate != next.selectedDate) {
        final targetIndex = _getPageIndexFromDate(next.selectedDate);
        if (_pageController.hasClients &&
            (_pageController.page?.round() ?? _initialPage) != targetIndex) {
          _pageController.animateToPage(
            targetIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      }
    });

    return Column(
      children: [
        // Weekday header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: ['日', '一', '二', '三', '四', '五', '六']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 4),
        // Week row
        SizedBox(
          height: 72,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              final weekStart = _getWeekStartFromIndex(index);
              ref.read(calendarProvider.notifier).goToMonth(weekStart);
            },
            itemBuilder: (context, pageIndex) {
              final weekStart = _getWeekStartFromIndex(pageIndex);
              return _WeekRow(weekStart: weekStart);
            },
          ),
        ),
      ],
    );
  }
}

class _WeekRow extends ConsumerWidget {
  final DateTime weekStart;

  const _WeekRow({required this.weekStart});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final birthdaysAsync = ref.watch(birthdaysProvider);

    final weekEnd = weekStart.add(const Duration(days: 7));
    final eventsAsync = ref.watch(
      eventsByDateRangeProvider((start: weekStart, end: weekEnd)),
    );

    final Map<DateTime, List<Color>> eventColorMap = {};
    final categories = categoriesAsync.valueOrNull ?? [];
    final categoryMap = {for (var c in categories) c.id: Color(c.color)};

    eventsAsync.whenData((events) {
      for (final event in events) {
        final date = DateTime(
            event.startDate.year, event.startDate.month, event.startDate.day);
        eventColorMap.putIfAbsent(date, () => []);
        if (event.categoryId != null) {
          final color = categoryMap[event.categoryId];
          if (color != null) eventColorMap[date]!.add(color);
        } else {
          eventColorMap[date]!.add(Theme.of(context).colorScheme.primary);
        }
      }
    });

    // Build birthday date set
    final Set<DateTime> birthdayDates = {};
    final allBirthdays = birthdaysAsync.valueOrNull ?? [];
    for (final b in allBirthdays) {
      final next = getNextBirthdayDate(b);
      birthdayDates.add(DateTime(next.year, next.month, next.day));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Row(
        children: List.generate(7, (i) {
          final date = weekStart.add(Duration(days: i));
          final dateKey = DateTime(date.year, date.month, date.day);

          return Expanded(
            child: DayCell.fromDate(
              date: date,
              focusedMonth: calendarState.focusedMonth,
              selectedDate: calendarState.selectedDate,
              eventColors: eventColorMap[dateKey] ?? [],
              hasBirthday: birthdayDates.contains(dateKey),
              hideIfNotCurrentMonth: false,
              onTap: () {
                ref.read(calendarProvider.notifier).selectDate(date);
              },
              onLongPress: () {
                context.push('/event/new', extra: date);
              },
            ),
          );
        }),
      ),
    );
  }
}
