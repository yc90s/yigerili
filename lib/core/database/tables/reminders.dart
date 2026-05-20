import 'package:drift/drift.dart';
import 'events.dart';

class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get eventId => integer().references(Events, #id)();
  IntColumn get minutesBefore => integer()();
  DateTimeColumn get notifyAt => dateTime()();
  BoolColumn get isNotified => boolean().withDefault(const Constant(false))();
}
