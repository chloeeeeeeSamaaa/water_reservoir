import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/water_provider.dart';
import '../models/water_data_model.dart';
import '../utils/app_theme.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'ALL';

  @override
  Widget build(BuildContext context) {
    final waterProvider = context.read<WaterProvider>();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.primaryDeep,
                    AppTheme.primaryDark,
                    AppTheme.primary,
                  ],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -30,
                    right: -30,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Back button
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color:
                                        Colors.white.withValues(alpha: 0.2)),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.history_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Water History',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'All recorded water readings',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Filter chips
                          StreamBuilder<List<WaterDataModel>>(
                            stream: waterProvider.waterStream,
                            builder: (context, snapshot) {
                              final records = snapshot.data ?? [];
                              final safeCount = records
                                  .where((r) => r.status == 'SAFE')
                                  .length;
                              final unsafeCount = records
                                  .where((r) => r.status == 'UNSAFE')
                                  .length;

                              return Row(
                                children: [
                                  _HeaderFilterChip(
                                    label: 'All (${records.length})',
                                    active: _filter == 'ALL',
                                    onTap: () =>
                                        setState(() => _filter = 'ALL'),
                                  ),
                                  const SizedBox(width: 8),
                                  _HeaderFilterChip(
                                    label: 'Safe ($safeCount)',
                                    active: _filter == 'SAFE',
                                    activeColor: AppTheme.safeLight,
                                    onTap: () =>
                                        setState(() => _filter = 'SAFE'),
                                  ),
                                  const SizedBox(width: 8),
                                  _HeaderFilterChip(
                                    label: 'Unsafe ($unsafeCount)',
                                    active: _filter == 'UNSAFE',
                                    activeColor: AppTheme.unsafeLight,
                                    onTap: () =>
                                        setState(() => _filter = 'UNSAFE'),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Records List ──────────────────────────────────────
          StreamBuilder<List<WaterDataModel>>(
            stream: waterProvider.waterStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primary),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppTheme.cardBorder,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.history_rounded,
                              size: 34, color: AppTheme.textHint),
                        ),
                        const SizedBox(height: 16),
                        const Text('No records yet',
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textSecondary)),
                        const SizedBox(height: 6),
                        const Text(
                            'Water readings will appear here once added.',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppTheme.textHint)),
                      ],
                    ),
                  ),
                );
              }

              final allRecords = snapshot.data!;
              final filtered = _filter == 'ALL'
                  ? allRecords
                  : allRecords
                      .where((r) => r.status == _filter)
                      .toList();

              if (filtered.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Text(
                      'No $_filter records found',
                      style: const TextStyle(
                          fontSize: 14, color: AppTheme.textHint),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filtered[index];
                      final statusColor =
                          StatusColors.foreground(item.status);
                      final isSafe = item.status == 'SAFE';

                      return Container(
                        margin: EdgeInsets.only(
                            bottom: index == filtered.length - 1
                                ? 0
                                : 10),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.cardBorder),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  // Number badge
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: statusColor
                                          .withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(9),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '${index + 1}',
                                        style: TextStyle(
                                          color: statusColor,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                                Icons.access_time_rounded,
                                                size: 11,
                                                color: AppTheme.textHint),
                                            const SizedBox(width: 4),
                                            Text(
                                              DateFormat(
                                                      'MMM dd, yyyy • hh:mm a')
                                                  .format(item.timestamp),
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color: AppTheme.textHint,
                                                fontWeight:
                                                    FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Status badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: statusColor
                                          .withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(20),
                                      border: Border.all(
                                          color: statusColor
                                              .withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                            StatusColors.icon(
                                                item.status),
                                            color: statusColor,
                                            size: 12),
                                        const SizedBox(width: 4),
                                        Text(
                                          item.status,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),
                              const Divider(
                                  height: 1, color: AppTheme.cardBorder),
                              const SizedBox(height: 12),

                              // Parameter row
                              Row(
                                children: [
                                  _ParamChip(
                                    icon: Icons.science_rounded,
                                    label: 'pH',
                                    value: item.pH.toStringAsFixed(2),
                                    color: (item.pH < AppConstants.phMin ||
                                            item.pH > AppConstants.phMax)
                                        ? AppTheme.unsafe
                                        : AppTheme.primary,
                                    bg: AppTheme.phIconBg,
                                  ),
                                  const SizedBox(width: 8),
                                  _ParamChip(
                                    icon: Icons.water_drop_rounded,
                                    label: 'Turbidity',
                                    value:
                                        '${item.turbidity.toStringAsFixed(2)} NTU',
                                    color: item.turbidity >
                                            AppConstants.turbidityMax
                                        ? AppTheme.unsafe
                                        : const Color(0xFF00897B),
                                    bg: AppTheme.turbIconBg,
                                  ),
                                  const SizedBox(width: 8),
                                  _ParamChip(
                                    icon: Icons.thermostat_rounded,
                                    label: 'Temp',
                                    value:
                                        '${item.temperature.toStringAsFixed(1)}°C',
                                    color: AppTheme.tempWarn,
                                    bg: AppTheme.tempIconBg,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: filtered.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Header Filter Chip ───────────────────────────────────────────────────────
class _HeaderFilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color? activeColor;
  final VoidCallback onTap;

  const _HeaderFilterChip({
    required this.label,
    required this.active,
    this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = activeColor ?? Colors.white;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? c.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active
                ? c.withValues(alpha: 0.5)
                : Colors.white.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? c : Colors.white60,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ─── Param Chip ───────────────────────────────────────────────────────────────
class _ParamChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color bg;

  const _ParamChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textHint,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}