import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/models/app_user.dart';
import '../../data/providers.dart';
import '../guest/service_catalog.dart';

class WorkerManagementScreen extends ConsumerWidget {
  const WorkerManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(currentUserProvider)?.role != UserRole.mainAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('إدارة مقدمي الخدمات')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('يرجى تسجيل الدخول للمتابعة'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('إدارة مقدمي الخدمات')),
      body: ref.watch(workersProvider).when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('جار تحميل مقدمي الخدمات...'),
            ],
          ),
        ),
        error: (error, stackTrace) => const Center(
          child: Text('تعذّر تحميل مقدمي الخدمات. يرجى المحاولة مرة أخرى.'),
        ),
        data: (workers) => workers.isEmpty
            ? const Center(child: Text('لا يوجد مقدمو خدمات مسجلون بعد.'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: workers.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final worker = workers[index];
                  final service = serviceById(worker.serviceId);
                  return DiwanCard(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.sandBeige,
                        child: Icon(
                          service?.icon ?? Icons.handyman_outlined,
                          color: AppColors.shmaghRed,
                        ),
                      ),
                      title: Text(worker.name),
                      subtitle: Text(
                        '${service?.nameAr ?? 'خدمة أخرى'} · ${worker.phone}\nالعمر: ${worker.age} سنة',
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/main/workers/add'),
        backgroundColor: AppColors.shmaghRed,
        foregroundColor: AppColors.shmaghWhite,
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('إضافة مقدم خدمة'),
      ),
    );
  }
}
