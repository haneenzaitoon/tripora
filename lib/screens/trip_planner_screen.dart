import 'package:flutter/material.dart';

import '../models/trip_plan.dart';
import '../services/trip_planner_service.dart';
import '../services/trip_storage_service.dart';
import '../theme.dart';
import '../widgets/trip_panel.dart';
import '../widgets/widget.dart';
import 'my_trips_screen.dart';

class SmartTripPlannerScreen extends StatefulWidget {
  const SmartTripPlannerScreen({super.key});

  @override
  State<SmartTripPlannerScreen> createState() =>
      _SmartTripPlannerScreenState();
}

class _SmartTripPlannerScreenState
    extends State<SmartTripPlannerScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _destinationController =
      TextEditingController();

  final TextEditingController _daysController =
      TextEditingController(text: '3');

  final TextEditingController _budgetController =
      TextEditingController();

  final TripStorageService _storage = TripStorageService();

  final List<String> _destinations = [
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

  final List<String> _tripTypes = [
    'Adventure',
    'Relaxation',
    'Historical',
    'Shopping',
  ];

  String _selectedDestination = 'Paris, France';
  String _selectedType = 'Adventure';

  TripPlan? _tripPlan;

  bool _isGenerated = false;
  bool _isSaving = false;

  void _generateTrip() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final destination = _selectedDestination == 'Other'
        ? _destinationController.text.trim()
        : _selectedDestination;

    final days = int.parse(_daysController.text.trim());
    final budget = _budgetController.text.trim();

    setState(() {
      _tripPlan = TripPlannerService.generatePlan(
        destination: destination,
        numberOfDays: days,
        budget: budget,
        tripType: _selectedType,
      );

      _isGenerated = true;
    });

    FocusScope.of(context).unfocus();
  }

  Future<void> _saveTrip() async {
    if (_tripPlan == null || _isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await _storage.saveTrip(_tripPlan!);

      if (!mounted) return;

      // الألوان (ink / الشكل العام) جاية من snackBarTheme في theme.dart
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your trip has been saved successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save trip: $e'),
          backgroundColor: AppTheme.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _openMyTrips() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MyTripsScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _daysController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // الخلفية والـ AppBar جاية من AppTheme.light() في theme.dart
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Trip Planner'),
        actions: [
          IconButton(
            tooltip: 'My Saved Trips',
            icon: const Icon(Icons.bookmark_outline),
            onPressed: _openMyTrips,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              _buildForm(),
              const SizedBox(height: 24),
              if (_isGenerated && _tripPlan != null)
                _buildTripResult(_tripPlan!),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── Header ─────────────────────────

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(right: 4, bottom: 4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppTheme.violet,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.ink, width: 2.5),
        boxShadow: AppTheme.hardShadow(4),
      ),
      child: const Stack(
        children: [
          Positioned(
            top: -34,
            right: -24,
            child: Blob(size: 120, color: AppTheme.pink),
          ),
          Positioned(
            bottom: -18,
            right: 64,
            child: Blob(size: 40, color: AppTheme.mint, outlined: true),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                HeaderIcon(Icons.travel_explore, size: 64),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plan Your Dream Trip!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Choose your destination and create your travel itinerary.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── Form ─────────────────────────

  Widget _buildForm() {
    return TripPanel(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trip Preferences',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.ink,
              ),
            ),

            const SizedBox(height: 20),

            _buildLabel('Destination'),

            DropdownButtonFormField<String>(
              initialValue: _selectedDestination,
              isExpanded: true,
              style: _fieldTextStyle,
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(16),
              iconEnabledColor: AppTheme.ink,
              decoration: _inputDecoration(
                'Choose your destination',
                Icons.location_on_outlined,
              ),
              items: _destinations.map((destination) {
                return DropdownMenuItem<String>(
                  value: destination,
                  child: Text(destination),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedDestination = value;
                });
              },
            ),

            if (_selectedDestination == 'Other') ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _destinationController,
                style: _fieldTextStyle,
                decoration: _inputDecoration(
                  'Enter your destination',
                  Icons.edit_location_alt,
                ),
                validator: (value) {
                  if (_selectedDestination == 'Other' &&
                      (value == null || value.trim().isEmpty)) {
                    return 'Please enter your destination';
                  }
                  return null;
                },
              ),
            ],

            const SizedBox(height: 18),

            _buildLabel('Number of Days'),

            TextFormField(
              controller: _daysController,
              keyboardType: TextInputType.number,
              style: _fieldTextStyle,
              decoration: _inputDecoration(
                'Example: 3',
                Icons.calendar_month,
              ),
              validator: (value) {
                final days = int.tryParse(value ?? '');

                if (days == null || days < 1 || days > 14) {
                  return 'Enter a number between 1 and 14';
                }

                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildLabel('Your Budget'),

            TextFormField(
              controller: _budgetController,
              keyboardType: TextInputType.text,
              style: _fieldTextStyle,
              decoration: _inputDecoration(
                'Example: 500 USD or 10000 EGP',
                Icons.account_balance_wallet_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your budget';
                }
                return null;
              },
            ),

            const SizedBox(height: 18),

            _buildLabel('Trip Type'),

            DropdownButtonFormField<String>(
              initialValue: _selectedType,
              style: _fieldTextStyle,
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(16),
              iconEnabledColor: AppTheme.ink,
              decoration: _inputDecoration(
                'Choose trip type',
                Icons.category_outlined,
              ),
              items: _tripTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedType = value;
                  });
                }
              },
            ),

            const SizedBox(height: 25),

            PrimaryButton(
              text: 'Plan My Trip',
              icon: Icons.auto_awesome,
              onPressed: _generateTrip,
            ),
          ],
        ),
      ),
    );
  }

  static const TextStyle _fieldTextStyle = TextStyle(
    color: AppTheme.ink,
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: AppTheme.ink,
        ),
      ),
    );
  }

  // الحدود والألوان بتيجي من inputDecorationTheme في theme.dart،
  // هنا بس بنحدد الـ hint والأيقونة.
  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppTheme.ink.withValues(alpha: 0.45),
        fontWeight: FontWeight.w500,
      ),
      prefixIcon: Icon(icon),
    );
  }

  // ───────────────────────── Result ─────────────────────────

  Widget _buildTripResult(TripPlan plan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your Suggested Trip',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppTheme.ink,
          ),
        ),

        const SizedBox(height: 14),

        TripPanel(
          color: AppTheme.mint,
          child: Row(
            children: [
              const Icon(Icons.place_rounded, color: AppTheme.ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  plan.destination,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.ink,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        _infoTile(
          Icons.calendar_today,
          'Duration',
          '${plan.numberOfDays} Days',
          AppTheme.yellow,
        ),
        const SizedBox(height: 12),
        _infoTile(
          Icons.account_balance_wallet,
          'Budget',
          plan.budget,
          AppTheme.pink,
        ),
        const SizedBox(height: 12),
        _infoTile(
          Icons.category,
          'Trip Type',
          plan.tripType,
          Colors.white,
        ),

        const SizedBox(height: 22),

        ...plan.days.map((day) => _buildDayCard(day)),

        const SizedBox(height: 8),

        PrimaryButton(
          text: _isSaving ? 'Saving...' : 'Save Trip',
          icon: Icons.bookmark_add,
          color: AppTheme.mint,
          textColor: AppTheme.ink,
          isLoading: _isSaving,
          onPressed: _saveTrip,
        ),

        const SizedBox(height: 14),

        PrimaryButton(
          text: 'View My Saved Trips',
          icon: Icons.bookmarks_outlined,
          color: Colors.white,
          textColor: AppTheme.ink,
          onPressed: _openMyTrips,
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  // InfoTile عنده ظل 3px فبنسيب مساحة على اليمين عشان ما يتقصش.
  Widget _infoTile(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 3, bottom: 3),
      child: InfoTile(
        icon: icon,
        label: label,
        value: value,
        color: color,
      ),
    );
  }

  Widget _buildDayCard(TripDay day) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TripPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.yellow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.ink, width: 2),
                  ),
                  child: Text(
                    '${day.day}',
                    style: const TextStyle(
                      color: AppTheme.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Day ${day.day}: ${day.title}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.ink,
                    ),
                  ),
                ),
              ],
            ),

            Divider(
              height: 25,
              thickness: 1.5,
              color: AppTheme.ink.withValues(alpha: 0.15),
            ),

            ...day.activities.map(
              (activity) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppTheme.violet,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        activity,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.yellow.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.ink, width: 1.5),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Travel Tip: ',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    TextSpan(text: day.tip),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                  color: AppTheme.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
