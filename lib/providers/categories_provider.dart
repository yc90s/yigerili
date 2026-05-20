import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../core/database/app_database.dart';
import 'database_provider.dart';

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.categories)
        ..orderBy([(t) => OrderingTerm.asc(t.id)]))
      .watch();
});

final categoryCrudProvider = Provider<CategoryCrud>((ref) {
  final db = ref.watch(databaseProvider);
  return CategoryCrud(db);
});

class CategoryCrud {
  final AppDatabase _db;

  CategoryCrud(this._db);

  Future<int> createCategory({
    required String name,
    required int color,
    String? icon,
  }) {
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            name: name,
            color: color,
            icon: Value(icon),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<bool> updateCategory(Category category) {
    return _db.update(_db.categories).replace(
          CategoriesCompanion(
            id: Value(category.id),
            name: Value(category.name),
            color: Value(category.color),
            icon: Value(category.icon),
            createdAt: Value(category.createdAt),
          ),
        );
  }

  Future<int> deleteCategory(int id) {
    return (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
  }
}
