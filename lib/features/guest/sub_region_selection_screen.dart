import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/diwan_card.dart';
import '../../data/models/guest_region_selection.dart';
import '../../data/providers.dart';
import 'guest_state_widgets.dart';

class SubRegionSelectionScreen extends ConsumerWidget {
  const SubRegionSelectionScreen({required this.governorateId, super.key});

  final String governorateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('اختر المنطقة')),
    body: ref
        .watch(subRegionsProvider(governorateId))
        .when(
          loading: () => const GuestLoadingView(),
          error: (error, stackTrace) => const GuestErrorView(),
          data: (regions) {
            if (regions.isEmpty) {
              return const GuestEmptyView(
                message: 'لا توجد مناطق في هذه المحافظة.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: regions.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final region = regions[index];
                return DiwanCard(
                  child: ListTile(
                    title: Text(region.nameAr),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () async {
                      try {
                        await ref
                            .read(guestRegionPreferencesRepositoryProvider)
                            .saveSelection(
                              GuestRegionSelection(
                                governorateId: governorateId,
                                subRegionId: region.id,
                              ),
                            );
                        ref.read(selectedGovernorateProvider.notifier).state =
                            governorateId;
                        ref.read(selectedSubRegionProvider.notifier).state =
                            region.id;
                        try {
                          await ref.read(notificationServiceProvider).updateRegion(
                            governorateId: governorateId,
                            subRegionId: region.id,
                          );
                        } catch (_) {
                          // Keep the local selection usable without network or push access.
                        }
                        ref.invalidate(guestRegionSelectionProvider);
                        if (!context.mounted) return;
                        context.go('/guest/home/$governorateId/${region.id}');
                      } catch (_) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تعذّر حفظ المنطقة. حاول مرة أخرى.'),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
  );
}
