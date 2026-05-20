import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/birthdays.dart';
import 'tables/categories.dart';
import 'tables/events.dart';
import 'tables/reminders.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Categories, Events, Reminders, Birthdays])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(birthdays);
          }
        },
      );

  Future<void> _seedDefaultCategories() async {
    await into(categories).insert(
      CategoriesCompanion.insert(
        name: '工作',
        color: 0xFF4285F4,
        icon: Value('work'),
        createdAt: DateTime.now(),
      ),
    );
    await into(categories).insert(
      CategoriesCompanion.insert(
        name: '生活',
        color: 0xFF34A853,
        icon: Value('home'),
        createdAt: DateTime.now(),
      ),
    );
    await into(categories).insert(
      CategoriesCompanion.insert(
        name: '学习',
        color: 0xFFFBBC05,
        icon: Value('school'),
        createdAt: DateTime.now(),
      ),
    );
    await into(categories).insert(
      CategoriesCompanion.insert(
        name: '健康',
        color: 0xFFEA4335,
        icon: Value('fitness_center'),
        createdAt: DateTime.now(),
      ),
    );
    await into(categories).insert(
      CategoriesCompanion.insert(
        name: '社交',
        color: 0xFF9C27B0,
        icon: Value('people'),
        createdAt: DateTime.now(),
      ),
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'calendar_tool.db'));
    return NativeDatabase.createInBackground(file);
  });
}
