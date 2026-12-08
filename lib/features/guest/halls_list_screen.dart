import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/event_store_provider.dart';
import '../../data/models/hall.dart';
import '../../data/providers.dart';
import 'guest_state_widgets.dart';

class HallsListScreen extends ConsumerWidget {
  const HallsListScreen({required this.subRegionId, super.key});

  final String subRegionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('الدواوين')),
    body: ref
        .watch(hallsInSubRegionProvider(subRegionId))
        .when(
          loading: () => const GuestLoadingView(),
          error: (error, stackTrace) => const GuestErrorView(),
          data: (halls) {
            if (halls.isEmpty) {
              return const GuestEmptyView(
                message: 'لا توجد دواوين في هذه المنطقة حاليًا.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: halls.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _HallCard(hall: halls[index]),
            );
          },
        ),
  );
}

class _HallCard extends ConsumerWidget {
  const _HallCard({required this.hall});

  final Hall hall;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DiwanCard(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('/guest/halls/${hall.id}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hall.nameAr,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.shmaghBlack,
              ),
            ),
            const SizedBox(height: 10),
            Text('المساحة: ${arabicDigits(hall.sizeSqm)} م²'),
            const SizedBox(height: 4),
            Text('السعة: ${arabicDigits(hall.capacity)} شخص'),
            const SizedBox(height: 12),
            _ActiveEventBadge(hallId: hall.id),
          ],
        ),
      ),
    ),
  );
}

class _ActiveEventBadge extends ConsumerWidget {
  const _ActiveEventBadge({required this.hallId});

  final String hallId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(activeEventsForHallProvider(hallId));
    final isLoaded = ref.watch(eventStoreLoadedProvider);
    final hasError = ref.watch(eventStoreFailedProvider);
    if (!isLoaded) return const Text('جار تحميل الفعاليات...');
    if (hasError) return const Text('تعذّر تحميل الفعاليات.');
    if (events.isEmpty) return const SizedBox.shrink();

    final event = events.first;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
        Text('ينتهي خلال ${remainingTimeAr(event.endAt)}'),
      ],
    );
  }
}
