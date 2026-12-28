import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../data/providers.dart';
import '../guest/guest_home_screen.dart';
import '../guest/guest_state_widgets.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({this.showWelcome = false, super.key});

  final bool showWelcome;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static const _quotation =
      'يا أبناء وبنات شعبي الوفي، يا أهل العزم والكرم، يا أحفاد بناة الوطن وحماته... إن قصة نجاح الأردن وصموده على مدى مئة عام، هي قصة شعب عظيم، لم ينكسر أمام التحديات، ولم يبخل يوماً بعطائه وتضحياته، وظلّ وفياً لقيمه ومبادئه، فاتحاً قلبه وبيته لكل مستجير ومظلوم.';

  static const _welcomeImages = [
    'assets/images/welcome_portrait.jpg',
    'assets/images/jord.jpg',
  ];

  Timer? _imageTimer;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _imageTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) {
        setState(() => _imageIndex = (_imageIndex + 1) % _welcomeImages.length);
      }
    });
  }

  @override
  void dispose() {
    _imageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.showWelcome) return _buildWelcome(context);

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
                      const SizedBox(height: 20),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: AspectRatio(
                            aspectRatio: 0.78,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 900),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) =>
                                  FadeTransition(
                                    opacity: animation,
                                    child: ScaleTransition(
                                      scale: Tween<double>(
                                        begin: 0.97,
                                        end: 1,
                                      ).animate(animation),
                                      child: child,
                                    ),
                                  ),
                              child: Image.asset(
                                _welcomeImages[_imageIndex],
                                key: ValueKey(_imageIndex),
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      /*const Text(
                        _quotation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.shmaghBlack,
                          fontSize: 17,
                          height: 1.7,
                        ),
                      ),*/
                      const SizedBox(height: 20),
                      const Spacer(),
                      const Text(
                        'ديوان النشامى',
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
