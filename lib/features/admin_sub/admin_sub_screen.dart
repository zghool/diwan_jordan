import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/event_store_provider.dart';
import '../../data/models/app_user.dart';
import '../../data/models/event.dart';
import '../../data/providers.dart';

class SubAdminHomeScreen extends ConsumerWidget {
  const SubAdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user?.role != UserRole.subAdmin || user?.hallId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('إدارة الديوان')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('يرجى تسجيل الدخول للمتابعة'),
          ),
        ),
      );
    }

    final hallId = user!.hallId!;
    final events = ref.watch(eventStoreProvider);
    final eventStoreLoaded = ref.watch(eventStoreLoadedProvider);
    final eventStoreFailed = ref.watch(eventStoreFailedProvider);
    final activeEvents = events
        .where((event) => event.hallId == hallId && event.isActive)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الديوان'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (!context.mounted) return;
              ref.read(currentUserProvider.notifier).state = null;
              context.go('/');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ref
          .watch(hallByIdProvider(hallId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) =>
                const Center(child: Text('تعذّر تحميل بيانات الديوان.')),
            data: (hall) {
              if (hall == null) {
                return const Center(child: Text('لم يتم العثور على الديوان.'));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  DiwanCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hall.nameAr,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(hall.address),
                          const SizedBox(height: 6),
                          Text('المساحة: ${hall.sizeSqm} م²'),
                          Text('السعة: ${hall.capacity} شخص'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!eventStoreLoaded)
                    const DiwanCard(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: Text('جار تحميل المناسبات...')),
                      ),
                    )
                  else if (eventStoreFailed)
                    const DiwanCard(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('تعذّر تحميل المناسبات.'),
                      ),
                    )
                  else if (activeEvents.isEmpty)
                    const DiwanCard(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('لا توجد مناسبة نشطة حاليًا.'),
                      ),
                    )
                  else
                    for (final event in activeEvents)
                      _ActiveEventCard(event: event),
                ],
              );
            },
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: eventStoreLoaded && !eventStoreFailed && activeEvents.isEmpty
            ? () => context.push('/admin/sub/create-event')
            : null,
        backgroundColor: AppColors.shmaghRed,
        foregroundColor: AppColors.shmaghWhite,
        icon: const Icon(Icons.add),
        label: const Text('إضافة مناسبة'),
      ),
    );
  }
}

class _ActiveEventCard extends ConsumerWidget {
  const _ActiveEventCard({required this.event});

  final DiwanEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DiwanCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.type.labelAr,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Icon(Icons.circle, size: 10, color: AppColors.oliveGreen),
              const SizedBox(width: 6),
              const Text('نشطة'),
            ],
          ),
          const SizedBox(height: 10),
          Text('تبدأ: ${_formatDateTime(context, event.startAt)}'),
          Text('تنتهي: ${_formatDateTime(context, event.endAt)}'),
          if (event.notes != null && event.notes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(event.notes!),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              onPressed: () async {
                try {
                  await ref
                      .read(eventStoreProvider.notifier)
                      .finishEvent(event.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إنهاء المناسبة')),
                  );
                } catch (_) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تعذّر إنهاء المناسبة.')),
                  );
                }
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('إنهاء المناسبة'),
            ),
          ),
        ],
      ),
    ),
  );
}

String _formatDateTime(BuildContext context, DateTime dateTime) {
  final localDateTime = dateTime.toLocal();
  final localizations = MaterialLocalizations.of(context);
  final time = localizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(localDateTime),
  );
  return '${localizations.formatFullDate(localDateTime)}، $time';
}
