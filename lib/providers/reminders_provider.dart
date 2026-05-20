import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/app_database.dart';
import 'database_provider.dart';

final remindersByEventProvider =
    StreamProvider.family<List<Reminder>, int>((ref, eventId) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.reminders)..where((r) => r.eventId.equals(eventId)))
      .watch();
});

final reminderCrudProvider = Provider<ReminderCrud>((ref) {
  final db = ref.watch(databaseProvider);
  return ReminderCrud(db);
});

class ReminderCrud {
  final AppDatabase _db;

  ReminderCrud(this._db);

  Future<int> createReminder({
    required int eventId,
    required int minutesBefore,
    required DateTime notifyAt,
  }) {
    return _db.into(_db.reminders).insert(
          RemindersCompanion.insert(
            eventId: eventId,
            minutesBefore: minutesBefore,
            notifyAt: notifyAt,
          ),
        );
  }

  Future<int> deleteReminder(int id) {
    return (_db.delete(_db.reminders)..where((r) => r.id.equals(id))).go();
  }

  Future<void> deleteRemindersByEvent(int eventId) {
    return (_db.delete(_db.reminders)..where((r) => r.eventId.equals(eventId)))
        .go();
  }
}
