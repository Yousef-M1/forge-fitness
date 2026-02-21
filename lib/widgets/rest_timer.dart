import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';

class RestTimerWidget extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;

  const RestTimerWidget({
    super.key,
    required this.initialSeconds,
    this.onComplete,
    this.onSkip,
  });

  @override
  State<RestTimerWidget> createState() => _RestTimerWidgetState();
}

class _RestTimerWidgetState extends State<RestTimerWidget>
    with SingleTickerProviderStateMixin {
  late int _secondsRemaining;
  Timer? _timer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.initialSeconds;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });

        // Vibrate at 3 seconds
        if (_secondsRemaining == 3) {
          HapticFeedback.mediumImpact();
        }
      } else {
        _timer?.cancel();
        HapticFeedback.heavyImpact();
        widget.onComplete?.call();
      }
    });
  }

  void _addTime(int seconds) {
    setState(() {
      _secondsRemaining += seconds;
    });
    HapticFeedback.lightImpact();
  }

  void _skip() {
    _timer?.cancel();
    widget.onSkip?.call();
  }

  String _formatTime(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  double get _progress {
    return _secondsRemaining / widget.initialSeconds;
  }

  @override
  Widget build(BuildContext context) {
    final isLowTime = _secondsRemaining <= 5;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLowTime ? AppTheme.destructive : AppTheme.border,
          width: isLowTime ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rest Time',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              GestureDetector(
                onTap: _skip,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.secondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Timer display
          Stack(
            alignment: Alignment.center,
            children: [
              // Progress circle
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: _progress,
                  strokeWidth: 8,
                  backgroundColor: AppTheme.secondary,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isLowTime ? AppTheme.destructive : AppTheme.primary,
                  ),
                ),
              ),
              // Time text
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: isLowTime ? 1 + (_pulseController.value * 0.05) : 1,
                    child: Text(
                      _formatTime(_secondsRemaining),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: isLowTime
                            ? AppTheme.destructive
                            : AppTheme.foreground,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Add time buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildTimeButton('+15s', 15),
              const SizedBox(width: 12),
              _buildTimeButton('+30s', 30),
              const SizedBox(width: 12),
              _buildTimeButton('+60s', 60),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeButton(String label, int seconds) {
    return GestureDetector(
      onTap: () => _addTime(seconds),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.secondary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.foreground,
          ),
        ),
      ),
    );
  }
}

// Full screen rest timer overlay
class RestTimerOverlay extends StatelessWidget {
  final int seconds;
  final String nextExercise;
  final VoidCallback onComplete;
  final VoidCallback onSkip;

  const RestTimerOverlay({
    super.key,
    required this.seconds,
    required this.nextExercise,
    required this.onComplete,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background.withValues(alpha: 0.95),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              RestTimerWidget(
                initialSeconds: seconds,
                onComplete: onComplete,
                onSkip: onSkip,
              ),
              const SizedBox(height: 32),
              // Next exercise preview
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: AppTheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Up Next',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.mutedForeground,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            nextExercise,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
