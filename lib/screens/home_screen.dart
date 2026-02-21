import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';
import '../models/user_profile.dart';
import '../providers/workout_provider.dart';
import '../providers/user_provider.dart';
import '../services/ad_service.dart';
import '../utils/constants.dart';
import '../widgets/quick_stats.dart';
import '../widgets/generated_workout.dart';
import '../widgets/today_workout_card.dart';
import '../widgets/bottom_nav.dart';

// This is the content widget used by MainNavigation
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<WorkoutProvider, UserProvider>(
      builder: (context, workoutProvider, userProvider, child) {
        final profile = userProvider.profile;
        final todaysWorkout = userProvider.todaysWorkout;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildGreeting(profile.name),
                const SizedBox(height: 20),
                const QuickStats(),
                const SizedBox(height: 24),

                // Show current workout if one is generated
                if (workoutProvider.currentWorkout != null)
                  GeneratedWorkoutView(
                    workout: workoutProvider.currentWorkout!,
                    onReset: () => workoutProvider.clearCurrentWorkout(),
                  )
                else ...[
                  // Today's Workout Card
                  if (todaysWorkout != null)
                    TodayWorkoutCard(
                      programDay: todaysWorkout,
                      program: userProvider.currentProgram!,
                      currentWeek: profile.currentWeek,
                      onStart: () {
                        // Generate structured workout for today's program day
                        workoutProvider.generateProgramWorkout(
                          programId: profile.selectedProgram,
                          dayNumber: profile.currentDay,
                          dayName: todaysWorkout.name,
                          workoutLocation: profile.workoutLocation,
                          fitnessLevel: profile.experienceLevel,
                        );
                      },
                    ),

                  const SizedBox(height: 20),

                  // Quick Generate Section
                  _buildQuickGenerateSection(context, workoutProvider, profile),
                ],

                const SizedBox(height: 24),
                _BannerAdWidget(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGreeting(String name) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppTheme.mutedForeground,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name.isNotEmpty ? name : 'Athlete',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(
                Icons.notifications_outlined,
                color: AppTheme.foreground,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickGenerateSection(BuildContext context, WorkoutProvider provider, UserProfile profile) {
    final quickOptions = [
      {'name': 'Chest', 'icon': Icons.fitness_center, 'muscle': 'chest'},
      {'name': 'Back', 'icon': Icons.accessibility_new, 'muscle': 'back'},
      {'name': 'Legs', 'icon': Icons.directions_run, 'muscle': 'legs'},
      {'name': 'Arms', 'icon': Icons.sports_handball, 'muscle': 'arms'},
      {'name': 'Core', 'icon': Icons.self_improvement, 'muscle': 'core'},
      {'name': 'Shoulders', 'icon': Icons.accessibility, 'muscle': 'shoulders'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Workout',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.foreground,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Target a specific muscle group',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.mutedForeground,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.1,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: quickOptions.length,
          itemBuilder: (context, index) {
            final option = quickOptions[index];
            return GestureDetector(
              onTap: () {
                provider.generateQuickWorkout(
                  muscleGroup: option['muscle'] as String,
                  workoutLocation: profile.workoutLocation,
                  fitnessLevel: profile.experienceLevel,
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        option['icon'] as IconData,
                        color: AppTheme.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      option['name'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.foreground,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _BannerAdWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adService = AdService();
    if (!adService.isBannerAdLoaded) return const SizedBox.shrink();

    return Container(
      alignment: Alignment.center,
      width: adService.bannerAd!.size.width.toDouble(),
      height: adService.bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: adService.bannerAd!),
    );
  }
}

// Legacy HomeScreen for backwards compatibility
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentNavIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: const HomeContent(),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentNavIndex,
        onTap: (index) => setState(() => _currentNavIndex = index),
      ),
    );
  }
}
