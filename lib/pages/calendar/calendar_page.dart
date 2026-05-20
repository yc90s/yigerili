import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/utils/lunar_utils.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/events_provider.dart';
import '../../providers/birthdays_provider.dart';
import '../../widgets/calendar/calendar_header.dart';
import '../../widgets/calendar/month_view.dart';
import '../../widgets/calendar/week_view.dart';
import '../../widgets/events/event_list.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);
    final eventsAsync =
        ref.watch(eventsByDateProvider(calendarState.selectedDate));
    final birthdaysAsync = ref.watch(birthdaysProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Check if selected date has birthdays
    final birthdays = birthdaysAsync.valueOrNull ?? [];
    final selectedBirthdays = birthdays.where((b) {
      final next = getNextBirthdayDate(b);
      return next.year == calendarState.selectedDate.year &&
          next.month == calendarState.selectedDate.month &&
          next.day == calendarState.selectedDate.day;
    }).toList();

    // Lunar info for selected date
    final lunarInfo =
        LunarUtils.solarToLunarInfo(calendarState.selectedDate);
    final lunarDisplay = LunarUtils.getLunarDisplayText(
      solarTerm: lunarInfo['solarTerm'] as String?,
      lunarFestivals: lunarInfo['lunarFestivals'] as List<String>?,
      lunarDay: lunarInfo['lunarDay'] as int?,
      lunarMonthCN: lunarInfo['lunarMonthCN'] as String?,
      lunarDayCN: lunarInfo['lunarDayCN'] as String?,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${calendarState.focusedMonth.year}年${calendarState.focusedMonth.month}月',
        ),
        actions: [
          // View mode toggle
          SegmentedButton<ViewMode>(
            segments: const [
              ButtonSegment(value: ViewMode.month, label: Text('月')),
              ButtonSegment(value: ViewMode.week, label: Text('周')),
            ],
            selected: {calendarState.viewMode},
            onSelectionChanged: (modes) {
              ref
                  .read(calendarProvider.notifier)
                  .setViewMode(modes.first);
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'birthdays':
                  context.push('/birthdays');
                  break;
                case 'categories':
                  context.push('/categories');
                  break;
                case 'settings':
                  context.push('/settings');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'birthdays',
                child: ListTile(
                  leading: Icon(Icons.cake),
                  title: Text('生日提醒'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'categories',
                child: Text('分类管理'),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Text('设置'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Calendar header
          CalendarHeader(
            focusedMonth: calendarState.focusedMonth,
            onPrevious: () {
              if (calendarState.viewMode == ViewMode.week) {
                final prevWeek =
                    calendarState.selectedDate.subtract(const Duration(days: 7));
                ref.read(calendarProvider.notifier).selectDate(prevWeek);
                ref
                    .read(calendarProvider.notifier)
                    .goToMonth(prevWeek);
              } else {
                ref.read(calendarProvider.notifier).changeMonth(-1);
              }
            },
            onNext: () {
              if (calendarState.viewMode == ViewMode.week) {
                final nextWeek =
                    calendarState.selectedDate.add(const Duration(days: 7));
                ref.read(calendarProvider.notifier).selectDate(nextWeek);
                ref
                    .read(calendarProvider.notifier)
                    .goToMonth(nextWeek);
              } else {
                ref.read(calendarProvider.notifier).changeMonth(1);
              }
            },
            onToday: () =>
                ref.read(calendarProvider.notifier).goToToday(),
          ),

          // Calendar view
          Expanded(
            flex: calendarState.viewMode == ViewMode.month ? 5 : 2,
            child: calendarState.viewMode == ViewMode.month
                ? const MonthView()
                : const WeekView(),
          ),

          // Selected date info
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant.withOpacity(0.3),
              border: Border(
                top: BorderSide(
                  color: colorScheme.outlineVariant.withOpacity(0.3),
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  '${calendarState.selectedDate.month}月${calendarState.selectedDate.day}日',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '$lunarDisplay ${lunarInfo['ganzhiYear'] ?? ''}年${lunarInfo['zodiac'] ?? ''}年',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                if (selectedBirthdays.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.sm),
                  ...selectedBirthdays.map((b) => Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.pink.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.cake,
                                  size: 12, color: Colors.pink),
                              const SizedBox(width: 2),
                              Text(
                                b.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.pink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
              ],
            ),
          ),

          // Event list
          Expanded(
            flex: 3,
            child: eventsAsync.when(
              data: (events) => EventList(events: events),
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('错误: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/event/new',
              extra: calendarState.selectedDate);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
