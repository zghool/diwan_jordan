import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/providers.dart';
import '../guest/guest_home_screen.dart';
import '../guest/guest_state_widgets.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({this.showWelcome = false, super.key});

  final bool showWelcome;

  static const _quotation =
      'يا أبناء وبنات شعبي الوفي، يا أهل العزم والكرم، يا أحفاد بناة الوطن وحماته... إن قصة نجاح الأردن وصموده على مدى مئة عام، هي قصة شعب عظيم، لم ينكسر أمام التحديات، ولم يبخل يوماً بعطائه وتضحياته، وظلّ وفياً لقيمه ومبادئه، فاتحاً قلبه وبيته لكل مستجير ومظلوم.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (showWelcome) return _buildWelcome(context);

    ref.listen(guestRegionSelectionProvider, (previous, next) {
      next.whenData((selection) {
        if (selection == null) return;
        ref.read(selectedGovernorateProvider.notifier).state =
            selection.governorateId;
        ref.read(selectedSubRegionProvider.notifier).state =
            selection.subRegionId;
      });
    });

    return ref
        .watch(guestRegionSelectionProvider)
        .when(
          loading: () => const Scaffold(body: GuestLoadingView()),
          error: (error, stackTrace) => _buildWelcome(context),
          data: (selection) => selection == null
              ? _buildWelcome(context)
              : GuestHomeScreen(
                  governorateId: selection.governorateId,
                  subRegionId: selection.subRegionId,
                ),
        );
  }

  Widget _buildWelcome(BuildContext context) => Scaffold(
    backgroundColor: AppColors.shmaghWhite,
    body: Stack(
      children: [
        const Positioned(
          top: 0,
          right: 0,
          left: 0,
          child: SizedBox(
            height: 6,
            child: ColoredBox(color: AppColors.shmaghRed),
          ),
        ),
        Positioned(
          left: 8,
          bottom: 8,
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.1,
              child: Icon(
                Icons.coffee,
                size: 180,
                color: AppColors.shmaghBlack,
              ),
            ),
          ),
        ),
        SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 24),
                      const _JordanFlagPlaceholder(),
                      const SizedBox(height: 22),
                      const Text(
                        _quotation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.shmaghBlack,
                          fontSize: 20,
                          height: 1.8,
                        ),
                      ),
                      const Spacer(),
                      const Text(
                        'ديوان الأردن',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.shmaghRed,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => context.push('/guest'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.shmaghRed,
                            foregroundColor: AppColors.shmaghWhite,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('دخول كضيف'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => context.push('/login'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.shmaghRed,
                            side: const BorderSide(color: AppColors.shmaghRed),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('دخول المسؤولين'),
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _JordanFlagPlaceholder extends StatelessWidget {
  const _JordanFlagPlaceholder();

  @override
  Widget build(BuildContext context) {
    // Replace with Image.asset('assets/images/jordan_flag.png') when asset is added.
    return Container(
      width: 48,
      height: 32,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: AppColors.shmaghBlack.withValues(alpha: 0.12),
        ),
      ),
      child: const Column(
        children: [
          Expanded(child: ColoredBox(color: AppColors.shmaghRed)),
          Expanded(child: ColoredBox(color: AppColors.shmaghBlack)),
          Expanded(child: ColoredBox(color: AppColors.shmaghWhite)),
          Expanded(child: ColoredBox(color: AppColors.oliveGreen)),
        ],
      ),
    );
  }
}
