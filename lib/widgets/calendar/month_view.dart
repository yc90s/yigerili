import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_spacing.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/birthdays_provider.dart';
import 'day_cell.dart';

class MonthView extends ConsumerStatefulWidget {
  const MonthView({super.key});

  @override
  ConsumerState<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends ConsumerState<MonthView> {
  static const int _initialPage = 1200;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime _getMonthFromPageIndex(int index) {
    final now = DateTime.now();
    return DateTime(now.year, now.month + (index - _initialPage), 1);
  }

  int _getPageIndexFromMonth(DateTime month) {
    final now = DateTime.now();
    final diff = (month.year - now.year) * 12 + (month.month - now.month);
    return _initialPage + diff;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Sync page controller with focusedMonth changes from outside
    ref.listen<CalendarState>(calendarProvider, (prev, next) {
      if (prev?.focusedMonth != next.focusedMonth) {
        final targetIndex = _getPageIndexFromMonth(next.focusedMonth);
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
        // Month grid
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              final month = _getMonthFromPageIndex(index);
              ref.read(calendarProvider.notifier).goToMonth(month);
            },
            itemBuilder: (context, pageIndex) {
              final month = _getMonthFromPageIndex(pageIndex);
              return _MonthGrid(month: month);
            },
          ),
        ),
      ],
    );
  }
}

class _MonthGrid extends ConsumerWidget {
  final DateTime month;

  const _MonthGrid({required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);
    final eventsAsync = ref.watch(eventsByMonthProvider(month));
    final categoriesAsync = ref.watch(categoriesProvider);
    final birthdaysAsync = ref.watch(birthdaysProvider);

    // Build a map of date -> list of category colors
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
          if (color != null) {
            eventColorMap[date]!.add(color);
          }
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

    // Generate 42 cells (6 rows x 7 cols)
    final firstDay = DateTime(month.year, month.month, 1);
    final startWeekday = firstDay.weekday % 7; // Sunday = 0
    final gridStart = firstDay.subtract(Duration(days: startWeekday));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          childAspectRatio: 0.75,
        ),
        itemCount: 42,
        itemBuilder: (context, index) {
          final date = gridStart.add(Duration(days: index));
          final dateKey = DateTime(date.year, date.month, date.day);

          return DayCell.fromDate(
            date: date,
            focusedMonth: month,
            selectedDate: calendarState.selectedDate,
            eventColors: eventColorMap[dateKey] ?? [],
            hasBirthday: birthdayDates.contains(dateKey),
            onTap: () {
              ref.read(calendarProvider.notifier).selectDate(date);
            },
            onLongPress: () {
              context.push('/event/new', extra: date);
            },
          );
        },
      ),
    );
  }
}
