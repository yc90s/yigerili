import 'package:flutter/material.dart';

class EventFormFields extends StatelessWidget {
  final TextEditingController titleController;
  final TextEditingController descriptionController;
  final DateTime selectedDate;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final bool isAllDay;
  final int? categoryId;
  final List<MapEntry<int, String>> categories;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<TimeOfDay?> onStartTimeChanged;
  final ValueChanged<TimeOfDay?> onEndTimeChanged;
  final ValueChanged<bool> onAllDayChanged;
  final ValueChanged<int?> onCategoryChanged;

  const EventFormFields({
    super.key,
    required this.titleController,
    required this.descriptionController,
    required this.selectedDate,
    this.startTime,
    this.endTime,
    required this.isAllDay,
    this.categoryId,
    required this.categories,
    required this.onDateChanged,
    required this.onStartTimeChanged,
    required this.onEndTimeChanged,
    required this.onAllDayChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Title
        TextField(
          controller: titleController,
          decoration: const InputDecoration(
            labelText: '标题',
            border: OutlineInputBorder(),
          ),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),

        // Date
        ListTile(
          leading: const Icon(Icons.calendar_today),
          title: Text(
            '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
          ),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (date != null) onDateChanged(date);
          },
        ),

        // All day toggle
        SwitchListTile(
          title: const Text('全天'),
          value: isAllDay,
          onChanged: onAllDayChanged,
        ),

        // Start time
        if (!isAllDay)
          ListTile(
            leading: const Icon(Icons.access_time),
            title: Text(startTime != null
                ? '${startTime!.hour.toString().padLeft(2, '0')}:${startTime!.minute.toString().padLeft(2, '0')}'
                : '选择开始时间'),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: startTime ?? TimeOfDay.now(),
              );
              if (time != null) onStartTimeChanged(time);
            },
          ),

        // End time
        if (!isAllDay && startTime != null)
          ListTile(
            leading: const Icon(Icons.access_time_filled),
            title: Text(endTime != null
                ? '${endTime!.hour.toString().padLeft(2, '0')}:${endTime!.minute.toString().padLeft(2, '0')}'
                : '选择结束时间'),
            onTap: () async {
              final time = await showTimePicker(
                context: context,
                initialTime: endTime ?? startTime!,
              );
              if (time != null) onEndTimeChanged(time);
            },
          ),

        // Category
        ListTile(
          leading: const Icon(Icons.label),
          title: const Text('分类'),
          trailing: DropdownButton<int?>(
            value: categoryId,
            underline: const SizedBox.shrink(),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('无'),
              ),
              ...categories.map((entry) => DropdownMenuItem<int?>(
                    value: entry.key,
                    child: Text(entry.value),
                  )),
            ],
            onChanged: (value) => onCategoryChanged(value),
          ),
        ),

        const SizedBox(height: 16),

        // Description
        TextField(
          controller: descriptionController,
          decoration: const InputDecoration(
            labelText: '备注',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
      ],
    );
  }
}
