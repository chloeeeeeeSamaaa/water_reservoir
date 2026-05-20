import 'package:flutter/material.dart';
import '../models/water_data_model.dart';
import '../utils/app_theme.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import 'package:intl/intl.dart';

class WaterStatusCard extends StatelessWidget {
  final WaterDataModel data;
  const WaterStatusCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isSafe = data.status == 'SAFE';
    final statusColor = StatusColors.foreground(data.status);
    final statusBg = StatusColors.background(data.status);
    final statusLight = StatusColors.light(data.status);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: [
          // ── Status Header ──────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    StatusColors.icon(data.status),
                    color: statusColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Water Status',
                        style: TextStyle(
                          fontSize: 11,
                          color: statusColor.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        data.status,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                // Live pulse indicator
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: statusLight,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Metrics Grid ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    _MetricCard(
                      icon: Icons.science_rounded,
                      label: 'pH Level',
                      value: data.pH.toStringAsFixed(1),
                      iconBg: AppTheme.phIconBg,
                      iconColor: AppTheme.primary,
                      progress: data.pH / AppConstants.phScale,
                      progressColor: (data.pH < AppConstants.phMin ||
                              data.pH > AppConstants.phMax)
                          ? AppTheme.unsafe
                          : AppTheme.primary,
                      safeRange: '6.5 – 8.5',
                    ),
                    const SizedBox(width: 10),
                    _MetricCard(
                      icon: Icons.water_drop_rounded,
                      label: 'Turbidity',
                      value: '${data.turbidity.toStringAsFixed(1)} NTU',
                      iconBg: AppTheme.turbIconBg,
                      iconColor: const Color(0xFF00897B),
                      progress:
                          (data.turbidity / AppConstants.turbidityScale)
                              .clamp(0.0, 1.0),
                      progressColor:
                          data.turbidity > AppConstants.turbidityMax
                              ? AppTheme.unsafe
                              : const Color(0xFF00897B),
                      safeRange: '≤ 4.0 NTU',
                    ),
                    const SizedBox(width: 10),
                    _MetricCard(
                      icon: Icons.thermostat_rounded,
                      label: 'Temp',
                      value: '${data.temperature.toStringAsFixed(1)}°C',
                      iconBg: AppTheme.tempIconBg,
                      iconColor: AppTheme.tempWarn,
                      progress: (data.temperature /
                              AppConstants.temperatureScale)
                          .clamp(0.0, 1.0),
                      progressColor: AppTheme.tempWarn,
                      safeRange: '≤ 30°C',
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // ── Parameter Level Bars ────────────────────────
                _ParameterBar(
                  label: 'pH Level',
                  value: data.pH,
                  displayValue: data.pH.toStringAsFixed(1),
                  progress: data.pH / AppConstants.phScale,
                  color: (data.pH < AppConstants.phMin ||
                          data.pH > AppConstants.phMax)
                      ? AppTheme.unsafe
                      : AppTheme.primary,
                ),
                const SizedBox(height: 10),
                _ParameterBar(
                  label: 'Turbidity',
                  value: data.turbidity,
                  displayValue: '${data.turbidity.toStringAsFixed(1)} NTU',
                  progress: (data.turbidity / AppConstants.turbidityScale)
                      .clamp(0.0, 1.0),
                  color: data.turbidity > AppConstants.turbidityMax
                      ? AppTheme.unsafe
                      : const Color(0xFF00897B),
                ),
                const SizedBox(height: 10),
                _ParameterBar(
                  label: 'Temperature',
                  value: data.temperature,
                  displayValue: '${data.temperature.toStringAsFixed(1)}°C',
                  progress: (data.temperature / AppConstants.temperatureScale)
                      .clamp(0.0, 1.0),
                  color: AppTheme.tempWarn,
                ),

                const SizedBox(height: 14),

                // ── Timestamp ───────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.inputFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: AppTheme.textHint,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Last updated: ${DateFormat('MMM dd, yyyy • hh:mm a').format(data.timestamp)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textHint,
                          fontWeight: FontWeight.w500,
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
}

// ─── Metric Card ──────────────────────────────────────────────────────────────
class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconBg;
  final Color iconColor;
  final double progress;
  final Color progressColor;
  final String safeRange;

  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconBg,
    required this.iconColor,
    required this.progress,
    required this.progressColor,
    required this.safeRange,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: progressColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textHint,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: progressColor.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              safeRange,
              style: const TextStyle(
                fontSize: 8,
                color: AppTheme.textHint,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Parameter Bar ────────────────────────────────────────────────────────────
class _ParameterBar extends StatelessWidget {
  final String label;
  final double value;
  final String displayValue;
  final double progress;
  final Color color;

  const _ParameterBar({
    required this.label,
    required this.value,
    required this.displayValue,
    required this.progress,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            Text(
              displayValue,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 7,
          ),
        ),
      ],
    );
  }
}