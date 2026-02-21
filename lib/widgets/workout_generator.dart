import 'package:flutter/material.dart';
import '../utils/constants.dart';

class WorkoutGeneratorView extends StatefulWidget {
  final bool isGenerating;
  final Function(String muscle, String duration, String intensity) onGenerate;

  const WorkoutGeneratorView({
    super.key,
    required this.isGenerating,
    required this.onGenerate,
  });

  @override
  State<WorkoutGeneratorView> createState() => _WorkoutGeneratorViewState();
}

class _WorkoutGeneratorViewState extends State<WorkoutGeneratorView> {
  String _selectedMuscle = 'chest';
  String _selectedDuration = '45';
  String _selectedIntensity = 'medium';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Target Muscle Selection
        _buildCard(
          icon: Icons.fitness_center,
          iconColor: AppTheme.primary,
          title: 'Target Muscle',
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: AppConstants.muscleGroups.length,
            itemBuilder: (context, index) {
              final muscle = AppConstants.muscleGroups[index];
              final isSelected = _selectedMuscle == muscle['id'];
              return _buildSelectButton(
                label: muscle['label']!,
                isSelected: isSelected,
                selectedColor: AppTheme.primary,
                onTap: () => setState(() => _selectedMuscle = muscle['id']!),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Duration Selection
        _buildCard(
          icon: Icons.timer_outlined,
          iconColor: AppTheme.accent,
          title: 'Duration',
          child: Row(
            children: AppConstants.durations.map((duration) {
              final isSelected = _selectedDuration == duration['value'];
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: duration != AppConstants.durations.last ? 8 : 0,
                  ),
                  child: _buildSelectButton(
                    label: duration['label']!,
                    isSelected: isSelected,
                    selectedColor: AppTheme.accent,
                    onTap: () => setState(() => _selectedDuration = duration['value']!),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Intensity Selection
        _buildCard(
          icon: Icons.bolt,
          iconColor: AppTheme.primary,
          title: 'Intensity',
          child: Row(
            children: AppConstants.intensities.map((intensity) {
              final isSelected = _selectedIntensity == intensity['value'];
              Color selectedColor;
              switch (intensity['color']) {
                case 'accent':
                  selectedColor = AppTheme.accent;
                  break;
                case 'destructive':
                  selectedColor = AppTheme.destructive;
                  break;
                default:
                  selectedColor = AppTheme.primary;
              }
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: intensity != AppConstants.intensities.last ? 8 : 0,
                  ),
                  child: _buildSelectButton(
                    label: intensity['label'] as String,
                    isSelected: isSelected,
                    selectedColor: selectedColor,
                    onTap: () => setState(() => _selectedIntensity = intensity['value'] as String),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 24),

        // Generate Button
        _buildGenerateButton(),
        const SizedBox(height: 16),

        // Motivational Quote
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            '"The only bad workout is the one that didn\'t happen."',
            style: TextStyle(
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: AppTheme.mutedForeground,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.foreground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSelectButton({
    required String label,
    required bool isSelected,
    required Color selectedColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? selectedColor : AppTheme.secondary,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: selectedColor.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isSelected ? (selectedColor == AppTheme.accent || selectedColor == AppTheme.destructive ? Colors.white : AppTheme.primaryForeground) : AppTheme.mutedForeground,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildGenerateButton() {
    return GestureDetector(
      onTap: widget.isGenerating
          ? null
          : () => widget.onGenerate(
                _selectedMuscle,
                _selectedDuration,
                _selectedIntensity,
              ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primary,
              AppTheme.primary.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: widget.isGenerating
              ? [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.primaryForeground.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Generating...',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryForeground,
                    ),
                  ),
                ]
              : const [
                  Icon(
                    Icons.auto_awesome,
                    color: AppTheme.primaryForeground,
                    size: 22,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Generate Workout',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryForeground,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right,
                    color: AppTheme.primaryForeground,
                    size: 22,
                  ),
                ],
        ),
      ),
    );
  }
}
