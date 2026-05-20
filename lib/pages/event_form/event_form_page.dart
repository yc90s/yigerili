import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/events_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/database_provider.dart';
import '../../widgets/events/event_form_fields.dart';

class EventFormPage extends ConsumerStatefulWidget {
  final int? eventId;
  final DateTime? initialDate;

  const EventFormPage({super.key, this.eventId, this.initialDate});

  @override
  ConsumerState<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends ConsumerState<EventFormPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late DateTime _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  bool _isAllDay = false;
  int? _categoryId;
  bool _isEditing = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _isEditing = widget.eventId != null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadEvent() async {
    if (!_isEditing || _loaded) return;
    final db = ref.read(databaseProvider);
    final event = await (db.select(db.events)
          ..where((e) => e.id.equals(widget.eventId!)))
        .getSingleOrNull();
    if (event != null && mounted) {
      setState(() {
        _loaded = true;
        _titleController.text = event.title;
        _descriptionController.text = event.description ?? '';
        _selectedDate = event.startDate;
        _isAllDay = event.isAllDay;
        _categoryId = event.categoryId;
        if (!_isAllDay) {
          _startTime = TimeOfDay.fromDateTime(event.startDate);
          if (event.endDate != null) {
            _endTime = TimeOfDay.fromDateTime(event.endDate!);
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];
    final categoryEntries = categories
        .map((c) => MapEntry<int, String>(c.id, c.name))
        .toList();

    if (_isEditing && !_loaded) {
      _loadEvent();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑日程' : '新建日程'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: EventFormFields(
        titleController: _titleController,
        descriptionController: _descriptionController,
        selectedDate: _selectedDate,
        startTime: _startTime,
        endTime: _endTime,
        isAllDay: _isAllDay,
        categoryId: _categoryId,
        categories: categoryEntries,
        onDateChanged: (date) => setState(() => _selectedDate = date),
        onStartTimeChanged: (time) => setState(() => _startTime = time),
        onEndTimeChanged: (time) => setState(() => _endTime = time),
        onAllDayChanged: (value) => setState(() => _isAllDay = value),
        onCategoryChanged: (value) => setState(() => _categoryId = value),
      ),
    );
  }

  Future<void> _save() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入标题')),
      );
      return;
    }

    final crud = ref.read(eventCrudProvider);

    DateTime startDate = _selectedDate;
    DateTime? endDate;

    if (!_isAllDay && _startTime != null) {
      startDate = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _startTime!.hour,
        _startTime!.minute,
      );
      if (_endTime != null) {
        endDate = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _endTime!.hour,
          _endTime!.minute,
        );
      }
    } else if (_isAllDay) {
      startDate = DateTime(
          _selectedDate.year, _selectedDate.month, _selectedDate.day);
      endDate = DateTime(
          _selectedDate.year, _selectedDate.month, _selectedDate.day, 23, 59);
    }

    if (_isEditing && widget.eventId != null) {
      await crud.updateEventWithId(
        widget.eventId!,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        startDate: startDate,
        endDate: endDate,
        isAllDay: _isAllDay,
        categoryId: _categoryId,
      );
    } else {
      await crud.createEvent(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        startDate: startDate,
        endDate: endDate,
        isAllDay: _isAllDay,
        categoryId: _categoryId,
      );
    }

    if (mounted) {
      context.pop();
    }
  }
}
