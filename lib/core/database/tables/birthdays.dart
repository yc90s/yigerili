import 'package:drift/drift.dart';
import 'categories.dart';

class Birthdays extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  DateTimeColumn get birthDate => dateTime()();
  BoolColumn get isLunar => boolean().withDefault(const Constant(false))();
  IntColumn get reminderDays => integer().withDefault(const Constant(0))();
  IntColumn get categoryId => integer().nullable().references(Categories, #id)();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
