import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../core/database/app_database.dart';
import 'database_provider.dart';
import '../core/utils/lunar_utils.dart';

final birthdaysProvider = StreamProvider<List<Birthday>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.birthdays)
        ..orderBy([(t) => OrderingTerm.asc(t.birthDate)]))
      .watch();
});

final birthdayCrudProvider = Provider<BirthdayCrud>((ref) {
  final db = ref.watch(databaseProvider);
  return BirthdayCrud(db);
});

class BirthdayCrud {
  final AppDatabase _db;

  BirthdayCrud(this._db);

  Future<int> createBirthday({
    required String name,
    required DateTime birthDate,
    bool isLunar = false,
    int reminderDays = 0,
    int? categoryId,
    String? notes,
  }) {
    return _db.into(_db.birthdays).insert(
          BirthdaysCompanion.insert(
            name: name,
            birthDate: birthDate,
            isLunar: Value(isLunar),
            reminderDays: Value(reminderDays),
            categoryId: Value(categoryId),
            notes: Value(notes),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<bool> updateBirthday(Birthday birthday) {
    return _db.update(_db.birthdays).replace(
          BirthdaysCompanion(
            id: Value(birthday.id),
            name: Value(birthday.name),
            birthDate: Value(birthday.birthDate),
            isLunar: Value(birthday.isLunar),
            reminderDays: Value(birthday.reminderDays),
            categoryId: Value(birthday.categoryId),
            notes: Value(birthday.notes),
            createdAt: Value(birthday.createdAt),
          ),
        );
  }

  Future<int> deleteBirthday(int id) {
    return (_db.delete(_db.birthdays)..where((b) => b.id.equals(id))).go();
  }
}

/// Helper to get the next birthday date for a given Birthday record
DateTime getNextBirthdayDate(Birthday birthday) {
  return LunarUtils.getNextBirthday(birthday.birthDate, birthday.isLunar);
}

/// Calculate age based on birth date
int calculateAge(Birthday birthday) {
  final now = DateTime.now();
  final nextBirthday = getNextBirthdayDate(birthday);
  // For lunar birthdays, we need the original birth year
  int birthYear = birthday.birthDate.year;
  return now.year - birthYear - (nextBirthday.isAfter(now) ? 1 : 0);
}

/// Days until next birthday
int daysUntilBirthday(Birthday birthday) {
  final now = DateTime.now();
  final next = getNextBirthdayDate(birthday);
  final today = DateTime(now.year, now.month, now.day);
  final nextDay = DateTime(next.year, next.month, next.day);
  return nextDay.difference(today).inDays;
}
