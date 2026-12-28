import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/models/service_worker.dart';
import '../../data/providers.dart';
import 'guest_state_widgets.dart';
import 'service_catalog.dart';

class ServiceDirectoryScreen extends ConsumerStatefulWidget {
  const ServiceDirectoryScreen({
    required this.governorateId,
    required this.subRegionId,
    super.key,
  });

  final String governorateId;
  final String subRegionId;

  @override
  ConsumerState<ServiceDirectoryScreen> createState() =>
      _ServiceDirectoryScreenState();
}

class _ServiceDirectoryScreenState
    extends ConsumerState<ServiceDirectoryScreen> {
  String? _selectedServiceId;

  @override
  Widget build(BuildContext context) {
    final workersAsync = ref.watch(workersProvider);
    final selectedService = _selectedServiceId == null
        ? null
        : serviceById(_selectedServiceId!);

    return Scaffold(
      appBar: AppBar(title: Text(selectedService?.nameAr ?? 'الخدمات المتاحة')),
      body: workersAsync.when(
        loading: () => const GuestLoadingView(),
        error: (error, stackTrace) => const GuestErrorView(),
        data: (workers) {
          final regionalWorkers = workers
              .where(
                (worker) =>
                    worker.governorateId == widget.governorateId &&
                    worker.subRegionId == widget.subRegionId,
              )
              .toList(growable: false);
          final visibleWorkers = _selectedServiceId == null
              ? const <ServiceWorker>[]
              : regionalWorkers
                    .where((worker) => worker.serviceId == _selectedServiceId)
                    .toList(growable: false);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                _selectedServiceId == null
                    ? 'اختر الخدمة التي تحتاجها'
                    : 'مقدمو خدمة ${selectedService!.nameAr} في منطقتك',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (_selectedServiceId == null)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: diwanServices.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.65,
                  ),
                  itemBuilder: (context, index) {
                    final service = diwanServices[index];
                    return DiwanCard(
                      margin: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () => setState(
                          () => _selectedServiceId = service.id,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: AppColors.sandBeige.withValues(
                                  alpha: 0.45,
                                ),
                                child: Icon(
                                  service.icon,
                                  color: AppColors.shmaghRed,
                                  size: 21,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  service.nameAr,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(Icons.chevron_left, size: 20),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                )
              else ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _selectedServiceId = null),
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text(
                      'تغيير الخدمة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (visibleWorkers.isEmpty)
                  const GuestEmptyView(
                    message: 'لا يوجد مقدمو هذه الخدمة في منطقتك حاليًا.',
                  )
                else
                  for (final worker in visibleWorkers)
                    _WorkerCard(worker: worker),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({required this.worker});

  final ServiceWorker worker;

  Future<void> _callWorker(BuildContext context) async {
    final phoneUri = Uri(scheme: 'tel', path: worker.phone.trim());
    try {
      if (!await launchUrl(phoneUri) && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح تطبيق الاتصال')),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذّر فتح تطبيق الاتصال')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: DiwanCard(
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: AppColors.sandBeige,
          child: Icon(Icons.person_outline, color: AppColors.shmaghRed),
        ),
        title: Text(
          worker.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('رقم الهاتف: ${worker.phone}'),
              const SizedBox(height: 3),
              Text('العمر: ${worker.age} سنة'),
            ],
          ),
        ),
        trailing: IconButton.filledTonal(
          tooltip: 'اتصال بمقدم الخدمة',
          onPressed: worker.phone.trim().isEmpty
              ? null
              : () => _callWorker(context),
          icon: const Icon(Icons.call_outlined),
        ),
        isThreeLine: true,
      ),
    ),
  );
}
