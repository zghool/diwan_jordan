import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/diwan_card.dart';
import '../../data/event_store_provider.dart';
import '../../data/models/app_user.dart';
import '../../data/models/event.dart';
import '../../data/providers.dart';

class CreateEventScreen extends ConsumerStatefulWidget {
  const CreateEventScreen({super.key});

  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _notesController = TextEditingController();
  DiwanEventType _type = DiwanEventType.death;
  DateTime _startAt = DateTime.now();
  DateTime _endAt = DateTime.now().add(const Duration(hours: 2));
  bool _isSaving = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final currentValue = isStart ? _startAt : _endAt;
    final date = await showDatePicker(
      context: context,
      initialDate: currentValue,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      locale: const Locale('ar'),
      helpText: isStart ? 'اختر تاريخ البداية' : 'اختر تاريخ النهاية',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(currentValue),
      helpText: isStart ? 'اختر وقت البداية' : 'اختر وقت النهاية',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
      builder: (context, child) => Localizations.override(
        context: context,
        locale: const Locale('ar'),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
    if (time == null || !mounted) return;

    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _startAt = selected;
      } else {
        _endAt = selected;
      }
    });
  }

  Future<void> _submit(String hallId, String createdBy) async {
    if (!_endAt.isAfter(_startAt)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب أن يكون وقت النهاية بعد وقت البداية'),
        ),
      );
      return;
    }
    final event = DiwanEvent(
      id: 'event-${DateTime.now().microsecondsSinceEpoch}',
      hallId: hallId,
      type: _type,
      startAt: _startAt,
      endAt: _endAt,
      isActive: true,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdBy: createdBy,
      title: _type.labelAr,
    );
    setState(() => _isSaving = true);
    try {
      await ref.read(eventStoreProvider.notifier).addEvent(event);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تمت إضافة المناسبة بنجاح')));
      context.go('/admin/sub');
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تعذّر إضافة المناسبة.')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final localDateTime = dateTime.toLocal();
    final localizations = MaterialLocalizations.of(context);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(localDateTime),
    );
    return '${localizations.formatFullDate(localDateTime)}، $time';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user?.role != UserRole.subAdmin || user?.hallId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('إضافة مناسبة')),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('يرجى تسجيل الدخول للمتابعة'),
          ),
        ),
      );
    }

    final events = ref.watch(eventStoreProvider);
    final isLoaded = ref.watch(eventStoreLoadedProvider);
    final hasError = ref.watch(eventStoreFailedProvider);
    final hasActiveEvent = events.any(
      (event) => event.hallId == user!.hallId && event.isActive,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('إضافة مناسبة')),
      body: !isLoaded
          ? const Center(child: Text('جار تحميل المناسبات...'))
          : hasError
          ? const Center(child: Text('تعذّر تحميل المناسبات.'))
          : hasActiveEvent
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'توجد مناسبة نشطة لهذا الديوان. أنهِ المناسبة الحالية أولاً.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'نوع المناسبة',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final type in DiwanEventType.values)
                      ChoiceChip(
                        label: Text(type.labelAr),
                        selected: _type == type,
                        onSelected: (selected) {
                          if (selected) setState(() => _type = type);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                _DateTimePickerTile(
                  title: 'بداية المناسبة',
                  value: _formatDateTime(_startAt),
                  onTap: () => _pickDateTime(isStart: true),
                ),
                const SizedBox(height: 10),
                _DateTimePickerTile(
                  title: 'نهاية المناسبة',
                  value: _formatDateTime(_endAt),
                  onTap: () => _pickDateTime(isStart: false),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _notesController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظات (اختياري)',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: _isSaving
                      ? null
                      : () => _submit(user!.hallId!, user.id),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.shmaghRed,
                    foregroundColor: AppColors.shmaghWhite,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSaving
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('حفظ المناسبة'),
                ),
              ],
            ),
    );
  }
}

class _DateTimePickerTile extends StatelessWidget {
  const _DateTimePickerTile({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DiwanCard(
    child: ListTile(
      onTap: onTap,
      leading: const Icon(
        Icons.calendar_month_outlined,
        color: AppColors.oliveGreen,
      ),
      title: Text(title),
      subtitle: Text(value),
      trailing: const Icon(Icons.edit_calendar_outlined),
    ),
  );
}
