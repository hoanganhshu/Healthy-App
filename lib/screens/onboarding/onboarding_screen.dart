import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../features/profile/presentation/profile_cubit.dart';
import '../../features/profile/domain/nutrition_plan.dart';
import '../../features/profile/data/onboarding_draft_repository.dart';

import '../main_shell_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final int initialStep;
  static final Map<String, ui.Image> preloadedImages = {};

  const OnboardingScreen({super.key, this.initialStep = 0});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late int _currentStep;
  final int _totalSteps = 18;

  // Form State
  String _goal = 'Lose weight';
  final Set<String> _accomplishments = {
    'Live healthier',
    'Boost energy & mood',
  };
  final Set<String> _obstacles = {'Lack of consistency'};
  final TextEditingController _nameController = TextEditingController(
    text: 'Alex Morgan',
  );
  String _country = 'Vietnam VN';
  String _timezone = 'GMT+07:00 · Ho Chi Minh City';
  String _timezoneId = 'Asia/Ho_Chi_Minh';
  static const _countries = <(String, String, String)>[
    ('Vietnam VN', 'GMT+07:00 · Ho Chi Minh City', 'Asia/Ho_Chi_Minh'),
    ('United States US', 'GMT-05:00 · New York', 'America/New_York'),
    ('United Kingdom GB', 'GMT+00:00 · London', 'Europe/London'),
    ('Canada CA', 'GMT-05:00 · Toronto', 'America/Toronto'),
    ('Australia AU', 'GMT+10:00 · Sydney', 'Australia/Sydney'),
    ('Singapore SG', 'GMT+08:00 · Singapore', 'Asia/Singapore'),
    ('Japan JP', 'GMT+09:00 · Tokyo', 'Asia/Tokyo'),
    ('South Korea KR', 'GMT+09:00 · Seoul', 'Asia/Seoul'),
    ('Germany DE', 'GMT+01:00 · Berlin', 'Europe/Berlin'),
    ('France FR', 'GMT+01:00 · Paris', 'Europe/Paris'),
    ('India IN', 'GMT+05:30 · New Delhi', 'Asia/Kolkata'),
    ('Thailand TH', 'GMT+07:00 · Bangkok', 'Asia/Bangkok'),
    ('Other OTHER', 'Local device timezone', ''),
  ];
  String _gender = 'Female';
  DateTime _birthDate = DateTime(1995, 10, 15);
  bool _heightIsMetric = true;
  bool _weightIsMetric = true;
  int _goalSpeedIndex = 1; // 0 = Slow, 1 = Recommended, 2 = Fast
  String _workoutFrequency = '1–2 times per week';
  String _diet = 'Classic';
  String _otherApp = 'Yes';
  String _source = 'Instagram';
  double _heightCm = 170;
  double _currentWeight = 70;
  double _dreamWeight = 62;
  final _draftRepository = OnboardingDraftRepository();
  bool _saving = false;
  bool _draftLoaded = false;

  NutritionPlan get _plan => NutritionPlan.calculate(
    age:
        DateTime.now().year -
        _birthDate.year -
        ((DateTime.now().month < _birthDate.month ||
                (DateTime.now().month == _birthDate.month &&
                    DateTime.now().day < _birthDate.day))
            ? 1
            : 0),
    heightCm: _heightCm,
    weightKg: _currentWeight,
    gender: _gender,
    activity: _workoutFrequency,
    goal: _goal,
    speed: [16, 50, 84][_goalSpeedIndex],
  );

  // Calculating state
  double _calcProgress = 1.0; // Show completed 100% in snapshots
  Timer? _calcTimer;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep;
    _restoreDraft();
    if (_currentStep == 15) {
      _startCalculating();
    }
  }

  Future<void> _restoreDraft() async {
    try {
      final draft = await _draftRepository.load();
      if (!mounted) return;
      if (draft != null && widget.initialStep == 0) {
        setState(() {
          _goal = draft['goal'] as String? ?? _goal;
          _nameController.text =
              draft['name'] as String? ?? _nameController.text;
          _gender = draft['gender'] as String? ?? _gender;
          _country = draft['country'] as String? ?? _country;
          _timezone = draft['timezone'] as String? ?? _timezone;
          _timezoneId = draft['timezoneId'] as String? ?? _timezoneId;
          _birthDate =
              DateTime.tryParse(draft['birthDate'] as String? ?? '') ??
              _birthDate;
          _heightCm = (draft['heightCm'] as num?)?.toDouble() ?? _heightCm;
          _currentWeight =
              (draft['weightKg'] as num?)?.toDouble() ?? _currentWeight;
          _dreamWeight =
              (draft['dreamWeight'] as num?)?.toDouble() ?? _dreamWeight;
          _goalSpeedIndex = (draft['speedIndex'] as int? ?? _goalSpeedIndex)
              .clamp(0, 2);
          _workoutFrequency = draft['activity'] as String? ?? _workoutFrequency;
          _diet = draft['diet'] as String? ?? _diet;
          _otherApp = draft['otherApp'] as String? ?? _otherApp;
          _source = draft['source'] as String? ?? _source;
          _heightIsMetric = draft['heightMetric'] as bool? ?? _heightIsMetric;
          _weightIsMetric = draft['weightMetric'] as bool? ?? _weightIsMetric;
          _accomplishments
            ..clear()
            ..addAll(
              (draft['accomplishments'] as List<dynamic>? ?? []).cast<String>(),
            );
          _obstacles
            ..clear()
            ..addAll(
              (draft['obstacles'] as List<dynamic>? ?? []).cast<String>(),
            );
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to restore onboarding answers')),
        );
      }
    } finally {
      if (mounted) setState(() => _draftLoaded = true);
    }
  }

  Map<String, dynamic> _draft() => {
    'goal': _goal,
    'country': _country,
    'timezone': _timezone,
    'timezoneId': _timezoneId,
    'name': _nameController.text.trim(),
    'gender': _gender,
    'birthDate': _birthDate.toIso8601String(),
    'heightCm': _heightCm,
    'weightKg': _currentWeight,
    'dreamWeight': _dreamWeight,
    'speedIndex': _goalSpeedIndex,
    'activity': _workoutFrequency,
    'diet': _diet,
    'otherApp': _otherApp,
    'source': _source,
    'heightMetric': _heightIsMetric,
    'weightMetric': _weightIsMetric,
    'accomplishments': _accomplishments.toList(),
    'obstacles': _obstacles.toList(),
  };

  @override
  void dispose() {
    _nameController.dispose();
    _calcTimer?.cancel();
    super.dispose();
  }

  Future<void> _nextStep() async {
    if (_saving || !_draftLoaded) return;
    if (_currentStep == 3 && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter your name')));
      return;
    }
    setState(() => _saving = true);
    try {
      await _draftRepository.save(_draft());
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to save your answers. Please retry.'),
          ),
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
      if (_currentStep == 15) {
        _startCalculating();
      }
    } else {
      final cubit = context.read<ProfileCubit>();
      try {
        await cubit.save(
          cubit.state.copyWith(
            name: _nameController.text.trim(),
            country: _country,
            gender: _gender,
            birthDate: _birthDate,
            heightCm: _heightCm,
            weightKg: _currentWeight,
            activity: _workoutFrequency,
            goal: _goal,
            speed: [16, 50, 84][_goalSpeedIndex],
            onboardingComplete: true,
            targetWeightKg: _dreamWeight,
            diet: _diet,
            source: _source,
            otherApp: _otherApp,
            timezoneId: _timezoneId,
            accomplishments: _accomplishments.toList(),
            obstacles: _obstacles.toList(),
          ),
        );
        await _draftRepository.clear();
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Unable to finish onboarding. Please retry.'),
            ),
          );
        }
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShellScreen()),
      );
    }
  }

  Future<void> _chooseBirthday() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(now.year - 100, now.month, now.day),
      lastDate: DateTime(now.year - 13, now.month, now.day),
    );
    if (date != null && mounted) setState(() => _birthDate = date);
  }

  Future<void> _chooseCountry() async {
    String query = '';
    final value = await showModalBottomSheet<(String, String, String)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final countries = _countries
              .where(
                (item) => item.$1.toLowerCase().contains(query.toLowerCase()),
              )
              .toList();
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .7,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Search country',
                      ),
                      onChanged: (value) => update(() => query = value),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: countries
                          .map(
                            (item) => ListTile(
                              title: Text(item.$1),
                              trailing: item.$1 == _country
                                  ? const Icon(Icons.check)
                                  : null,
                              onTap: () => Navigator.pop(context, item),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (value != null && mounted) {
      setState(() {
        _country = value.$1;
        _timezone = value.$2;
        _timezoneId = value.$3;
      });
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _startCalculating() {
    _calcTimer?.cancel();
    _calcProgress = 0.0;
    _calcTimer = Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _calcProgress += 0.02;
        if (_calcProgress >= 1.0) {
          _calcProgress = 1.0;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Current & dream weight steps use @color/bg_home (#F7F4ED)
    final isWarmBg =
        _currentStep == 8 ||
        _currentStep == 9 ||
        _currentStep == 16 ||
        _currentStep == 17;
    final bgColor = isWarmBg ? const Color(0xFFF7F4ED) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                child: _buildCurrentStep(),
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    if (_currentStep == 15) return const SizedBox.shrink();
    final progress = (_currentStep + 1) / _totalSteps;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          if (_currentStep > 0 && _currentStep != 15)
            GestureDetector(
              onTap: _prevStep,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: SvgPicture.asset(
                  'assets/icons/ic_arrow_back.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF17201D),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 38),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: Container(
                height: 5.5,
                color: const Color(0xFFE5E7EB),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress.clamp(0.05, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF17201D),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 38),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    if (_currentStep == 15) return const SizedBox.shrink();

    final isLast = _currentStep == _totalSteps - 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF17201D),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
          child: Text(
            isLast ? 'Get Started' : 'Continue',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildGoalStep();
      case 1:
        return _buildAccomplishStep();
      case 2:
        return _buildObstacleStep();
      case 3:
        return _buildNameStep();
      case 4:
        return _buildAddressStep();
      case 5:
        return _buildGenderStep();
      case 6:
        return _buildBirthdayStep();
      case 7:
        return _buildHeightStep();
      case 8:
        return _buildCurrentWeightStep();
      case 9:
        return _buildDreamWeightStep();
      case 10:
        return _buildGoalSpeedStep();
      case 11:
        return _buildWorkoutStep();
      case 12:
        return _buildDietStep();
      case 13:
        return _buildOtherAppsStep();
      case 14:
        return _buildSourceStep();
      case 15:
        return _buildCalculatingStep();
      case 16:
        return _buildPlanSetupStep();
      case 17:
        return _buildComparisonStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // --- Step 0: Goal ---
  Widget _buildGoalStep() {
    return _buildCardsScreen(
      title: "What's your goal?",
      subtitle: "We'll adjust calories to match your objective.",
      children: [
        _buildOptionCard(
          title: 'Lose weight',
          iconAsset: 'assets/icons/ic_arrow_down.svg',
          isSelected: _goal == 'Lose weight',
          forceChecked: true,
          onTap: () => setState(() => _goal = 'Lose weight'),
        ),
        _buildOptionCard(
          title: 'Maintain weight',
          iconAsset: 'assets/icons/ic_stay.svg',
          isSelected: _goal == 'Maintain weight',
          forceChecked: true,
          onTap: () => setState(() => _goal = 'Maintain weight'),
        ),
        _buildOptionCard(
          title: 'Gain weight',
          iconAsset: 'assets/icons/ic_arrow_up.svg',
          isSelected: _goal == 'Gain weight',
          forceChecked: true,
          onTap: () => setState(() => _goal = 'Gain weight'),
        ),
      ],
    );
  }

  // --- Step 1: Accomplish ---
  Widget _buildAccomplishStep() {
    final options = [
      {'title': 'Live healthier', 'icon': 'assets/icons/ic_livehealthier.svg'},
      {'title': 'Boost energy & mood', 'icon': 'assets/icons/ic_boots.svg'},
      {'title': 'Stay consistent', 'icon': 'assets/icons/ic_stay.svg'},
      {
        'title': 'Build confidence',
        'icon': 'assets/icons/ic_buildconfidence.svg',
      },
    ];
    return _buildCardsScreen(
      title: 'What would you like to accomplish?',
      subtitle: 'Choose your primary focus.',
      children: options.map((opt) {
        final isSelected = _accomplishments.contains(opt['title']);
        return _buildOptionCard(
          title: opt['title']!,
          iconAsset: opt['icon']!,
          isSelected: isSelected,
          onTap: () => setState(() {
            if (isSelected) {
              _accomplishments.remove(opt['title']);
            } else {
              _accomplishments.add(opt['title']!);
            }
          }),
        );
      }).toList(),
    );
  }

  // --- Step 2: Obstacle ---
  Widget _buildObstacleStep() {
    final options = [
      {'title': 'Lack of consistency', 'icon': 'assets/icons/ic_stop1.svg'},
      {'title': 'Unhealthy eating habits', 'icon': 'assets/icons/ic_stop2.svg'},
      {'title': 'Lack of support', 'icon': 'assets/icons/ic_stop3.svg'},
      {'title': 'Busy schedule', 'icon': 'assets/icons/ic_stop4.svg'},
    ];
    return _buildCardsScreen(
      title: "What's stopping you from reaching your goals?",
      subtitle: 'Choose your biggest challenge.',
      children: options.map((opt) {
        final isSelected = _obstacles.contains(opt['title']);
        return _buildOptionCard(
          title: opt['title']!,
          iconAsset: opt['icon']!,
          isSelected: isSelected,
          onTap: () => setState(() {
            if (isSelected) {
              _obstacles.remove(opt['title']);
            } else {
              _obstacles.add(opt['title']!);
            }
          }),
        );
      }).toList(),
    );
  }

  // --- Step 3: Name (Exact match for fragment_enter_name.xml) ---
  Widget _buildNameStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "LET'S GET TO KNOW YOU",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'What should we\ncall you?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "We'll use your name to personalize\nyour experience.",
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 36),
          // Pill input box
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/ic_person_black.svg',
                  width: 26,
                  height: 26,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF17201D),
                    BlendMode.srcIn,
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  color: const Color(0xFFE5E7EB),
                ),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF17201D),
                    ),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Alex Morgan',
                      hintStyle: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 16,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Helper note with lock icon
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: Color(0xFF6E7772),
                ),
                const SizedBox(width: 8),
                const Text(
                  'You can change this later in profile',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF6E7772),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 4: Address (Exact match for fragment_onboarding_address.xml) ---
  Widget _buildAddressStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Where do you live?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 44),
          // Country/Region Row
          const Text(
            'COUNTRY OR REGION',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: _chooseCountry,
            child: Row(
              children: [
                Text(
                  _country,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF17201D),
                  ),
                ),
                const Spacer(),
                SvgPicture.asset(
                  'assets/icons/ic_chevron_thin_right.svg',
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF6E7772),
                    BlendMode.srcIn,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: Color(0xFFDADFD7)),
          const SizedBox(height: 32),
          // Timezone Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: SvgPicture.asset(
                  'assets/icons/ic_schedule.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF6E7772),
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TIME ZONE',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: Color(0xFF6E7772),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _timezone,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF17201D),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Used for local dates, units and nutrition recommendations.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF6E7772),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Step 5: Gender (Exact match for fragment_onboarding_gender.xml) ---
  Widget _buildGenderStep() {
    return _buildCardsScreen(
      title: 'What is your gender?',
      subtitle: 'This helps us personalize your nutrition plan',
      children: [
        _buildOptionCard(
          title: 'Female',
          iconAsset: 'assets/images/ic_gender_female.webp',
          isSelected: _gender == 'Female',
          isImage: true,
          onTap: () => setState(() => _gender = 'Female'),
        ),
        _buildOptionCard(
          title: 'Male',
          iconAsset: 'assets/images/ic_gender_male.webp',
          isSelected: _gender == 'Male',
          isImage: true,
          onTap: () => setState(() => _gender = 'Male'),
        ),
        _buildOptionCard(
          title: 'Other',
          iconAsset: 'assets/images/ic_gender_other.webp',
          isSelected: _gender == 'Other',
          isImage: true,
          onTap: () => setState(() => _gender = 'Other'),
        ),
      ],
    );
  }

  // --- Step 6: Birthday (Exact match for fragment_onboarding_birthday.xml) ---
  Widget _buildBirthdayStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Text(
            'When were you born?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Age helps personalize your calorie plan',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 24),
          // Hero Selected Birthday Card
          InkWell(
            onTap: _chooseBirthday,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('d MMM yyyy').format(_birthDate),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF17201D),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE8D8),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${DateTime.now().year - _birthDate.year - ((DateTime.now().month < _birthDate.month || (DateTime.now().month == _birthDate.month && DateTime.now().day < _birthDate.day)) ? 1 : 0)} years old',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3F8A63),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Column Headers
          Row(
            children: const [
              Expanded(
                flex: 1,
                child: Text(
                  'DAY',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: Color(0xFF6E7772),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'MONTH',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: Color(0xFF6E7772),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  'YEAR',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: Color(0xFF6E7772),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // 3 Wheel Pickers Area with Central Highlight Box
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 64,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              SizedBox(
                height: 200,
                child: Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: _buildWheelColumn(
                        List.generate(5, (i) => '${_birthDate.day + i - 2}'),
                        selectedIndex: 2,
                        onSelected: (_) => _chooseBirthday(),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: _buildWheelColumn(
                        List.generate(
                          5,
                          (i) => DateFormat.MMM().format(
                            DateTime(_birthDate.year, _birthDate.month + i - 2),
                          ),
                        ),
                        selectedIndex: 2,
                        onSelected: (_) => _chooseBirthday(),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: _buildWheelColumn(
                        List.generate(5, (i) => '${_birthDate.year + i - 2}'),
                        selectedIndex: 2,
                        onSelected: (_) => _chooseBirthday(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Context Tip Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 22,
                  color: Color(0xFF3F8A63),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Age affects metabolic rate and hormone levels, which helps our AI set your ideal nutrition split.',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF6E7772),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 7: Height (Exact match for fragment_onboarding_height.xml) ---
  Widget _buildHeightStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Text(
            'How tall are you?',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Height helps us estimate your daily calorie needs',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 24),
          // Unit Switcher
          _buildUnitToggle(
            leftLabel: 'Metric',
            rightLabel: 'Imperial',
            isLeftSelected: _heightIsMetric,
            onToggle: (metric) => setState(() => _heightIsMetric = metric),
          ),
          const SizedBox(height: 32),
          // Central Highlight Box with wheel picker
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 64,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              SizedBox(
                height: 220,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 100,
                      child: _buildWheelColumn(
                        List.generate(
                          5,
                          (i) =>
                              '${(_heightIsMetric ? _heightCm : _heightCm / 2.54).round() + i - 2}',
                        ),
                        selectedIndex: 2,
                        onSelected: (index) => setState(
                          () => _heightCm =
                              (_heightCm +
                                      (index - 2) *
                                          (_heightIsMetric ? 1 : 2.54))
                                  .clamp(100, 250),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _heightIsMetric ? 'cm' : 'in',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF17201D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Step 8: Current Weight (Exact match for fragment_onboarding_current_weight.xml) ---
  Widget _buildCurrentWeightStep() {
    return _buildWeightScreen(
      title: "What's your current weight?",
      subtitle: 'Used to estimate your metabolic rate',
      weightValue: (_weightIsMetric ? _currentWeight : _currentWeight * 2.20462)
          .toStringAsFixed(1),
      isCurrent: true,
    );
  }

  // --- Step 9: Dream Weight (Exact match for fragment_onboarding_dream_weight.xml) ---
  Widget _buildDreamWeightStep() {
    return _buildWeightScreen(
      title: "What's your goal weight?",
      subtitle: "We'll use this to set your timeline",
      weightValue: (_weightIsMetric ? _dreamWeight : _dreamWeight * 2.20462)
          .toStringAsFixed(1),
      isCurrent: false,
    );
  }

  Widget _buildWeightScreen({
    required String title,
    required String subtitle,
    required String weightValue,
    required bool isCurrent,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 20),
          // Segmented unit toggle
          _buildUnitToggle(
            leftLabel: 'kg',
            rightLabel: 'lbs',
            isLeftSelected: _weightIsMetric,
            onToggle: (metric) => setState(() => _weightIsMetric = metric),
          ),
          const SizedBox(height: 28),
          // Scale Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      weightValue,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF17201D),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _weightIsMetric ? 'kg' : 'lbs',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3F8A63),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Pointer & Ruler
                GestureDetector(
                  onHorizontalDragUpdate: (details) => setState(() {
                    final delta =
                        details.delta.dx /
                        10 *
                        (_weightIsMetric ? 1 : 0.453592);
                    if (isCurrent) {
                      _currentWeight = (_currentWeight - delta).clamp(30, 200);
                    } else {
                      _dreamWeight = (_dreamWeight - delta).clamp(30, 200);
                    }
                  }),
                  child: CustomPaint(
                    size: const Size(double.infinity, 90),
                    painter: _WeightRulerPainter(
                      centerValue: double.parse(weightValue),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          // Context tip card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/ic_lightning.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF3F8A63),
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isCurrent
                        ? 'Your weight helps our AI calculate your accurate BMR & personalized daily calorie budget.'
                        : 'Setting a realistic goal ensures sustainable habits without extreme deficits.',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      color: Color(0xFF6E7772),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 10: Goal Speed (Exact match for fragment_onboarding_goal_speed.xml) ---
  Widget _buildGoalSpeedStep() {
    final speeds = [
      {'label': 'Slow', 'img': 'assets/images/turtle.webp'},
      {'label': 'Recommended', 'img': 'assets/images/rabbit.webp'},
      {'label': 'Fast', 'img': 'assets/images/jaguar.webp'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Text(
            'How fast do you want\nto reach your goal?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Weight loss speed per week',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '0.50 kg',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 24),
          // 3 Animal Speed Options
          Row(
            children: List.generate(3, (idx) {
              final isSel = _goalSpeedIndex == idx;
              final activeColor = const Color(0xFFD98835);
              final normalColor = const Color(0xFF17201D);
              final itemColor = isSel ? activeColor : normalColor;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _goalSpeedIndex = idx),
                  behavior: HitTestBehavior.opaque,
                  child: Opacity(
                    opacity: isSel ? 1.0 : 0.62,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          ColorFiltered(
                            colorFilter: ColorFilter.mode(
                              itemColor,
                              BlendMode.srcIn,
                            ),
                            child: _buildAssetImage(
                              speeds[idx]['img']!,
                              width: 48,
                              height: 42,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            speeds[idx]['label']!,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 13,
                              fontWeight: isSel
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: itemColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          // Slider
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: const Color(0xFF17201D),
              inactiveTrackColor: const Color(0xFFDADFD7),
              trackHeight: 5,
              thumbColor: const Color(0xFF17201D),
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 11,
                elevation: 2,
              ),
              tickMarkShape: const RoundSliderTickMarkShape(
                tickMarkRadius: 2.0,
              ),
              activeTickMarkColor: Colors.white,
              inactiveTickMarkColor: const Color(0xFF8E9590),
              overlayColor: const Color(0x1F17201D),
            ),
            child: Slider(
              value: _goalSpeedIndex == 0
                  ? 3.0
                  : (_goalSpeedIndex == 1 ? 12.0 : 21.0),
              min: 0,
              max: 24,
              divisions: 24,
              onChanged: (v) {
                setState(() {
                  if (v <= 7) {
                    _goalSpeedIndex = 0;
                  } else if (v <= 16) {
                    _goalSpeedIndex = 1;
                  } else {
                    _goalSpeedIndex = 2;
                  }
                });
              },
            ),
          ),
          const SizedBox(height: 18),
          // Plan Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _goal == 'Maintain weight'
                      ? 'Your maintenance plan starts today'
                      : 'You will reach your goal in ${((_currentWeight - _dreamWeight).abs() / (0.12 + [16, 50, 84][_goalSpeedIndex] / 100 * 0.48)).ceil().clamp(1, 10000)} weeks',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17201D),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'A balanced pace designed to keep your progress steady and sustainable.',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    color: Color(0xFF6E7772),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Daily calorie goal: ${_plan.calories} cal',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17201D),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 11: Workout (Exact match for fragment_onboarding_workout.xml) ---
  Widget _buildWorkoutStep() {
    final options = [
      {'title': 'I don’t work out', 'icon': 'assets/icons/ic_notwork.svg'},
      {'title': '1–2 times per week', 'icon': 'assets/icons/ic_often1.svg'},
      {'title': '3–4 times per week', 'icon': 'assets/icons/ic_often2.svg'},
      {'title': '5+ times per week', 'icon': 'assets/icons/ic_often3.svg'},
    ];
    return _buildCardsScreen(
      title: 'How often do you work out?',
      subtitle: 'This helps us adjust your daily calorie\ntargets based on your activity level.',
      children: options.map((opt) {
        return _buildOptionCard(
          title: opt['title']!,
          iconAsset: opt['icon']!,
          isSelected: _workoutFrequency == opt['title'],
          onTap: () => setState(() => _workoutFrequency = opt['title']!),
        );
      }).toList(),
    );
  }

  // --- Step 12: Diet (Exact match for fragment_onboarding_diet.xml) ---
  Widget _buildDietStep() {
    final options = [
      {'title': 'Classic', 'icon': 'assets/icons/ic_classic.svg'},
      {'title': 'Pescatarian', 'icon': 'assets/icons/ic_pescatarian.svg'},
      {'title': 'Vegetarian', 'icon': 'assets/icons/ic_vegetarian.svg'},
      {'title': 'Vegan', 'icon': 'assets/icons/ic_vegan.svg'},
    ];
    return _buildCardsScreen(
      title: 'Do you follow a specific diet?',
      subtitle: "We'll use this when suggesting suitable meals",
      children: options.map((opt) {
        return _buildOptionCard(
          title: opt['title']!,
          iconAsset: opt['icon']!,
          isSelected: _diet == opt['title'],
          onTap: () => setState(() => _diet = opt['title']!),
        );
      }).toList(),
    );
  }

  // --- Step 13: Other Apps (Exact match for fragment_onboarding_other_apps.xml) ---
  Widget _buildOtherAppsStep() {
    return _buildCardsScreen(
      title: 'Have you tried other calorie tracking apps?',
      subtitle: 'This helps us understand your experience',
      children: [
        _buildOptionCard(
          title: 'No',
          iconAsset: 'assets/images/dislike.webp',
          isSelected: _otherApp == 'No',
          forceChecked: true,
          isImage: true,
          onTap: () => setState(() => _otherApp = 'No'),
        ),
        _buildOptionCard(
          title: 'Yes',
          iconAsset: 'assets/images/like.png',
          isSelected: _otherApp == 'Yes',
          forceChecked: true,
          isImage: true,
          onTap: () => setState(() => _otherApp = 'Yes'),
        ),
        const SizedBox(height: 16),
        const Text(
          'Your answer helps us tailor your guidance and onboarding experience.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 12,
            color: Color(0xFF6E7772),
          ),
        ),
      ],
    );
  }

  // --- Step 14: Source (Exact match for fragment_onboarding_source.xml) ---
  Widget _buildSourceStep() {
    final options = [
      {
        'title': 'App Store',
        'icon': 'assets/images/appstore.png',
        'isImg': true,
      },
      {
        'title': 'Instagram',
        'icon': 'assets/images/instagram.png',
        'isImg': true,
      },
      {'title': 'Facebook', 'icon': 'assets/images/fb.png', 'isImg': true},
      {'title': 'TikTok', 'icon': 'assets/images/tiktok.png', 'isImg': true},
      {'title': 'Google', 'icon': 'assets/images/google.png', 'isImg': true},
      {
        'title': 'Friend or family',
        'icon': 'assets/icons/ic_friend.svg',
        'isImg': false,
      },
    ];
    return _buildCardsScreen(
      title: 'How did you hear about us?',
      subtitle: 'Help us understand where you found Calo Lens',
      children: options.map((opt) {
        final title = opt['title'] as String;
        final isSel = _source == title;
        return _buildOptionCard(
          title: title,
          iconAsset: opt['icon'] as String,
          isSelected: isSel,
          isImage: opt['isImg'] as bool,
          showIconBox: true,
          hideCheckWhenUnselected: true,
          onTap: () => setState(() => _source = title),
        );
      }).toList(),
    );
  }

  // --- Step 15: Calculating (Exact match for fragment_onboarding_calculating.xml) ---
  Widget _buildCalculatingStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const Text(
            '100%',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 48,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "We're setting everything up for you",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.25,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 9,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFE66E6F),
                    Color(0xFFB58BB9),
                    Color(0xFF6F9DE1),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Finalizing your personal plan...',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 40),
          // Recommendation checklist card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9F9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Daily recommendation for',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF17201D),
                  ),
                ),
                const SizedBox(height: 18),
                _buildCalcItem('Calories'),
                _buildCalcItem('Carbs'),
                _buildCalcItem('Protein'),
                _buildCalcItem('Fats'),
                _buildCalcItem('Health score'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalcItem(String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(right: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF17201D),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF17201D),
              ),
            ),
          ),
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Color(0xFF17201D),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(Icons.check, size: 13, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // --- Step 16: Plan Setup (Exact match for fragment_onboarding_plan_setup.xml) ---
  Widget _buildPlanSetupStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your plan is ready',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'A personalized path to your goal',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 20),
          // Projected Progress Card with Chart
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Expanded(
                      child: Text(
                        'Projected progress',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF17201D),
                        ),
                      ),
                    ),
                    Text(
                      'Based on your answers',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF6E7772),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 190,
                  width: double.infinity,
                  child: CustomPaint(painter: _PlanProjectionPainter()),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      color: const Color(0xFF7EC9DA),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Your plan',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF6E7772),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 9,
                      height: 9,
                      color: const Color(0xFFF2913D),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Gentle estimate',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: Color(0xFF6E7772),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Daily Target Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF3F4F6),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: _buildAssetImage(
                    'assets/images/fire.webp',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'DAILY TARGET',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Color(0xFF17201D),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${_plan.calories}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF17201D),
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'kcal / day',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Color(0xFF6E7772),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // 3 Macro Tiles in a Row
          Row(
            children: [
              Expanded(
                child: _buildMacroCard(
                  '${_plan.protein}g',
                  'Protein',
                  'assets/images/protein.webp',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMacroCard(
                  '${_plan.carbs}g',
                  'Carbs',
                  'assets/images/carbs.webp',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMacroCard(
                  '${_plan.fats}g',
                  'Fats',
                  'assets/images/fats.webp',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroCard(String amount, String name, String imgPath) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAssetImage(imgPath, width: 30, height: 30, fit: BoxFit.contain),
          const SizedBox(height: 8),
          Text(
            amount,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Color(0xFF6E7772),
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 17: Comparison (Exact match for fragment_onboarding_comparison.xml) ---
  Widget _buildComparisonStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        children: [
          const Text(
            'A clear plan makes progress easier',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Calo Lens turns your answers into simple daily targets.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 32),
          // Dual WaterFill comparison containers
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 216,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFDADFD7),
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CustomPaint(
                        size: const Size(double.infinity, 216),
                        painter: _WaterWavePainter(
                          fillPercent: 0.46,
                          colors: const [Color(0xFFEF8F6B), Color(0xFFE25E67)],
                          amplitude: 6.0,
                          waveCount: 1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Without a plan',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Color(0xFF6E7772),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 216,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFDADFD7),
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: CustomPaint(
                        size: const Size(double.infinity, 216),
                        painter: _WaterWavePainter(
                          fillPercent: 0.90,
                          colors: const [Color(0xFF6FC56D), Color(0xFF3FAE70)],
                          amplitude: 4.0,
                          waveCount: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'With NutriAi',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF17201D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 36),
          const Text(
            'Built around you\nA practical goal, meal logging and daily feedback in one place.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.4,
              color: Color(0xFF17201D),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildCardsScreen({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Color(0xFF17201D),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Color(0xFF6E7772),
            ),
          ),
          const SizedBox(height: 32),
          ...children,
        ],
      ),
    );
  }

  Widget _buildAssetImage(
    String path, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
  }) {
    if (OnboardingScreen.preloadedImages.containsKey(path)) {
      return RawImage(
        image: OnboardingScreen.preloadedImages[path],
        width: width,
        height: height,
        fit: fit,
      );
    }
    return Image.asset(path, width: width, height: height, fit: fit);
  }

  Widget _buildOptionCard({
    required String title,
    required String iconAsset,
    required bool isSelected,
    required VoidCallback onTap,
    bool isImage = false,
    bool showIconBox = true,
    bool forceChecked = false,
    bool hideCheckWhenUnselected = false,
  }) {
    final checked = forceChecked || isSelected;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 62,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF17201D)
                  : const Color(0xFFE5E7EB),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              if (showIconBox) ...[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: isImage
                      ? _buildAssetImage(
                          iconAsset,
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        )
                      : SvgPicture.asset(
                          iconAsset,
                          width: 20,
                          height: 20,
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF17201D),
                            BlendMode.srcIn,
                          ),
                        ),
                ),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF17201D),
                  ),
                ),
              ),
              if (!hideCheckWhenUnselected || checked)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: checked
                        ? const Color(0xFF17201D)
                        : Colors.transparent,
                    border: Border.all(
                      color: checked
                          ? const Color(0xFF17201D)
                          : const Color(0xFFD1D5DB),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: checked
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitToggle({
    required String leftLabel,
    required String rightLabel,
    required bool isLeftSelected,
    required ValueChanged<bool> onToggle,
  }) {
    return Container(
      width: 180,
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onToggle(true),
              behavior: HitTestBehavior.opaque,
              child: Container(
                decoration: BoxDecoration(
                  color: isLeftSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: isLeftSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  leftLabel,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isLeftSelected
                        ? const Color(0xFF17201D)
                        : const Color(0xFF6E7772),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => onToggle(false),
              behavior: HitTestBehavior.opaque,
              child: Container(
                decoration: BoxDecoration(
                  color: !isLeftSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: !isLeftSelected
                      ? const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  rightLabel,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: !isLeftSelected
                        ? const Color(0xFF17201D)
                        : const Color(0xFF6E7772),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWheelColumn(
    List<String> items, {
    required int selectedIndex,
    ValueChanged<int>? onSelected,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items.asMap().entries.map((entry) {
        final idx = entry.key;
        final val = entry.value;
        final isSel = idx == selectedIndex;
        return GestureDetector(
          onTap: onSelected == null ? null : () => onSelected(idx),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              val,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: isSel ? 24 : 16,
                fontWeight: isSel ? FontWeight.w800 : FontWeight.w500,
                color: isSel
                    ? const Color(0xFF17201D)
                    : const Color(0xFF9CA3AF),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Custom Painter for Weight Ruler
class _WeightRulerPainter extends CustomPainter {
  final double centerValue;
  _WeightRulerPainter({required this.centerValue});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    const tickSpacing = 7.0;

    final majorTickPaint = Paint()
      ..color = const Color(0xFF17201D)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final mediumTickPaint = Paint()
      ..color = const Color(0xFF6E7772)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;

    final minorTickPaint = Paint()
      ..color = const Color(0xFFDADFD7)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final greenMarkerPaint = Paint()
      ..color = const Color(0xFF3F8A63)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final pointerPath = Path()
      ..moveTo(centerX - 7, 0)
      ..lineTo(centerX + 7, 0)
      ..lineTo(centerX, 8)
      ..close();

    final pointerPaint = Paint()
      ..color = const Color(0xFF3F8A63)
      ..style = PaintingStyle.fill;

    canvas.drawPath(pointerPath, pointerPaint);
    canvas.drawLine(Offset(centerX, 10), Offset(centerX, 42), greenMarkerPaint);

    final currentUnits = (centerValue * 10).round();
    final visibleCount = (size.width / tickSpacing).round() + 4;
    final startUnit = currentUnits - (visibleCount ~/ 2);
    final endUnit = currentUnits + (visibleCount ~/ 2);

    for (int u = startUnit; u <= endUnit; u++) {
      final x = centerX + (u - currentUnits) * tickSpacing;
      if (x < 0 || x > size.width) continue;

      if (u % 10 == 0) {
        // Major tick
        canvas.drawLine(Offset(x, 14), Offset(x, 42), majorTickPaint);
        // Number label below
        final textPainter = TextPainter(
          text: TextSpan(
            text: '${u ~/ 10}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6E7772),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(canvas, Offset(x - textPainter.width / 2, 48));
      } else if (u % 5 == 0) {
        // Medium tick
        canvas.drawLine(Offset(x, 14), Offset(x, 32), mediumTickPaint);
      } else {
        // Minor tick
        canvas.drawLine(Offset(x, 14), Offset(x, 24), minorTickPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WeightRulerPainter oldDelegate) =>
      oldDelegate.centerValue != centerValue;
}

// Custom Painter for Projected Progress Curve
class _PlanProjectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..strokeWidth = 1;

    // Draw horizontal dashed grid lines
    for (int i = 0; i <= 3; i++) {
      final y = 20.0 + i * (h - 50) / 3;
      canvas.drawLine(Offset(40, y), Offset(w, y), gridPaint);
    }

    // Y Axis Labels
    final yLabels = ['70 kg', '66 kg', '62 kg'];
    for (int i = 0; i < 3; i++) {
      final y = 20.0 + i * (h - 50) / 2;
      final tp = TextPainter(
        text: TextSpan(
          text: yLabels[i],
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            color: Color(0xFF9CA3AF),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - 6));
    }

    // X Axis Labels
    final xLabels = ['Start', 'Month 1', 'Month 2', 'Month 3'];
    for (int i = 0; i < 4; i++) {
      final x = 40.0 + i * (w - 50) / 3;
      final tp = TextPainter(
        text: TextSpan(
          text: xLabels[i],
          style: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            color: Color(0xFF9CA3AF),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, h - 18));
    }

    // Curve 1: Orange gentle curve
    final pathOrange = Path()
      ..moveTo(40, 20)
      ..quadraticBezierTo(w * 0.5, 45, w, h - 60);

    final paintOrange = Paint()
      ..color = const Color(0xFFF2913D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    canvas.drawPath(pathOrange, paintOrange);

    // Curve 2: Blue target curve
    final pathBlue = Path()
      ..moveTo(40, 20)
      ..quadraticBezierTo(w * 0.45, 65, w, h - 30);

    final paintBlue = Paint()
      ..color = const Color(0xFF7EC9DA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    canvas.drawPath(pathBlue, paintBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom Painter for Comparison Water Waves
class _WaterWavePainter extends CustomPainter {
  final double fillPercent;
  final List<Color> colors;
  final double amplitude;
  final double waveCount;

  _WaterWavePainter({
    required this.fillPercent,
    required this.colors,
    this.amplitude = 6.0,
    this.waveCount = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final waterY = h * (1.0 - fillPercent);

    final path = Path()..moveTo(0, waterY);

    for (double x = 0; x <= w; x += 1) {
      final y =
          waterY + amplitude * math.sin((x / w) * waveCount * 2 * math.pi);
      path.lineTo(x, y);
    }

    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(Rect.fromLTWH(0, waterY, w, h - waterY));

    canvas.drawPath(path, paint);

    // Surface highlight line
    final surfacePath = Path()..moveTo(0, waterY);
    for (double x = 0; x <= w; x += 1) {
      final y =
          waterY + amplitude * math.sin((x / w) * waveCount * 2 * math.pi);
      surfacePath.lineTo(x, y);
    }
    final surfacePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(surfacePath, surfacePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
