import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/hall_map_widget.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/event_store_provider.dart';
import '../../data/models/event.dart';
import '../../data/models/hall.dart';
import '../../data/providers.dart';
import 'guest_state_widgets.dart';

class HallDetailsScreen extends ConsumerWidget {
  const HallDetailsScreen({required this.hallId, super.key});

  final String hallId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(hallByIdProvider(hallId))
      .when(
        loading: () => Scaffold(
          appBar: AppBar(title: const Text('تفاصيل الديوان')),
          body: const GuestLoadingView(),
        ),
        error: (error, stackTrace) => Scaffold(
          appBar: AppBar(title: const Text('تفاصيل الديوان')),
          body: const GuestErrorView(),
        ),
        data: (hall) => hall == null
            ? Scaffold(
                appBar: AppBar(title: const Text('تفاصيل الديوان')),
                body: const GuestEmptyView(
                  message: 'لم يتم العثور على الديوان.',
                ),
              )
            : _HallDetailsContent(hall: hall),
      );
}

class _HallDetailsContent extends ConsumerWidget {
  const _HallDetailsContent({required this.hall});

  final Hall hall;

  Future<void> _openGoogleMaps(BuildContext context) async {
    final destination = '${hall.lat},${hall.lng}';
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
      'travelmode': 'driving',
    });
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح خرائط Google.')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر فتح خرائط Google.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(hall.nameAr)),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 280,
            child: Stack(
              children: [
                Positioned.fill(
                  child: HallMapWidget(
                    position: LatLng(hall.lat, hall.lng),
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  end: 8,
                  child: Align(
                    alignment: AlignmentDirectional.topCenter,
                    child: FilledButton.icon(
                      onPressed: () => _openGoogleMaps(context),
                      icon: const Icon(Icons.directions),
                      label: const Text('ذهاب الى الموقع'),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _InfoSection(hall: hall),
          const SizedBox(height: 12),
          _ActiveEventSection(hallId: hall.id),
          const SizedBox(height: 12),
          _ContactSection(hall: hall),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.hall});

  final Hall hall;

  @override
  Widget build(BuildContext context) => DiwanCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'معلومات الديوان',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _InfoRow(label: 'العنوان', value: hall.address),
          const SizedBox(height: 8),
          _InfoRow(label: 'المساحة', value: '${arabicDigits(hall.sizeSqm)} م²'),
          const SizedBox(height: 8),
          _InfoRow(label: 'السعة', value: '${arabicDigits(hall.capacity)} شخص'),
        ],
      ),
    ),
  );
}

class _ActiveEventSection extends ConsumerWidget {
  const _ActiveEventSection({required this.hallId});

  final String hallId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DiwanCard(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الفعالية الحالية',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _activeEvents(ref),
        ],
      ),
    ),
  );

  Widget _activeEvents(WidgetRef ref) {
    final events = ref.watch(activeEventsForHallProvider(hallId));
    final isLoaded = ref.watch(eventStoreLoadedProvider);
    final hasError = ref.watch(eventStoreFailedProvider);
    if (!isLoaded) return const Text('جار تحميل الفعاليات...');
    if (hasError) return const Text('تعذّر تحميل الفعالية.');
    if (events.isEmpty) return const Text('لا توجد فعاليات نشطة حاليًا.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final event in events) _EventDetails(event: event)],
    );
  }
}

class _EventDetails extends StatelessWidget {
  const _EventDetails({required this.event});

  final DiwanEvent event;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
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
      const SizedBox(height: 10),
      Text('تبدأ: ${formatDateTimeAr(context, event.startAt)}'),
      const SizedBox(height: 6),
      Text('تنتهي: ${formatDateTimeAr(context, event.endAt)}'),
      const SizedBox(height: 6),
      Text('ينتهي خلال ${remainingTimeAr(event.endAt)}'),
      if (event.notes != null && event.notes!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text(event.notes!),
      ],
    ],
  );
}

class _ContactSection extends StatelessWidget {
  const _ContactSection({required this.hall});

  final Hall hall;

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => DiwanCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
          child: Text(
            'التواصل',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        InkWell(
          onTap: () => _showMessage(context, 'سيتصل بك الرقم: ${hall.phone}'),
          child: ListTile(
            leading: const Icon(
              Icons.phone_outlined,
              color: AppColors.oliveGreen,
            ),
            title: Text(hall.phone, textDirection: TextDirection.ltr),
          ),
        ),
        InkWell(
          onTap: () => _showMessage(context, 'سيتم فتح البريد: ${hall.email}'),
          child: ListTile(
            leading: const Icon(
              Icons.email_outlined,
              color: AppColors.oliveGreen,
            ),
            title: Text(hall.email, textDirection: TextDirection.ltr),
          ),
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 76,
        child: Text(label, style: const TextStyle(color: AppColors.charcoal)),
      ),
      Expanded(child: Text(value)),
    ],
  );
}
