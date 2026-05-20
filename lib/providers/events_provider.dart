import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../core/database/app_database.dart';
import 'database_provider.dart';

// Events by date
final eventsByDateProvider = StreamProvider.family<List<Event>, DateTime>((
  ref,
  date,
) {
  final db = ref.watch(databaseProvider);
  final start = DateTime(date.year, date.month, date.day);
  final end = start.add(const Duration(days: 1));
  return (db.select(db.events)
        ..where((e) =>
            e.startDate.isBiggerOrEqualValue(start) &
            e.startDate.isSmallerThanValue(end)))
      .watch();
});

// Events by month (for indicators)
final eventsByMonthProvider = StreamProvider.family<List<Event>, DateTime>((
  ref,
  month,
) {
  final db = ref.watch(databaseProvider);
  final start = DateTime(month.year, month.month, 1);
  final end = DateTime(month.year, month.month + 1, 1);
  return (db.select(db.events)
        ..where((e) =>
            e.startDate.isBiggerOrEqualValue(start) &
            e.startDate.isSmallerThanValue(end)))
      .watch();
});

// All events for a date range (used by week view)
final eventsByDateRangeProvider =
    StreamProvider.family<List<Event>, ({DateTime start, DateTime end})>((
  ref,
  range,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.events)
        ..where((e) =>
            e.startDate.isBiggerOrEqualValue(range.start) &
            e.startDate.isSmallerThanValue(range.end)))
      .watch();
});

// Event CRUD
final eventCrudProvider = Provider<EventCrud>((ref) {
  final db = ref.watch(databaseProvider);
  return EventCrud(db);
});

class EventCrud {
  final AppDatabase _db;

  EventCrud(this._db);

  Future<int> createEvent({
    required String title,
    String? description,
    required DateTime startDate,
    DateTime? endDate,
    bool isAllDay = false,
    int? categoryId,
  }) {
    return _db.into(_db.events).insert(
          EventsCompanion.insert(
            title: title,
            startDate: startDate,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            description: Value(description),
            endDate: Value(endDate),
            isAllDay: Value(isAllDay),
            categoryId: Value(categoryId),
          ),
        );
  }

  Future<bool> updateEvent(Event event) {
    return _db.update(_db.events).replace(
          EventsCompanion(
            id: Value(event.id),
            title: Value(event.title),
            description: Value(event.description),
            startDate: Value(event.startDate),
            endDate: Value(event.endDate),
            isAllDay: Value(event.isAllDay),
            categoryId: Value(event.categoryId),
            recurrenceRule: Value(event.recurrenceRule),
            createdAt: Value(event.createdAt),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<bool> updateEventWithId(
    int id, {
    required String title,
    String? description,
    required DateTime startDate,
    DateTime? endDate,
    bool isAllDay = false,
    int? categoryId,
  }) async {
    final existing = await (_db.select(_db.events)
          ..where((e) => e.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) return false;

    return _db.update(_db.events).replace(
          EventsCompanion(
            id: Value(id),
            title: Value(title),
            description: Value(description),
            startDate: Value(startDate),
            endDate: Value(endDate),
            isAllDay: Value(isAllDay),
            categoryId: Value(categoryId),
            recurrenceRule: Value(existing.recurrenceRule),
            createdAt: Value(existing.createdAt),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<int> deleteEvent(int id) {
    return (_db.delete(_db.events)..where((e) => e.id.equals(id))).go();
  }
}
