import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/admin_halls_provider.dart';
import '../../data/models/app_user.dart';
import '../../data/providers.dart';

class MainAdminHomeScreen extends ConsumerWidget {
  const MainAdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user?.role != UserRole.mainAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('الإدارة الرئيسية')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('يرجى تسجيل الدخول للمتابعة'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإدارة الرئيسية'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            onPressed: () async {
              await ref.read(authRepositoryProvider).signOut();
              if (!context.mounted) return;
              ref.read(currentUserProvider.notifier).state = null;
              context.go('/');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ref
          .watch(mainAdminHallsProvider)
          .when(
            loading: () => const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('جار تحميل الدواوين...'),
                ],
              ),
            ),
            error: (error, stackTrace) => const Center(
              child: Text('تعذّر تحميل الدواوين. يرجى المحاولة مرة أخرى.'),
            ),
            data: (halls) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DiwanCard(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.sandBeige,
                      child: Icon(
                        Icons.engineering_outlined,
                        color: AppColors.shmaghRed,
                      ),
                    ),
                    title: const Text(
                      'إدارة مقدمي الخدمات',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text('إضافة مقدمي الخدمات بحسب منطقتهم'),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => context.push('/admin/main/workers'),
                  ),
                ),
                const SizedBox(height: 12),
                if (halls.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('لا توجد دواوين مسجلة بعد.')),
                  )
                else
                  for (final hall in halls)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: DiwanCard(
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.sandBeige,
                            child: Icon(
                              Icons.meeting_room_outlined,
                              color: AppColors.shmaghRed,
                            ),
                          ),
                          title: Text(hall.nameAr),
                          subtitle: Text(
                            '${hall.address}\nالسعة: ${hall.capacity} شخص',
                          ),
                          isThreeLine: true,
                          trailing: const Icon(Icons.chevron_left),
                        ),
                      ),
                    ),
              ],
            ),
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/admin/main/add-hall'),
        backgroundColor: AppColors.shmaghRed,
        foregroundColor: AppColors.shmaghWhite,
        icon: const Icon(Icons.add),
        label: const Text('إضافة ديوان'),
      ),
    );
  }
}
