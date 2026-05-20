import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;

import '../../core/services/notification_service.dart';
import '../../core/utils/lunar_utils.dart';
import '../../providers/birthdays_provider.dart';
import '../../providers/categories_provider.dart';
import '../../providers/database_provider.dart';
import '../../widgets/common/lunar_date_picker.dart';

class BirthdayFormPage extends ConsumerStatefulWidget {
  final int? birthdayId;

  const BirthdayFormPage({super.key, this.birthdayId});

  @override
  ConsumerState<BirthdayFormPage> createState() => _BirthdayFormPageState();
}

class _BirthdayFormPageState extends ConsumerState<BirthdayFormPage> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  late DateTime _birthDate;
  bool _isLunar = false;
  int _reminderDays = 0;
  int? _categoryId;
  bool _isEditing = false;
  bool _loaded = false;

  static const List<int> reminderOptions = [0, 1, 7];
  static const Map<int, String> reminderLabels = {
    0: '当天提醒',
    1: '提前1天',
    7: '提前7天',
  };

  @override
  void initState() {
    super.initState();
    _birthDate = DateTime(2000, 1, 1);
    _isEditing = widget.birthdayId != null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadBirthday() async {
    if (!_isEditing || _loaded) return;
    final db = ref.read(databaseProvider);
    final birthday = await (db.select(db.birthdays)
          ..where((b) => b.id.equals(widget.birthdayId!)))
        .getSingleOrNull();
    if (birthday != null && mounted) {
      setState(() {
        _loaded = true;
        _nameController.text = birthday.name;
        _birthDate = birthday.birthDate;
        _isLunar = birthday.isLunar;
        _reminderDays = birthday.reminderDays;
        _categoryId = birthday.categoryId;
        _notesController.text = birthday.notes ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];

    if (_isEditing && !_loaded) {
      _loadBirthday();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? '编辑生日' : '添加生日'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Name
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: '姓名',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),

          // Birth date
          ListTile(
            leading: const Icon(Icons.cake),
            title: Text(
              '${_birthDate.year}-${_birthDate.month.toString().padLeft(2, '0')}-${_birthDate.day.toString().padLeft(2, '0')}',
            ),
            subtitle: Text(
              _isLunar
                  ? '农历 ${_getLunarDateDisplay()}'
                  : _getLunarDateDisplay(),
              style: TextStyle(
                fontSize: 12,
                color: _isLunar
                    ? Colors.orange
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickDate(context),
          ),

          // Lunar toggle
          SwitchListTile(
            title: const Text('农历生日'),
            subtitle: const Text('开启后，日期按农历计算，每年自动换算公历'),
            value: _isLunar,
            onChanged: (value) => setState(() => _isLunar = value),
          ),

          const Divider(),

          // Reminder days
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text('提醒时间'),
            trailing: DropdownButton<int>(
              value: _reminderDays,
              underline: const SizedBox.shrink(),
              items: reminderOptions
                  .map((days) => DropdownMenuItem(
                        value: days,
                        child: Text(reminderLabels[days]!),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _reminderDays = value);
              },
            ),
          ),

          const SizedBox(height: 8),

          // Category
          ListTile(
            leading: const Icon(Icons.label),
            title: const Text('分类'),
            trailing: DropdownButton<int?>(
              value: _categoryId,
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('无'),
                ),
                ...categories.map((c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name),
                    )),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
          ),

          const SizedBox(height: 16),

          // Notes
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: '备注',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  String _getLunarDateDisplay() {
    final lunarInfo = LunarUtils.solarToLunarInfo(_birthDate);
    final lunarMonth = lunarInfo['lunarMonthCN'] as String;
    final lunarDay = lunarInfo['lunarDayCN'] as String;
    final solarTerm = lunarInfo['solarTerm'] as String?;
    final festivals = lunarInfo['lunarFestivals'] as List<String>?;
    if (solarTerm != null && solarTerm.isNotEmpty) return solarTerm;
    if (festivals != null && festivals.isNotEmpty) return festivals.first;
    return '$lunarMonth$lunarDay';
  }

  Future<void> _pickDate(BuildContext context) async {
    final date = await LunarDatePicker.show(
      context,
      initialDate: _birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _birthDate = date);
    }
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入姓名')),
      );
      return;
    }

    final crud = ref.read(birthdayCrudProvider);
    int? birthdayId = widget.birthdayId;

    try {
      if (_isEditing && birthdayId != null) {
        final db = ref.read(databaseProvider);
        final existing = await (db.select(db.birthdays)
              ..where((b) => b.id.equals(birthdayId!)))
            .getSingleOrNull();
        if (existing != null) {
          await crud.updateBirthday(
            existing.copyWith(
              name: _nameController.text.trim(),
              birthDate: _birthDate,
              isLunar: _isLunar,
              reminderDays: _reminderDays,
              categoryId: Value(_categoryId),
              notes: Value(_notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim()),
            ),
          );
        }
      } else {
        birthdayId = await crud.createBirthday(
          name: _nameController.text.trim(),
          birthDate: _birthDate,
          isLunar: _isLunar,
          reminderDays: _reminderDays,
          categoryId: _categoryId,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('保存失败: $e')),
        );
      }
      return;
    }

    // Schedule notifications (non-blocking, don't prevent save)
    try {
      final nextBirthday = LunarUtils.getNextBirthday(_birthDate, _isLunar);
      final notificationService = NotificationService();
      await notificationService.scheduleBirthdayNotification(
        id: birthdayId,
        name: _nameController.text.trim(),
        birthdayDate: nextBirthday,
        reminderDays: _reminderDays,
      );
    } catch (_) {
      // Notification scheduling failure shouldn't block save
    }

    if (mounted) {
      context.pop();
    }
  }
}
