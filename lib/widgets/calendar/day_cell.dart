import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/utils/lunar_utils.dart';
import '../../core/utils/date_utils.dart';

class DayCell extends StatelessWidget {
  final DateTime date;
  final bool isCurrentMonth;
  final bool isSelected;
  final bool isToday;
  final String lunarText;
  final bool isSolarTerm;
  final bool isLunarFestival;
  final List<Color> eventColors;
  final bool hasBirthday;
  final bool hideIfNotCurrentMonth;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const DayCell({
    super.key,
    required this.date,
    required this.isCurrentMonth,
    required this.isSelected,
    required this.isToday,
    required this.lunarText,
    this.isSolarTerm = false,
    this.isLunarFestival = false,
    this.eventColors = const [],
    this.hasBirthday = false,
    this.hideIfNotCurrentMonth = true,
    this.onTap,
    this.onLongPress,
  });

  factory DayCell.fromDate({
    required DateTime date,
    required DateTime focusedMonth,
    required DateTime? selectedDate,
    List<Color> eventColors = const [],
    bool hasBirthday = false,
    bool hideIfNotCurrentMonth = true,
    VoidCallback? onTap,
    VoidCallback? onLongPress,
  }) {
    final lunarInfo = LunarUtils.solarToLunarInfo(date);
    final lunarText = LunarUtils.getLunarDisplayText(
      solarTerm: lunarInfo['solarTerm'] as String?,
      lunarFestivals: lunarInfo['lunarFestivals'] as List<String>?,
      lunarDay: lunarInfo['lunarDay'] as int?,
      lunarMonthCN: lunarInfo['lunarMonthCN'] as String?,
      lunarDayCN: lunarInfo['lunarDayCN'] as String?,
    );

    return DayCell(
      date: date,
      isCurrentMonth: date.month == focusedMonth.month,
      isSelected: selectedDate != null && date.isSameDay(selectedDate),
      isToday: date.isToday,
      lunarText: lunarText,
      isSolarTerm:
          (lunarInfo['solarTerm'] as String?)?.isNotEmpty ?? false,
      isLunarFestival:
          (lunarInfo['lunarFestivals'] as List<String>?)?.isNotEmpty ?? false,
      eventColors: eventColors,
      hasBirthday: hasBirthday,
      hideIfNotCurrentMonth: hideIfNotCurrentMonth,
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color dayTextColor;
    if (!isCurrentMonth) {
      dayTextColor = colorScheme.onSurface.withOpacity(0.3);
    } else if (isToday) {
      dayTextColor = colorScheme.onPrimary;
    } else if (isSelected) {
      dayTextColor = colorScheme.onSecondaryContainer;
    } else {
      dayTextColor = colorScheme.onSurface;
    }

    Color lunarTextColor;
    if (isSolarTerm) {
      lunarTextColor = AppColors.solarTerm;
    } else if (isLunarFestival) {
      lunarTextColor = AppColors.lunarFestival;
    } else if (!isCurrentMonth) {
      lunarTextColor = colorScheme.onSurface.withOpacity(0.2);
    } else {
      lunarTextColor = colorScheme.onSurface.withOpacity(0.6);
    }

    // Non-current month (and not in week view): show empty cell
    if (!isCurrentMonth && hideIfNotCurrentMonth) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        height: AppSpacing.dayCellHeight,
        decoration: BoxDecoration(
          color: isToday
              ? colorScheme.primary
              : isSelected
                  ? colorScheme.secondaryContainer
                  : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: AppTypography.dayNumber.copyWith(color: dayTextColor),
            ),
            const SizedBox(height: 2),
            Text(
              lunarText,
              style: AppTypography.lunarText.copyWith(color: lunarTextColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (hasBirthday) ...[
              const SizedBox(height: 2),
              Icon(Icons.cake, size: 10, color: Colors.pink),
            ],
            if (eventColors.isNotEmpty) ...[
              const SizedBox(height: 2),
              _EventDots(colors: eventColors),
            ],
          ],
        ),
      ),
    );
  }
}

class _EventDots extends StatelessWidget {
  final List<Color> colors;

  const _EventDots({required this.colors});

  @override
  Widget build(BuildContext context) {
    final displayColors = colors.take(3).toList();
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: displayColors
          .map((c) => Container(
                width: 4,
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                ),
              ))
          .toList(),
    );
  }
}
