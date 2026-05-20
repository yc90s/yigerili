import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/database/app_database.dart';
import '../../core/utils/lunar_utils.dart';
import '../../providers/birthdays_provider.dart';
import '../../providers/categories_provider.dart';

class BirthdaysPage extends ConsumerWidget {
  const BirthdaysPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final birthdaysAsync = ref.watch(birthdaysProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('生日提醒'),
      ),
      body: birthdaysAsync.when(
        data: (birthdays) {
          if (birthdays.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cake_outlined,
                      size: 64,
                      color: colorScheme.onSurface.withOpacity(0.3)),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    '还没有生日提醒',
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '点击 + 添加第一个生日吧',
                    style: TextStyle(
                      color: colorScheme.onSurface.withOpacity(0.4),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort by days until next birthday
          final sorted = List<Birthday>.from(birthdays)..sort((a, b) {
            final daysA = daysUntilBirthday(a);
            final daysB = daysUntilBirthday(b);
            return daysA.compareTo(daysB);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: sorted.length,
            itemBuilder: (context, index) {
              return _BirthdayCard(birthday: sorted[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('错误: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/birthday/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _BirthdayCard extends ConsumerWidget {
  final Birthday birthday;

  const _BirthdayCard({required this.birthday});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = categoriesAsync.valueOrNull ?? [];

    final days = daysUntilBirthday(birthday);
    final age = calculateAge(birthday);
    final nextDate = getNextBirthdayDate(birthday);

    Color categoryColor = colorScheme.primary;
    for (final cat in categories) {
      if (cat.id == birthday.categoryId) {
        categoryColor = Color(cat.color);
        break;
      }
    }

    String daysText;
    if (days == 0) {
      daysText = '今天';
    } else if (days == 1) {
      daysText = '明天';
    } else {
      daysText = '$days天后';
    }

    String dateDisplay;
    if (birthday.isLunar) {
      final lunarInfo = LunarUtils.solarToLunarInfo(birthday.birthDate);
      dateDisplay =
          '${lunarInfo['lunarMonthCN']}${lunarInfo['lunarDayCN']}（农历）';
    } else {
      dateDisplay =
          '${birthday.birthDate.month}月${birthday.birthDate.day}日';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Slidable(
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => context.push('/birthday/${birthday.id}'),
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
              icon: Icons.edit,
              label: '编辑',
            ),
            SlidableAction(
              onPressed: (_) async {
                final crud = ref.read(birthdayCrudProvider);
                await crud.deleteBirthday(birthday.id);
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
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: colorScheme.outlineVariant.withOpacity(0.5),
            ),
          ),
          child: InkWell(
            onTap: () => context.push('/birthday/${birthday.id}'),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  // Birthday cake icon
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: categoryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.cake,
                      color: categoryColor,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              birthday.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            if (birthday.isLunar) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '农历',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.orange,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$dateDisplay · ${age + 1}岁',
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Days until
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        daysText,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: days <= 7
                              ? colorScheme.primary
                              : colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                      Text(
                        '${nextDate.month}/${nextDate.day}',
                        style: TextStyle(
                          fontSize: 11,
                          color: colorScheme.onSurface.withOpacity(0.4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
