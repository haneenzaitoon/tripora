import 'package:flutter/material.dart';

import '../models/planned_trip.dart';
import '../services/planned_trip_service.dart';
import '../widgets/widget.dart';

// Create / Edit Trip Screen: نفس الشاشة لإنشاء رحلة جديدة أو تعديل رحلة موجودة.
class CreateTripScreen extends StatefulWidget {
  final String uid;
  // لو trip موجودة بنفتح الشاشة للتعديل؛ لو null بننشئ رحلة جديدة.
  final PlannedTrip? trip;

  const CreateTripScreen({super.key, required this.uid, this.trip});

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

// State: مسؤول عن الاختيارات الحالية، والتحقق من البيانات، وتنفيذ الحفظ.
class _CreateTripScreenState extends State<CreateTripScreen> {
  // Form و Controllers: قراءة قيم الحقول والتحقق منها قبل الحفظ.
  final _formKey = GlobalKey<FormState>();
  final _customDestination = TextEditingController();
  final _dateController = TextEditingController();
  final _daysController = TextEditingController(text: '3');

  // قائمة الوجهات المتاحة، واختيار Other يسمح بإدخال وجهة مختلفة.
  static const _destinations = [
    'Paris, France',
    'London, UK',
    'Rome, Italy',
    'Istanbul, Turkey',
    'Dubai, UAE',
    'Cairo, Egypt',
    'Alexandria, Egypt',
    'Tokyo, Japan',
    'New York, USA',
    'Barcelona, Spain',
    'Other',
  ];

  // حالة الفورم: الوجهة والتاريخ المختاران وحالة عملية الحفظ.
  String? _destination;
  DateTime? _startDate;
  bool _saving = false;

  // تحميل البيانات القديمة عند Edit Trip عشان تظهر في الـ Form قبل تعديلها.
  @override
  void initState() {
    super.initState();
    final trip = widget.trip;
    if (trip != null) {
      _startDate = DateTime(
        trip.startDate.year, trip.startDate.month, trip.startDate.day,
      );
      _daysController.text = trip.numberOfDays.toString();
      if (_destinations.contains(trip.destination) &&
          trip.destination != 'Other') {
        _destination = trip.destination;
      } else {
        _destination = 'Other';
        _customDestination.text = trip.destination;
      }
    }
  }

  // تنسيق التاريخ الموجود حسب صيغة التاريخ في لغة الجهاز.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_startDate != null) {
      _dateController.text =
          MaterialLocalizations.of(context).formatMediumDate(_startDate!);
    }
  }

  // Date Picker: فتح التقويم لاختيار تاريخ بداية الرحلة وتحديث الحقل بعد الاختيار.
  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = _startDate != null && _startDate!.isBefore(today)
        ? _startDate!
        : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? today,
      firstDate: firstDate,
      lastDate: DateTime(today.year + 20, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _startDate = picked;
      _dateController.text =
          MaterialLocalizations.of(context).formatMediumDate(picked);
    });
  }

  // Save Trip: التحقق من الفورم ثم تجهيز الـ Model وحفظه عن طريق الـ Service.
  Future<void> _save() async {
    // Validation: وقف الحفظ لو الحقول غير صحيحة أو في عملية حفظ شغالة بالفعل.
    if (_saving || !_formKey.currentState!.validate()) return;
    final destination = _destination == 'Other'
        ? _customDestination.text.trim()
        : _destination!;
    // تجهيز بيانات الرحلة، مع الاحتفاظ بنفس ID عند التعديل.
    final trip = PlannedTrip(
      id: widget.trip?.id ?? '',
      destination: destination,
      startDate: _startDate!,
      numberOfDays: int.parse(_daysController.text.trim()),
    );
    setState(() => _saving = true);
    try {
      // الحفظ الفعلي في Firestore؛ وعند النجاح نرجع للشاشة السابقة.
      await PlannedTripService(widget.uid).saveTrip(trip);
      if (!mounted) return;
      Navigator.pop(context, true);
    // Error Handling: إظهار رسالة للمستخدم لو الحفظ فشل.
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save trip. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // تنظيف الـ Controllers عند الخروج من الشاشة لتوفير الذاكرة.
  @override
  void dispose() {
    _customDestination.dispose();
    _dateController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  // UI: رسم الفورم مع تغيير العنوان والزر حسب وضع Create أو Edit.
  @override
  Widget build(BuildContext context) {
    final editing = widget.trip != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit Trip' : 'Create Trip'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const HeaderIcon(Icons.flight_takeoff_rounded),
                    const SizedBox(height: 24),
                    // Destination: قائمة اختيار الوجهة مع Validation لمنع الحفظ من غير اختيار.
                    DropdownButtonFormField<String>(
                      initialValue: _destination,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Destination',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      items: _destinations.map((destination) {
                        return DropdownMenuItem(
                          value: destination,
                          child: Text(destination, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _destination = value),
                      validator: (value) =>
                          value == null ? 'Choose a destination' : null,
                    ),
                    // Custom Destination: إظهار حقل نصي فقط عند اختيار Other والتحقق من الاسم.
                    if (_destination == 'Other') ...[
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _customDestination,
                        label: 'Enter destination',
                        icon: Icons.place_outlined,
                        validator: (value) {
                          final name = value?.trim() ?? '';
                          if (name.isEmpty) return 'Enter a destination';
                          if (name.length > 100) return 'Use at most 100 characters';
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    // Start Date: حقل للقراءة فقط يفتح التقويم ويتأكد إن المستخدم اختار تاريخاً.
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      enabled: !_saving,
                      onTap: _pickDate,
                      decoration: const InputDecoration(
                        labelText: 'Start date',
                        prefixIcon: Icon(Icons.calendar_month_outlined),
                      ),
                      validator: (_) =>
                          _startDate == null ? 'Choose a start date' : null,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: _daysController,
                      label: 'Number of days',
                      icon: Icons.timelapse_rounded,
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        // Days Validation: تحويل الإدخال إلى رقم صحيح والتأكد إن المدة بين يوم و365 يوماً.
                        final days = int.tryParse(value?.trim() ?? '');
                        if (days == null || days < 1 || days > 365) {
                          return 'Enter a number from 1 to 365';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 28),
                    // زر الحفظ: يستدعي _save ويتعطل أثناء الحفظ لمنع الضغط المتكرر.
                    PrimaryButton(
                      text: editing ? 'Save changes' : 'Save trip',
                      icon: Icons.check_rounded,
                      isLoading: _saving,
                      onPressed: _saving ? null : _save,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
