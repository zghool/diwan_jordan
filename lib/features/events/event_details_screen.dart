import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/event.dart';
import '../../data/providers.dart';

class EventDetailsScreen extends ConsumerWidget {
  const EventDetailsScreen({required this.eventId, super.key});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('تفاصيل المناسبة')),
    body: FutureBuilder<List<DiwanEvent>>(
      future: ref.read(eventRepositoryProvider).getEvents(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final matching = snapshot.data?.where((event) => event.id == eventId);
        if (matching == null || matching.isEmpty) {
          return const Center(child: Text('المناسبة غير متاحة حالياً'));
        }
        final event = matching.first;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(event.title ?? event.type.labelAr, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            if (event.notes?.isNotEmpty == true) Text(event.notes!),
            const SizedBox(height: 12),
            Text('تبدأ: ${event.startAt.toLocal()}'),
            Text('تنتهي: ${event.endAt.toLocal()}'),
          ],
        );
      },
    ),
  );
}
