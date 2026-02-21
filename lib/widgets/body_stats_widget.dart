import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/body_stats.dart';
import '../providers/workout_provider.dart';
import '../utils/constants.dart';

class BodyStatsWidget extends StatelessWidget {
  final VoidCallback? onAddEntry;

  const BodyStatsWidget({
    super.key,
    this.onAddEntry,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        final latest = provider.latestBodyStats;
        final weightHistory = provider.getWeightHistory(days: 30);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.monitor_weight, color: AppTheme.accent, size: 24),
                      const SizedBox(width: 8),
                      const Text(
                        'Body Stats',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.foreground,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: onAddEntry ?? () => _showAddBodyStatsDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppTheme.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'Log',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (latest != null) ...[
                // Current stats
                Row(
                  children: [
                    if (latest.weight != null)
                      _buildStatItem('Weight', '${latest.weight}', 'kg'),
                    if (latest.bodyFat != null) ...[
                      const SizedBox(width: 20),
                      _buildStatItem('Body Fat', '${latest.bodyFat}', '%'),
                    ],
                  ],
                ),
                if (weightHistory.length > 1) ...[
                  const SizedBox(height: 20),
                  // Mini chart
                  SizedBox(
                    height: 100,
                    child: _buildMiniChart(weightHistory),
                  ),
                ],
              ] else ...[
                Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.scale,
                        size: 48,
                        color: AppTheme.mutedForeground.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No body stats yet',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tap + to log your first entry',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(String label, String value, String unit) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.secondary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.mutedForeground,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.mutedForeground,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniChart(List<Map<String, dynamic>> data) {
    return CustomPaint(
      painter: _MiniChartPainter(data),
      size: const Size(double.infinity, 100),
    );
  }

  void _showAddBodyStatsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _AddBodyStatsSheet(),
    );
  }
}

class _MiniChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;

  _MiniChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = AppTheme.primary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = AppTheme.primary.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    final weights = data.map((d) => (d['weight'] as num).toDouble()).toList();
    final minWeight = weights.reduce((a, b) => a < b ? a : b) * 0.98;
    final maxWeight = weights.reduce((a, b) => a > b ? a : b) * 1.02;
    final range = maxWeight - minWeight;

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height -
          ((weights[i] - minWeight) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw dots
    final dotPaint = Paint()
      ..color = AppTheme.primary
      ..style = PaintingStyle.fill;

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height -
          ((weights[i] - minWeight) / range) * size.height;
      canvas.drawCircle(Offset(x, y), 3, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _AddBodyStatsSheet extends StatefulWidget {
  const _AddBodyStatsSheet();

  @override
  State<_AddBodyStatsSheet> createState() => _AddBodyStatsSheetState();
}

class _AddBodyStatsSheetState extends State<_AddBodyStatsSheet> {
  double _weight = 70.0;
  double _bodyFat = 15.0;
  bool _includeBodyFat = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Log Body Stats',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.foreground,
            ),
          ),
          const SizedBox(height: 24),
          // Weight
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Weight (kg)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.foreground,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => setState(() => _weight = (_weight - 0.5).clamp(30, 300)),
                icon: const Icon(Icons.remove_circle_outline),
                color: AppTheme.primary,
                iconSize: 36,
              ),
              const SizedBox(width: 16),
              Text(
                _weight.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.foreground,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'kg',
                style: TextStyle(
                  fontSize: 20,
                  color: AppTheme.mutedForeground,
                ),
              ),
              const SizedBox(width: 16),
              IconButton(
                onPressed: () => setState(() => _weight = (_weight + 0.5).clamp(30, 300)),
                icon: const Icon(Icons.add_circle_outline),
                color: AppTheme.primary,
                iconSize: 36,
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Body fat toggle
          GestureDetector(
            onTap: () => setState(() => _includeBodyFat = !_includeBodyFat),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.secondary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _includeBodyFat ? Icons.check_box : Icons.check_box_outline_blank,
                    color: _includeBodyFat ? AppTheme.primary : AppTheme.mutedForeground,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Include Body Fat %',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.foreground,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_includeBodyFat) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => setState(() => _bodyFat = (_bodyFat - 0.5).clamp(3, 50)),
                  icon: const Icon(Icons.remove_circle_outline),
                  color: AppTheme.accent,
                  iconSize: 32,
                ),
                const SizedBox(width: 16),
                Text(
                  _bodyFat.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.foreground,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  '%',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.mutedForeground,
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: () => setState(() => _bodyFat = (_bodyFat + 0.5).clamp(3, 50)),
                  icon: const Icon(Icons.add_circle_outline),
                  color: AppTheme.accent,
                  iconSize: 32,
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveStats,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveStats() {
    final provider = context.read<WorkoutProvider>();
    final stats = BodyStats(
      date: DateTime.now(),
      weight: _weight,
      bodyFat: _includeBodyFat ? _bodyFat : null,
    );
    provider.addBodyStatsEntry(stats);
    Navigator.pop(context);
  }
}
