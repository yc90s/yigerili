import 'package:flutter/material.dart';
import '../../core/utils/lunar_utils.dart';

/// A custom date picker dialog that shows both solar and lunar dates.
class LunarDatePicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const LunarDatePicker({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  /// Show the lunar date picker as a bottom sheet
  static Future<DateTime?> show(
    BuildContext context, {
    required DateTime initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    return showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => LunarDatePicker(
        initialDate: initialDate,
        firstDate: firstDate ?? DateTime(1900),
        lastDate: lastDate ?? DateTime.now(),
      ),
    );
  }

  @override
  State<LunarDatePicker> createState() => _LunarDatePickerState();
}

class _LunarDatePickerState extends State<LunarDatePicker> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  final PageController _pageController = PageController(initialPage: 1200);
  bool _yearPickerMode = false;
  final ScrollController _yearScrollController = ScrollController();

  static const int _initialPage = 1200;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    _focusedMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _yearScrollController.dispose();
    super.dispose();
  }

  DateTime _getMonthFromIndex(int index) {
    final now = DateTime.now();
    return DateTime(now.year, now.month + (index - _initialPage), 1);
  }

  int _getMonthIndex(DateTime month) {
    final now = DateTime.now();
    return _initialPage + (month.year - now.year) * 12 + (month.month - now.month);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _yearPickerMode = !_yearPickerMode);
                    if (_yearPickerMode) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _scrollToSelectedYear();
                      });
                    }
                  },
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _yearPickerMode
                              ? '选择年份'
                              : '${_focusedMonth.year}年${_focusedMonth.month}月',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Icon(
                          _yearPickerMode ? Icons.expand_less : Icons.expand_more,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, _selectedDate);
                },
                child: const Text('确定'),
              ),
            ],
          ),
        ),

        // Year picker or Calendar grid
        if (_yearPickerMode)
          _buildYearPicker(colorScheme)
        else ...[
          // Month navigation
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    final prev = DateTime(_focusedMonth.year, _focusedMonth.month - 1);
                    setState(() => _focusedMonth = prev);
                    _pageController.animateToPage(
                      _getMonthIndex(prev),
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final now = DateTime.now();
                    setState(() {
                      _focusedMonth = DateTime(now.year, now.month);
                      _selectedDate = now;
                    });
                    _pageController.animateToPage(
                      _getMonthIndex(DateTime(now.year, now.month)),
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: const Text('今天'),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    final next = DateTime(_focusedMonth.year, _focusedMonth.month + 1);
                    setState(() => _focusedMonth = next);
                    _pageController.animateToPage(
                      _getMonthIndex(next),
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                    );
                  },
                ),
              ],
            ),
          ),

          // Weekday headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['日', '一', '二', '三', '四', '五', '六']
                  .map((d) => Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: colorScheme.onSurface.withOpacity(0.5),
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 4),

          // Calendar grid
          SizedBox(
            height: 340,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _focusedMonth = _getMonthFromIndex(index));
              },
              itemBuilder: (context, pageIndex) {
                final month = _getMonthFromIndex(pageIndex);
                return _buildMonthGrid(month, colorScheme);
              },
            ),
          ),
        ],

        const SizedBox(height: 16),
      ],
    );
  }

  void _scrollToSelectedYear() {
    final selectedYear = _focusedMonth.year;
    final firstYear = widget.firstDate.year;
    final rowHeight = 56.0;
    final targetOffset = (selectedYear - firstYear) * rowHeight;
    final maxScroll = _yearScrollController.position.maxScrollExtent;
    _yearScrollController.jumpTo(targetOffset.clamp(0.0, maxScroll));
  }

  Widget _buildYearPicker(ColorScheme colorScheme) {
    final firstYear = widget.firstDate.year;
    final lastYear = widget.lastDate.year;
    final selectedYear = _focusedMonth.year;
    final today = DateTime.now();

    return SizedBox(
      height: 280,
      child: ListView.builder(
        controller: _yearScrollController,
        itemExtent: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: lastYear - firstYear + 1,
        itemBuilder: (context, index) {
          final year = firstYear + index;
          final isCurrentYear = year == today.year;
          final isSelected = year == selectedYear;

          return InkWell(
            onTap: () {
              setState(() {
                _focusedMonth = DateTime(year, _focusedMonth.month);
                _yearPickerMode = false;
              });
              _pageController.jumpToPage(_getMonthIndex(_focusedMonth));
            },
            borderRadius: BorderRadius.circular(8),
            child: Center(
              child: Text(
                '$year',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? colorScheme.primary
                      : isCurrentYear
                          ? colorScheme.primary.withOpacity(0.7)
                          : colorScheme.onSurface,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthGrid(DateTime month, ColorScheme colorScheme) {
    final firstDay = DateTime(month.year, month.month, 1);
    final startWeekday = firstDay.weekday % 7;
    final gridStart = firstDay.subtract(Duration(days: startWeekday));
    final today = DateTime.now();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 7,
          childAspectRatio: 0.82,
        ),
        itemCount: 42,
        itemBuilder: (context, index) {
          final date = gridStart.add(Duration(days: index));
          final isCurrentMonth = date.month == month.month;
          final isToday = date.year == today.year &&
              date.month == today.month &&
              date.day == today.day;
          final isSelected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;

          // Non-current month: show empty cell
          if (!isCurrentMonth) {
            return const SizedBox.shrink();
          }

          // Get lunar info
          final lunarInfo = LunarUtils.solarToLunarInfo(date);
          final lunarDisplay = LunarUtils.getLunarDisplayText(
            solarTerm: lunarInfo['solarTerm'] as String?,
            lunarFestivals: lunarInfo['lunarFestivals'] as List<String>?,
            lunarDay: lunarInfo['lunarDay'] as int?,
            lunarMonthCN: lunarInfo['lunarMonthCN'] as String?,
            lunarDayCN: lunarInfo['lunarDayCN'] as String?,
          );
          final isSolarTerm =
              (lunarInfo['solarTerm'] as String?)?.isNotEmpty ?? false;

          Color dayColor;
          if (isSelected) {
            dayColor = colorScheme.onPrimary;
          } else if (isToday) {
            dayColor = colorScheme.primary;
          } else {
            dayColor = colorScheme.onSurface;
          }

          Color lunarColor;
          if (isSolarTerm) {
            lunarColor = const Color(0xFFE65100);
          } else {
            lunarColor = colorScheme.onSurface.withOpacity(0.5);
          }

          return GestureDetector(
            onTap: () {
              setState(() => _selectedDate = date);
            },
            child: Container(
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : isToday
                        ? colorScheme.primary.withOpacity(0.1)
                        : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: dayColor,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    lunarDisplay,
                    style: TextStyle(
                      fontSize: 8,
                      color: lunarColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
