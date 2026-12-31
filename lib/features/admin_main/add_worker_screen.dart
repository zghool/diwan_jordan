import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../data/models/app_user.dart';
import '../../data/models/governorate.dart';
import '../../data/models/service_worker.dart';
import '../../data/models/sub_region.dart';
import '../../data/providers.dart';
import '../guest/service_catalog.dart';

class AddWorkerScreen extends ConsumerStatefulWidget {
  const AddWorkerScreen({this.worker, super.key});

  final ServiceWorker? worker;

  @override
  ConsumerState<AddWorkerScreen> createState() => _AddWorkerScreenState();
}

class _AddWorkerScreenState extends ConsumerState<AddWorkerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _governorateId;
  String? _subRegionId;
  String _serviceId = diwanServices.first.id;
  DateTime? _birthday;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final worker = widget.worker;
    if (worker == null) return;
    _nameController.text = worker.name;
    _phoneController.text = worker.phone;
    _governorateId = worker.governorateId;
    _subRegionId = worker.subRegionId;
    _serviceId = worker.serviceId;
    _birthday = worker.birthday;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      locale: const Locale('ar'),
      initialDate: _birthday ?? DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1920),
      lastDate: now,
      helpText: 'اختر تاريخ الميلاد',
      cancelText: 'إلغاء',
      confirmText: 'اختيار',
    );
    if (picked != null) setState(() => _birthday = picked);
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    if (_governorateId == null || _subRegionId == null || _birthday == null) {
      _showMessage('يرجى اختيار المحافظة والمنطقة وتاريخ الميلاد');
      return;
    }
    setState(() => _saving = true);
    final worker = ServiceWorker(
      id: widget.worker?.id ?? 'worker-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      birthday: _birthday!,
      serviceId: _serviceId,
      governorateId: _governorateId!,
      subRegionId: _subRegionId!,
    );
    try {
      final repository = ref.read(serviceWorkerRepositoryProvider);
      if (widget.worker == null) {
        await repository.addWorker(worker);
      } else {
        await repository.updateWorker(worker);
      }
      ref.invalidate(workersProvider);
      if (!mounted) return;
      _showMessage(
        widget.worker == null
            ? 'تمت إضافة مقدم الخدمة بنجاح'
            : 'تم تحديث بيانات مقدم الخدمة',
      );
      context.go('/admin/main/workers');
    } on FirebaseException catch (error) {
      if (mounted) {
        final message = error.code == 'permission-denied'
            ? 'ليس لديك صلاحية الحفظ. تأكد من أن حسابك مسؤول رئيسي وأن قواعد Firestore منشورة.'
            : 'تعذّر الحفظ (${error.code}). ${error.message ?? ''}';
        _showMessage(message);
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          widget.worker == null
              ? 'تعذّرت إضافة مقدم الخدمة. يرجى المحاولة مرة أخرى.'
              : 'تعذّر تحديث بيانات مقدم الخدمة. حاول مرة أخرى.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(currentUserProvider)?.role != UserRole.mainAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.worker == null ? 'إضافة مقدم خدمة' : 'تعديل مقدم الخدمة',
          ),
        ),
        body: Center(
          child: FilledButton(
            onPressed: () => context.go('/login'),
            child: const Text('يرجى تسجيل الدخول للمتابعة'),
          ),
        ),
      );
    }

    final governoratesAsync = ref.watch(governoratesProvider);
    final subRegionsAsync = _governorateId == null
        ? null
        : ref.watch(subRegionsProvider(_governorateId!));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.worker == null ? 'إضافة مقدم خدمة' : 'تعديل مقدم الخدمة',
        ),
        leading: IconButton(
          tooltip: 'الرجوع إلى مقدمي الخدمات',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin/main/workers'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم مقدم الخدمة',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'أدخل الاسم' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'رقم الهاتف',
                border: OutlineInputBorder(),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'أدخل رقم الهاتف'
                  : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: ValueKey(_serviceId),
              initialValue: _serviceId,
              decoration: const InputDecoration(
                labelText: 'نوع الخدمة',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final service in diwanServices)
                  DropdownMenuItem(
                    value: service.id,
                    child: Text(service.nameAr),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _serviceId = value);
              },
            ),
            const SizedBox(height: 14),
            governoratesAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stackTrace) => const Text(
                'تعذّر تحميل المحافظات. يرجى المحاولة مرة أخرى.',
              ),
              data: (governorates) => _governorateDropdown(governorates),
            ),
            const SizedBox(height: 14),
            if (subRegionsAsync == null)
              const Text('اختر المحافظة أولًا')
            else
              subRegionsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (error, stackTrace) => const Text(
                  'تعذّر تحميل المناطق. يرجى المحاولة مرة أخرى.',
                ),
                data: (regions) => _subRegionDropdown(regions),
              ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _pickBirthday,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _birthday == null
                    ? 'اختر تاريخ الميلاد'
                    : 'تاريخ الميلاد: ${_birthday!.year}/${_birthday!.month}/${_birthday!.day}',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _saving
                    ? 'جار الحفظ...'
                    : widget.worker == null
                    ? 'حفظ مقدم الخدمة'
                    : 'حفظ التعديلات',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _governorateDropdown(List<Governorate> governorates) {
    final uniqueGovernorates = {
      for (final governorate in governorates)
        governorate.id.trim().toLowerCase(): governorate,
    }.values.toList();
    final normalizedGovernorateId = _governorateId?.trim().toLowerCase();
    final governorateIds = uniqueGovernorates
        .map((item) => item.id.trim().toLowerCase())
        .toSet();
    final selectedGovernorateId =
        governorateIds.contains(normalizedGovernorateId)
        ? normalizedGovernorateId
        : null;
    return DropdownButtonFormField<String>(
        key: ValueKey(selectedGovernorateId),
        initialValue: selectedGovernorateId,
        decoration: const InputDecoration(
          labelText: 'المحافظة',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final governorate in uniqueGovernorates)
            DropdownMenuItem(
              value: governorate.id.trim().toLowerCase(),
              child: Text(governorate.nameAr),
            ),
        ],
        validator: (value) => value == null ? 'اختر المحافظة' : null,
        onChanged: (value) => setState(() {
          _governorateId = value;
          _subRegionId = null;
        }),
      );
  }

  Widget _subRegionDropdown(List<SubRegion> regions) {
    final uniqueRegions = {
      for (final region in regions) region.id.trim().toLowerCase(): region,
    }.values.toList();
    final normalizedSubRegionId = _subRegionId?.trim().toLowerCase();
    final regionIds = uniqueRegions
        .map((item) => item.id.trim().toLowerCase())
        .toSet();
    final selectedSubRegionId = regionIds.contains(normalizedSubRegionId)
        ? normalizedSubRegionId
        : null;
    final regionFieldKey =
        '${_governorateId ?? ''}:${regionIds.join('|')}';
    return DropdownButtonFormField<String>(
        key: ValueKey(regionFieldKey),
        initialValue: selectedSubRegionId,
        decoration: const InputDecoration(
          labelText: 'المنطقة',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final region in uniqueRegions)
            DropdownMenuItem(
              value: region.id.trim().toLowerCase(),
              child: Text(region.nameAr),
            ),
        ],
        validator: (value) => value == null ? 'اختر المنطقة' : null,
        onChanged: (value) => setState(() => _subRegionId = value),
      );
  }
}

class EditWorkerRouteScreen extends ConsumerWidget {
  const EditWorkerRouteScreen({required this.workerId, super.key});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(workersProvider)
      .when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => const Scaffold(
          body: Center(child: Text('تعذّر تحميل بيانات مقدم الخدمة.')),
        ),
        data: (workers) {
          for (final worker in workers) {
            if (worker.id == workerId) return AddWorkerScreen(worker: worker);
          }
          return const Scaffold(
            body: Center(child: Text('لم يتم العثور على مقدم الخدمة.')),
          );
        },
      );
}
