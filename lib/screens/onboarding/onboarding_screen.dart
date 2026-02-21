import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../models/user_profile.dart';
import '../../models/workout_program.dart';
import '../../providers/user_provider.dart';
import 'package:provider/provider.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // User selections
  String _name = '';
  String _goal = '';
  String _experience = '';
  String _workoutLocation = '';
  int _daysPerWeek = 3;
  String _selectedProgram = '';

  final List<String> _goals = [
    'build_muscle',
    'lose_fat',
    'get_stronger',
    'stay_fit',
  ];

  final Map<String, Map<String, dynamic>> _goalInfo = {
    'build_muscle': {
      'title': 'Build Muscle',
      'icon': Icons.fitness_center,
      'description': 'Gain size and strength',
    },
    'lose_fat': {
      'title': 'Lose Fat',
      'icon': Icons.local_fire_department,
      'description': 'Burn calories and get lean',
    },
    'get_stronger': {
      'title': 'Get Stronger',
      'icon': Icons.flash_on,
      'description': 'Increase your lifts',
    },
    'stay_fit': {
      'title': 'Stay Fit',
      'icon': Icons.favorite,
      'description': 'Maintain health and fitness',
    },
  };

  final List<String> _experiences = ['beginner', 'intermediate', 'advanced'];

  final Map<String, Map<String, dynamic>> _experienceInfo = {
    'beginner': {
      'title': 'Beginner',
      'description': 'New to working out (0-1 years)',
      'icon': Icons.spa,
    },
    'intermediate': {
      'title': 'Intermediate',
      'description': 'Consistent training (1-3 years)',
      'icon': Icons.trending_up,
    },
    'advanced': {
      'title': 'Advanced',
      'description': 'Experienced lifter (3+ years)',
      'icon': Icons.military_tech,
    },
  };

  final Map<String, Map<String, dynamic>> _locationInfo = {
    'gym': {
      'title': 'Gym',
      'icon': Icons.fitness_center,
      'description': 'Full gym access with barbells, machines, cables',
      'exercises': 'Bench press, squats, cable flyes, lat pulldown...',
    },
    'home': {
      'title': 'Home',
      'icon': Icons.home,
      'description': 'Bodyweight exercises, minimal equipment',
      'exercises': 'Push-ups, pull-ups, squats, planks...',
    },
  };

  void _nextPage() {
    if (_currentPage < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return true; // Welcome page
      case 1:
        return _goal.isNotEmpty;
      case 2:
        return _experience.isNotEmpty;
      case 3:
        return _workoutLocation.isNotEmpty;
      case 4:
        return true; // Days per week has default
      case 5:
        return _selectedProgram.isNotEmpty;
      default:
        return false;
    }
  }

  void _completeOnboarding() async {
    final userProvider = context.read<UserProvider>();

    // Auto-assign equipment based on workout location
    final equipment = UserProfile.getEquipmentForLocation(_workoutLocation);

    final profile = UserProfile(
      name: _name,
      goal: _goal,
      experienceLevel: _experience,
      workoutLocation: _workoutLocation,
      equipment: equipment,
      daysPerWeek: _daysPerWeek,
      selectedProgram: _selectedProgram,
      onboardingComplete: true,
    );

    await userProvider.saveProfile(profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: List.generate(6, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? AppTheme.primary
                            : AppTheme.secondary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildWelcomePage(),
                  _buildGoalPage(),
                  _buildExperiencePage(),
                  _buildLocationPage(),
                  _buildDaysPage(),
                  _buildProgramPage(),
                ],
              ),
            ),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (_currentPage > 0)
                    Expanded(
                      child: GestureDetector(
                        onTap: _previousPage,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: const Center(
                            child: Text(
                              'Back',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.foreground,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_currentPage > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: _currentPage == 0 ? 1 : 1,
                    child: GestureDetector(
                      onTap: _canProceed()
                          ? (_currentPage == 5 ? _completeOnboarding : _nextPage)
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: _canProceed()
                              ? AppTheme.primary
                              : AppTheme.secondary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            _currentPage == 5 ? 'Start Training' : 'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _canProceed()
                                  ? AppTheme.background
                                  : AppTheme.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primary.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 60,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Welcome to FORGE',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your personal workout generator.\nLet\'s set up your training.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.mutedForeground,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 48),
          TextField(
            onChanged: (value) => setState(() => _name = value),
            style: const TextStyle(color: AppTheme.foreground, fontSize: 18),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: 'Enter your name',
              hintStyle: const TextStyle(color: AppTheme.mutedForeground),
              filled: true,
              fillColor: AppTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What\'s your goal?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'This helps us create the perfect program for you.',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _goals.length,
              itemBuilder: (context, index) {
                final goalId = _goals[index];
                final info = _goalInfo[goalId]!;
                final isSelected = _goal == goalId;

                return GestureDetector(
                  onTap: () => setState(() => _goal = goalId),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary.withValues(alpha: 0.1)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.secondary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            info['icon'] as IconData,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.mutedForeground,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                info['title'] as String,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? AppTheme.primary
                                      : AppTheme.foreground,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                info['description'] as String,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle, color: AppTheme.primary),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperiencePage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your experience level?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'We\'ll adjust exercises and intensity accordingly.',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: _experiences.length,
              itemBuilder: (context, index) {
                final expId = _experiences[index];
                final info = _experienceInfo[expId]!;
                final isSelected = _experience == expId;

                return GestureDetector(
                  onTap: () => setState(() => _experience = expId),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary.withValues(alpha: 0.1)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primary
                                : AppTheme.secondary,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            info['icon'] as IconData,
                            color: isSelected
                                ? Colors.white
                                : AppTheme.mutedForeground,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                info['title'] as String,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? AppTheme.primary
                                      : AppTheme.foreground,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                info['description'] as String,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.mutedForeground,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle, color: AppTheme.primary),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Where do you workout?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'We\'ll show you the right exercises for your setup.',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 32),
          ...['gym', 'home'].map((locationId) {
            final info = _locationInfo[locationId]!;
            final isSelected = _workoutLocation == locationId;

            return GestureDetector(
              onTap: () => setState(() => _workoutLocation = locationId),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primary.withValues(alpha: 0.1)
                      : AppTheme.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppTheme.primary : AppTheme.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primary
                            : AppTheme.secondary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        info['icon'] as IconData,
                        color: isSelected
                            ? Colors.white
                            : AppTheme.mutedForeground,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            info['title'] as String,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.foreground,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            info['description'] as String,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            info['exercises'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              color: isSelected
                                  ? AppTheme.primary.withValues(alpha: 0.7)
                                  : AppTheme.mutedForeground.withValues(alpha: 0.7),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Icon(Icons.check_circle, color: AppTheme.primary, size: 24),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          // Info box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _workoutLocation == 'gym'
                        ? 'You\'ll get exercises using barbells, dumbbells, machines, and cables.'
                        : _workoutLocation == 'home'
                            ? 'You\'ll get bodyweight exercises and minimal equipment workouts.'
                            : 'Choose where you\'ll be working out most often.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.mutedForeground,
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

  Widget _buildDaysPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How many days per week?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Be realistic. Consistency beats intensity.',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 48),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [3, 4, 5, 6].map((days) {
              final isSelected = _daysPerWeek == days;
              return GestureDetector(
                onTap: () => setState(() => _daysPerWeek = days),
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : AppTheme.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppTheme.primary : AppTheme.border,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$days',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : AppTheme.foreground,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              '$_daysPerWeek days per week',
              style: const TextStyle(
                fontSize: 18,
                color: AppTheme.mutedForeground,
              ),
            ),
          ),
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _daysPerWeek <= 3
                        ? 'Great for beginners! Rest days help recovery.'
                        : _daysPerWeek <= 4
                            ? 'Balanced approach for steady progress.'
                            : 'Advanced schedule. Make sure you recover well!',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.mutedForeground,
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

  Widget _buildProgramPage() {
    final recommendedPrograms = WorkoutPrograms.all
        .where((p) => p.daysPerWeek <= _daysPerWeek)
        .toList();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose your program',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Based on your schedule, here are the best options.',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.mutedForeground,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: recommendedPrograms.length,
              itemBuilder: (context, index) {
                final program = recommendedPrograms[index];
                final isSelected = _selectedProgram == program.id;

                return GestureDetector(
                  onTap: () => setState(() => _selectedProgram = program.id),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primary.withValues(alpha: 0.1)
                          : AppTheme.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              program.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? AppTheme.primary
                                    : AppTheme.foreground,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.secondary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${program.daysPerWeek} days',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          program.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: program.days.take(3).map((day) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.primary.withValues(alpha: 0.2)
                                    : AppTheme.secondary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                day.name,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isSelected
                                      ? AppTheme.primary
                                      : AppTheme.mutedForeground,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
