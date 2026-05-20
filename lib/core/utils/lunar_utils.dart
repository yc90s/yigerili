import 'package:lunar/lunar.dart';

class LunarUtils {
  LunarUtils._();

  /// Convert a solar DateTime to a map of lunar info
  static Map<String, dynamic> solarToLunarInfo(DateTime solarDate) {
    final lunar = Lunar.fromDate(solarDate);
    final solar = Solar.fromDate(solarDate);

    return {
      'lunarYear': lunar.getYear(),
      'lunarMonth': lunar.getMonth(),
      'lunarDay': lunar.getDay(),
      'isLeapMonth': lunar.getMonth() < 0,
      'lunarMonthCN': lunar.getMonthInChinese(),
      'lunarDayCN': lunar.getDayInChinese(),
      'solarTerm': lunar.getJieQi(),
      'lunarFestivals': lunar.getFestivals(),
      'solarFestivals': solar.getFestivals(),
      'ganzhiYear': lunar.getYearInGanZhi(),
      'zodiac': lunar.getYearShengXiao(),
    };
  }

  /// Get display text for a day cell's lunar line
  /// Priority: solar term > lunar festival > month name (if 1st) > lunar day
  static String getLunarDisplayText({
    String? solarTerm,
    List<String>? lunarFestivals,
    int? lunarDay,
    String? lunarMonthCN,
    String? lunarDayCN,
  }) {
    if (solarTerm != null && solarTerm.isNotEmpty) return solarTerm;
    if (lunarFestivals != null && lunarFestivals.isNotEmpty) {
      return lunarFestivals.first;
    }
    if (lunarDay == 1) return lunarMonthCN ?? '';
    return lunarDayCN ?? '';
  }

  /// Generate lunar info list for an entire month grid (42 cells)
  static List<Map<String, dynamic>> generateMonthLunarInfo(DateTime yearMonth) {
    final firstDay = DateTime(yearMonth.year, yearMonth.month, 1);
    final startWeekday = firstDay.weekday % 7; // Sunday = 0
    final gridStart = firstDay.subtract(Duration(days: startWeekday));

    return List.generate(42, (i) {
      final date = gridStart.add(Duration(days: i));
      return {
        'date': date,
        ...solarToLunarInfo(date),
      };
    });
  }

  /// Generate lunar info for a week containing the given date
  static List<Map<String, dynamic>> generateWeekLunarInfo(DateTime date) {
    final startOfWeek = date.subtract(Duration(days: date.weekday % 7));
    return List.generate(7, (i) {
      final d = startOfWeek.add(Duration(days: i));
      return {
        'date': d,
        ...solarToLunarInfo(d),
      };
    });
  }

  /// Convert a lunar date (month, day) to solar date for a given year
  static DateTime? lunarToSolar({
    required int lunarYear,
    required int lunarMonth,
    required int lunarDay,
  }) {
    try {
      final lunar = Lunar.fromYmd(lunarYear, lunarMonth, lunarDay);
      final solar = lunar.getSolar();
      return DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
    } catch (_) {
      return null;
    }
  }

  /// Get the next occurrence of a birthday (solar or lunar)
  /// For lunar birthdays, converts to the corresponding solar date in current/next year
  static DateTime getNextBirthday(DateTime birthDate, bool isLunar) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (!isLunar) {
      // Solar birthday: same month/day each year
      var next = DateTime(now.year, birthDate.month, birthDate.day);
      if (next.isBefore(today)) {
        next = DateTime(now.year + 1, birthDate.month, birthDate.day);
      }
      return next;
    }

    // Lunar birthday: convert lunar month/day to solar for this year
    final lunarInfo = solarToLunarInfo(birthDate);
    final lunarMonth = lunarInfo['lunarMonth'] as int;
    final lunarDay = lunarInfo['lunarDay'] as int;

    // Try this year
    final baseLunarYear = lunarInfo['lunarYear'] as int;
    final yearOffset = now.year - birthDate.year;
    var solarThisYear = lunarToSolar(
      lunarYear: baseLunarYear + yearOffset,
      lunarMonth: lunarMonth,
      lunarDay: lunarDay,
    );

    // If conversion fails or is in the past, try next year
    if (solarThisYear == null || DateTime(solarThisYear.year, solarThisYear.month, solarThisYear.day).isBefore(today)) {
      // Try next year's lunar date
      for (int offset = 1; offset <= 2; offset++) {
        final tryYear = now.year + offset;
        final lunarYearCalc = baseLunarYear + (tryYear - birthDate.year);
        final result = lunarToSolar(
          lunarYear: lunarYearCalc,
          lunarMonth: lunarMonth,
          lunarDay: lunarDay,
        );
        if (result != null && !DateTime(result.year, result.month, result.day).isBefore(today)) {
          return result;
        }
      }
    }

    return solarThisYear ?? DateTime(now.year, birthDate.month, birthDate.day);
  }
}
