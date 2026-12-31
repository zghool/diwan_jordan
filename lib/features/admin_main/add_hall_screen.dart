import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/hall_map_widget.dart';
import '../../data/admin_halls_provider.dart';
import '../../data/models/app_user.dart';
import '../../data/models/governorate.dart';
import '../../data/models/hall.dart';
import '../../data/providers.dart';

class AddHallScreen extends ConsumerStatefulWidget {
  const AddHallScreen({this.hall, super.key});

  final Hall? hall;

  @override
  ConsumerState<AddHallScreen> createState() => _AddHallScreenState();
}

class _AddHallScreenState extends ConsumerState<AddHallScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _sizeController = TextEditingController();
  final _capacityController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _subAdminUsernameController = TextEditingController();
  final _subAdminPasswordController = TextEditingController();

  String? _governorateId;
  String? _subRegionId;
  double? _lat = 32.33326;
  double? _lng = 35.75279;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final hall = widget.hall;
    if (hall == null) return;
    _nameController.text = hall.nameAr;
    _addressController.text = hall.address;
    _sizeController.text = hall.sizeSqm.toString();
    _capacityController.text = hall.capacity.toString();
    _phoneController.text = hall.phone;
    _emailController.text = hall.email;
    _governorateId = hall.governorateId;
    _subRegionId = hall.subRegionId;
    _lat = hall.lat;
    _lng = hall.lng;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _sizeController.dispose();
    _capacityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _subAdminUsernameController.dispose();
    _subAdminPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    if (_governorateId == null || _subRegionId == null) {
      _showMessage('يرجى اختيار المحافظة والمنطقة');
      return;
    }
    if (_lat == null || _lng == null) {
      _showMessage('يرجى تحريك الخريطة لاختيار موقع الديوان');
      return;
    }

    setState(() => _isSaving = true);
    final existingHall = widget.hall;
    final hallId = existingHall?.id ??
        'hall-${DateTime.now().microsecondsSinceEpoch}';
    try {
      String? subAdminId = existingHall?.subAdminId;
      if (existingHall == null) {
        final subAdmin = await ref
            .read(authRepositoryProvider)
            .createSubAdmin(
              username: _subAdminUsernameController.text.trim(),
              password: _subAdminPasswordController.text,
              hallId: hallId,
            );
        subAdminId = subAdmin.id;
        await ref.read(userRepositoryProvider).createUser(subAdmin);
        ref.read(createdSubAdminUsersProvider.notifier).state = [
          ...ref.read(createdSubAdminUsersProvider),
          subAdmin,
        ];
      }
      final hall = Hall(
        id: hallId,
        nameAr: _nameController.text.trim(),
        governorateId: _governorateId!,
        subRegionId: _subRegionId!,
        address: _addressController.text.trim(),
        lat: _lat!,
        lng: _lng!,
        sizeSqm: double.parse(_latinDigits(_sizeController.text.trim())),
        capacity: int.parse(_latinDigits(_capacityController.text.trim())),
        subAdminId: subAdminId,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        imageUrl: existingHall?.imageUrl,
      );
      if (existingHall == null) {
        await ref.read(createdHallsProvider.notifier).addHall(hall);
      } else {
        await ref.read(createdHallsProvider.notifier).updateHall(hall);
      }
      ref.invalidate(mainAdminHallsProvider);

      if (!mounted) return;
      _showMessage(
        existingHall == null
            ? 'تمت إضافة الديوان بنجاح'
            : 'تم تحديث بيانات الديوان بنجاح',
      );
      context.go('/admin/main');
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message);
    } catch (_) {
      if (mounted) {
        _showMessage(
          existingHall == null
              ? 'تعذّر إضافة الديوان. يرجى المحاولة مرة أخرى.'
              : 'تعذّر تحديث بيانات الديوان. حاول مرة أخرى.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String? _required(String? value, String label) =>
      value == null || value.trim().isEmpty ? 'أدخل $label' : null;

  String? _positiveNumber(String? value, {required bool integer}) {
    if (value == null || value.trim().isEmpty) return 'أدخل قيمة صحيحة';
    final normalizedValue = _latinDigits(value.trim());
    final number = integer
        ? int.tryParse(normalizedValue)
        : double.tryParse(normalizedValue);
    if (number == null || number <= 0) return 'أدخل رقمًا أكبر من صفر';
    return null;
  }

  String _latinDigits(String value) => value
      .replaceAll('٠', '0')
      .replaceAll('١', '1')
      .replaceAll('٢', '2')
      .replaceAll('٣', '3')
      .replaceAll('٤', '4')
      .replaceAll('٥', '5')
      .replaceAll('٦', '6')
      .replaceAll('٧', '7')
      .replaceAll('٨', '8')
      .replaceAll('٩', '9');

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    TextDirection? textDirection,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textDirection: textDirection,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: validator,
    ),
  );

  Widget _governorateField(List<Governorate> governorates) {
    final unique = {for (final item in governorates) item.id.trim().toLowerCase(): item}.values.toList();
    final selected = unique.any((item) => item.id.trim().toLowerCase() == _governorateId?.trim().toLowerCase())
        ? _governorateId?.trim().toLowerCase()
        : null;
    return DropdownButtonFormField<String>(
        key: ValueKey(selected),
        initialValue: selected,
        decoration: const InputDecoration(
          labelText: 'المحافظة',
          border: OutlineInputBorder(),
        ),
        items: unique
            .map(
              (governorate) => DropdownMenuItem<String>(
                value: governorate.id.trim().toLowerCase(),
                child: Text(governorate.nameAr),
              ),
            )
            .toList(),
        validator: (value) => value == null ? 'اختر المحافظة' : null,
        onChanged: (value) => setState(() {
          _governorateId = value;
          _subRegionId = null;
        }),
      );
  }

  Widget _subRegionField() {
    if (_governorateId == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 14, bottom: 14),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'المنطقة',
            border: OutlineInputBorder(),
          ),
          child: Text('اختر المحافظة أولاً'),
        ),
      );
    }

    return ref
        .watch(subRegionsProvider(_governorateId!))
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text('جار تحميل المناطق...'),
          ),
          error: (error, stackTrace) => const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text('تعذّر تحميل المناطق.'),
          ),
          data: (regions) {
            final unique = {for (final item in regions) item.id.trim().toLowerCase(): item}.values.toList();
            final selected = unique.any((item) => item.id.trim().toLowerCase() == _subRegionId?.trim().toLowerCase())
                ? _subRegionId?.trim().toLowerCase()
                : null;
            return Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 14),
            child: DropdownButtonFormField<String>(
              key: ValueKey(selected),
              initialValue: selected,
              decoration: const InputDecoration(
                labelText: 'المنطقة',
                border: OutlineInputBorder(),
              ),
              items: unique
                  .map(
                    (region) => DropdownMenuItem<String>(
                      value: region.id.trim().toLowerCase(),
                      child: Text(region.nameAr),
                    ),
                  )
                  .toList(),
              validator: (value) => value == null ? 'اختر المنطقة' : null,
              onChanged: (value) => setState(() => _subRegionId = value),
            ),
          );
          },
        );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user?.role != UserRole.mainAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.hall == null ? 'إضافة ديوان' : 'تعديل بيانات الديوان',
          ),
        ),
        body: const Center(
          child: Text('ليس لديك صلاحية الوصول إلى هذه الصفحة.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hall == null ? 'إضافة ديوان' : 'تعديل بيانات الديوان'),
      ),
      body: ref
          .watch(governoratesProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => const Center(
              child: Text('تعذّر تحميل المحافظات. يرجى المحاولة مرة أخرى.'),
            ),
            data: (governorates) {
              if (governorates.isEmpty) {
                return const Center(child: Text('لا توجد محافظات متاحة.'));
              }
              return Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _textField(
                      controller: _nameController,
                      label: 'اسم الديوان',
                      validator: (value) => _required(value, 'اسم الديوان'),
                    ),
                    _governorateField(governorates),
                    _subRegionField(),
                    const SizedBox(height: 14),
                    _textField(
                      controller: _addressController,
                      label: 'العنوان',
                      validator: (value) => _required(value, 'العنوان'),
                    ),
                    _textField(
                      controller: _sizeController,
                      label: 'المساحة بالمتر المربع',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (value) =>
                          _positiveNumber(value, integer: false),
                    ),
                    _textField(
                      controller: _capacityController,
                      label: 'السعة بالأشخاص',
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                          _positiveNumber(value, integer: true),
                    ),
                    _textField(
                      controller: _phoneController,
                      label: 'رقم الهاتف',
                      keyboardType: TextInputType.phone,
                      textDirection: TextDirection.ltr,
                      validator: (value) => _required(value, 'رقم الهاتف'),
                    ),
                    _textField(
                      controller: _emailController,
                      label: 'البريد الإلكتروني',
                      keyboardType: TextInputType.emailAddress,
                      textDirection: TextDirection.ltr,
                      validator: (value) {
                        final requiredError = _required(
                          value,
                          'البريد الإلكتروني',
                        );
                        if (requiredError != null) return requiredError;
                        if (!value!.contains('@')) {
                          return 'أدخل بريدًا إلكترونيًا صحيحًا';
                        }
                        return null;
                      },
                    ),
                    if (widget.hall == null) ...[
                      _textField(
                        controller: _subAdminUsernameController,
                        label: 'اسم مستخدم المسؤول الفرعي',
                        textDirection: TextDirection.ltr,
                        validator: (value) => _required(value, 'اسم المستخدم'),
                      ),
                      _textField(
                        controller: _subAdminPasswordController,
                        label: 'كلمة مرور المسؤول الفرعي',
                        obscureText: true,
                        textDirection: TextDirection.ltr,
                        validator: (value) => _required(value, 'كلمة المرور'),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'موقع الديوان',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 280,
                      child: HallMapWidget(
                        position: _lat == null || _lng == null
                            ? null
                            : LatLng(_lat!, _lng!),
                        interactive: true,
                        onPositionChanged: (position) => setState(() {
                          _lat = position.latitude;
                          _lng = position.longitude;
                        }),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'حرّك الخريطة حتى يظهر الموقع المطلوب تحت المؤشر.',
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _isSaving ? null : _submit,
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
                          : Text(
                              widget.hall == null
                                  ? 'حفظ الديوان'
                                  : 'حفظ التعديلات',
                            ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}

class EditHallRouteScreen extends ConsumerWidget {
  const EditHallRouteScreen({required this.hallId, super.key});

  final String hallId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(hallByIdProvider(hallId))
      .when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stackTrace) => const Scaffold(
          body: Center(child: Text('تعذّر تحميل بيانات الديوان.')),
        ),
        data: (hall) => hall == null
            ? const Scaffold(
                body: Center(child: Text('لم يتم العثور على الديوان.')),
              )
            : AddHallScreen(hall: hall),
      );
}
