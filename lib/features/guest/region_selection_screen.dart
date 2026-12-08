import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/providers.dart';
import 'guest_state_widgets.dart';

class RegionSelectionScreen extends ConsumerWidget {
  const RegionSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('اختر المحافظة')),
    body: ref
        .watch(governoratesProvider)
        .when(
          loading: () => const GuestLoadingView(),
          error: (error, stackTrace) => const GuestErrorView(),
          data: (governorates) {
            if (governorates.isEmpty) {
              return const GuestEmptyView(
                message: 'لا توجد محافظات متاحة حاليًا.',
              );
            }
            return GridView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: governorates.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (context, index) {
                final governorate = governorates[index];
                return DiwanCard(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      ref.read(selectedGovernorateProvider.notifier).state =
                          governorate.id;
                      ref.read(selectedSubRegionProvider.notifier).state = null;
                      context.push('/guest/regions/${governorate.id}');
                    },
                    child: Center(
                      child: Text(
                        governorate.nameAr,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.shmaghRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
  );
}
