import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/event_store_provider.dart';
import '../../data/models/event.dart';
import '../../data/models/hall.dart';
import '../../data/providers.dart';
import 'guest_state_widgets.dart';

class GuestHomeScreen extends ConsumerWidget {
  const GuestHomeScreen({
    required this.governorateId,
    required this.subRegionId,
    super.key,
  });

  final String governorateId;
  final String subRegionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hallsAsync = ref.watch(hallsInSubRegionProvider(subRegionId));
    final events = ref.watch(eventStoreProvider);
    final eventsLoaded = ref.watch(eventStoreLoadedProvider);
    final eventsFailed = ref.watch(eventStoreFailedProvider);
    final subRegionsAsync = ref.watch(subRegionsProvider(governorateId));
    final regionName = subRegionsAsync.maybeWhen(
      data: (regions) {
        for (final region in regions) {
          if (region.id == subRegionId) return region.nameAr;
        }
        return 'منطقتك';
      },
      orElse: () => 'منطقتك',
    );

    return Scaffold(
      appBar: AppBar(
        title: const SizedBox.shrink(),
        leadingWidth: 150,
        leading: TextButton.icon(
          onPressed: () => context.go('/?welcome=1'),
          style: TextButton.styleFrom(foregroundColor: AppColors.shmaghWhite),
          icon: const Icon(Icons.logout),
          label: const Text('تسجيل الخروج', maxLines: 1),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/guest'),
            style: TextButton.styleFrom(foregroundColor: AppColors.shmaghWhite),
            icon: const Icon(Icons.location_on_outlined),
            label: const Text('تغيير المنطقة'),
          ),
        ],
      ),
      body: hallsAsync.when(
        loading: () => const GuestLoadingView(),
        error: (error, stackTrace) => const GuestErrorView(),
        data: (halls) {
          if (!eventsLoaded) return const GuestLoadingView();
          if (eventsFailed) return const GuestErrorView();

          final hallsById = {for (final hall in halls) hall.id: hall};
          final now = DateTime.now();
          final sixHoursFromNow = now.add(const Duration(hours: 6));
          final visibleEvents =
              events
                  .where((event) => hallsById.containsKey(event.hallId))
                  .where(
                    (event) => _isVisibleToGuest(event, now, sixHoursFromNow),
                  )
                  .toList()
                ..sort((first, second) {
                  final firstIsOngoing = _isOngoing(first, now);
                  final secondIsOngoing = _isOngoing(second, now);
                  if (firstIsOngoing != secondIsOngoing) {
                    return firstIsOngoing ? -1 : 1;
                  }
                  return first.startAt.compareTo(second.startAt);
                });

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'الفعاليات القائمة والقريبة خلال الساعات الست القادمة',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (visibleEvents.isEmpty)
                const DiwanCard(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'لا توجد مناسبات قائمة أو قريبة في منطقتك حاليًا.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                for (final event in visibleEvents)
                  _GuestEventCard(
                    event: event,
                    hall: hallsById[event.hallId]!,
                    isOngoing: _isOngoing(event, now),
                  ),
              const SizedBox(height: 24),
              Text(
                'استكشف دواوين منطقتك',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (halls.isEmpty)
                const GuestEmptyView(
                  message: 'لا توجد دواوين في منطقتك حاليًا.',
                )
              else
                DiwanCard(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.sandBeige,
                      child: Icon(
                        Icons.meeting_room_outlined,
                        color: AppColors.shmaghRed,
                      ),
                    ),
                    title: Text(
                      'عرض جميع الدواوين (${arabicDigits(halls.length)})',
                    ),
                    subtitle: const Text(
                      'تصفّح التفاصيل والموقع وبيانات التواصل',
                    ),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => context.push(
                      '/guest/regions/$governorateId/$subRegionId',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => context.push(
                      '/guest/services/$governorateId/$subRegionId',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.handyman_outlined, size: 20),
                    label: Text(
                      'اطلب خدمة في $regionName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => context.push(
                      '/guest/regions/$governorateId/$subRegionId',
                    ),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.explore_outlined, size: 20),
                    label: const Text(
                      'استكشاف الدواوين',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestEventCard extends StatelessWidget {
  const _GuestEventCard({
    required this.event,
    required this.hall,
    required this.isOngoing,
  });

  final DiwanEvent event;
  final Hall hall;
  final bool isOngoing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DiwanCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    hall.nameAr,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: eventColor(event.type),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    event.type.labelAr,
                    style: const TextStyle(
                      color: AppColors.shmaghWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              isOngoing
                  ? 'نشطة الآن'
                  : 'تبدأ خلال ${remainingTimeAr(event.startAt)}',
            ),
            const SizedBox(height: 4),
            Text('تبدأ: ${formatDateTimeAr(context, event.startAt)}'),
            Text('تنتهي: ${formatDateTimeAr(context, event.endAt)}'),
            if (event.notes != null && event.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(event.notes!),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => context.push('/guest/halls/${hall.id}'),
              icon: const Icon(Icons.info_outline),
              label: const Text('تفاصيل الديوان'),
            ),
          ],
        ),
      ),
    ),
  );
}

bool _isOngoing(DiwanEvent event, DateTime now) =>
    event.isActive && !event.startAt.isAfter(now) && event.endAt.isAfter(now);

bool _isVisibleToGuest(
  DiwanEvent event,
  DateTime now,
  DateTime sixHoursFromNow,
) {
  if (event.endAt.isBefore(now)) return false;
  if (_isOngoing(event, now)) return true;
  return event.startAt.isAfter(now) && !event.startAt.isAfter(sixHoursFromNow);
}
