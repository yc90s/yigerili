import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_typography.dart';
import '../../core/database/app_database.dart';
import '../../providers/events_provider.dart';
import '../../providers/categories_provider.dart';

class EventCard extends ConsumerWidget {
  final Event event;

  const EventCard({super.key, required this.event});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final colorScheme = Theme.of(context).colorScheme;

    // Find category color
    Color categoryColor = colorScheme.primary;
    String categoryName = '';
    final categories = categoriesAsync.valueOrNull ?? [];
    for (final cat in categories) {
      if (cat.id == event.categoryId) {
        categoryColor = Color(cat.color);
        categoryName = cat.name;
        break;
      }
    }

    String timeStr = '';
    if (event.isAllDay) {
      timeStr = '全天';
    } else {
      timeStr =
          '${event.startDate.hour.toString().padLeft(2, '0')}:${event.startDate.minute.toString().padLeft(2, '0')}';
      if (event.endDate != null) {
        timeStr +=
            ' - ${event.endDate!.hour.toString().padLeft(2, '0')}:${event.endDate!.minute.toString().padLeft(2, '0')}';
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) {
                context.push('/event/${event.id}');
              },
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              icon: Icons.edit,
              label: '编辑',
            ),
            SlidableAction(
              onPressed: (_) async {
                final crud = ref.read(eventCrudProvider);
                await crud.deleteEvent(event.id);
              },
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
              icon: Icons.delete,
              label: '删除',
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(
              color: colorScheme.outlineVariant.withOpacity(0.5),
            ),
          ),
          child: InkWell(
            onTap: () {
              context.push('/event/${event.id}');
            },
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                // Category color bar
                Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Time
                SizedBox(
                  width: 60,
                  child: Text(
                    timeStr,
                    style: AppTypography.eventTime.copyWith(
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                // Title and category
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        style: AppTypography.eventTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (categoryName.isNotEmpty)
                        Text(
                          categoryName,
                          style: TextStyle(
                            fontSize: 11,
                            color: categoryColor,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
