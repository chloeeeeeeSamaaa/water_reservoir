import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ──────────────────────────────────────────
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
                    top: -40,
                    right: -40,
                    child: Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.05),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color:
                                      Colors.white.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: Colors.white
                                          .withValues(alpha: 0.2)),
                                ),
                                child: const Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // App logo
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.15),
                              border: Border.all(
                                  color:
                                      Colors.white.withValues(alpha: 0.3),
                                  width: 2),
                            ),
                            child: const Icon(
                              Icons.water_drop_rounded,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'AquaSafe',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Water Quality Detection System',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'v1.0.0',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                color: Colors.white.withValues(alpha: 0.55),
                                size: 13,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                AppConstants.barangayName,
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── What is this system ──────────────────────
                _AboutCard(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppTheme.primary,
                  iconBg: AppTheme.phIconBg,
                  title: 'What is Reservoir WQS?',
                  content:
                      'The Reservoir Water Quality Detection System (WQS) is a mobile application developed for ${AppConstants.barangayName}. It monitors and evaluates the quality of water sourced from the barangay reservoir in real time, helping local officials and residents detect unsafe water conditions early by measuring pH level, turbidity, and temperature.',
                ),
                const SizedBox(height: 14),

                // ── How it works ─────────────────────────────
                _AboutCard(
                  icon: Icons.settings_rounded,
                  iconColor: const Color(0xFF00897B),
                  iconBg: AppTheme.turbIconBg,
                  title: 'How It Works',
                  content:
                      'The system works in two modes:\n\n• Admin Mode — Water system operators enter pH, turbidity, and temperature readings manually (or via connected IoT sensors). The app automatically computes the water status.\n\n• User Mode — Barangay residents can view the current water quality status, parameter readings, history, and announcements in real time.',
                ),
                const SizedBox(height: 14),

                // ── Parameters explained ─────────────────────
                _AboutCard(
                  icon: Icons.science_rounded,
                  iconColor: AppTheme.primary,
                  iconBg: AppTheme.phIconBg,
                  title: 'Water Parameters Monitored',
                  child: Column(
                    children: [
                      _ParamExplain(
                        icon: Icons.science_rounded,
                        color: AppTheme.primary,
                        name: 'pH Level (6.5 – 8.5)',
                        desc:
                            'Measures acidity/alkalinity. Outside range = contaminated or corrosive water.',
                      ),
                      const SizedBox(height: 10),
                      _ParamExplain(
                        icon: Icons.water_drop_rounded,
                        color: const Color(0xFF00897B),
                        name: 'Turbidity (≤ 4.0 NTU)',
                        desc:
                            'Measures water clarity. High turbidity = possible contamination by particles.',
                      ),
                      const SizedBox(height: 10),
                      _ParamExplain(
                        icon: Icons.thermostat_rounded,
                        color: AppTheme.tempWarn,
                        name: 'Temperature (≤ 30°C)',
                        desc:
                            'High temperature promotes bacterial growth and reduces disinfection effectiveness.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ── Status logic ─────────────────────────────
                _AboutCard(
                  icon: Icons.calculate_rounded,
                  iconColor: AppTheme.tempWarn,
                  iconBg: AppTheme.tempIconBg,
                  title: 'How Status is Computed',
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.safeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.safe
                                  .withValues(alpha: 0.3)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    color: AppTheme.safe, size: 16),
                                SizedBox(width: 8),
                                Text('SAFE',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.safe)),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text(
                              'pH is between 6.5–8.5\nAND turbidity is ≤ 4.0 NTU',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.safe,
                                  height: 1.5),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.unsafeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.unsafe
                                  .withValues(alpha: 0.3)),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.warning_rounded,
                                    color: AppTheme.unsafe, size: 16),
                                SizedBox(width: 8),
                                Text('UNSAFE',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.unsafe)),
                              ],
                            ),
                            SizedBox(height: 6),
                            Text(
                              'pH < 6.5 OR pH > 8.5\nOR turbidity > 4.0 NTU',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.unsafe,
                                  height: 1.5),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ── Tech stack ───────────────────────────────
                _AboutCard(
                  icon: Icons.code_rounded,
                  iconColor: AppTheme.primary,
                  iconBg: AppTheme.phIconBg,
                  title: 'Technology Used',
                  child: Column(
                    children: [
                      _TechRow(
                        icon: Icons.phone_android_rounded,
                        name: 'Flutter 3.x',
                        desc: 'Cross-platform mobile framework',
                        color: const Color(0xFF00BCD4),
                      ),
                      const Divider(
                          height: 20, color: AppTheme.cardBorder),
                      _TechRow(
                        icon: Icons.local_fire_department_rounded,
                        name: 'Firebase (Spark)',
                        desc: 'Authentication + Firestore database',
                        color: const Color(0xFFFF6F00),
                      ),
                      const Divider(
                          height: 20, color: AppTheme.cardBorder),
                      _TechRow(
                        icon: Icons.cloud_sync_rounded,
                        name: 'Cloud Firestore',
                        desc: 'Real-time NoSQL database',
                        color: AppTheme.primary,
                      ),
                      const Divider(
                          height: 20, color: AppTheme.cardBorder),
                      _TechRow(
                        icon: Icons.lock_rounded,
                        name: 'Firebase Auth',
                        desc: 'Google + Email/Password login',
                        color: const Color(0xFF4285F4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // ── Future plans ─────────────────────────────
                _AboutCard(
                  icon: Icons.rocket_launch_rounded,
                  iconColor: AppTheme.tempWarn,
                  iconBg: AppTheme.tempIconBg,
                  title: 'Future Enhancements',
                  content:
                      '• IoT sensor integration (ESP32 / Arduino)\n• Automatic real-time sensor data upload\n• SMS/Push notification alerts\n• Water quality trend charts\n• Multi-reservoir support\n• PDF report generation',
                ),
                const SizedBox(height: 14),

                // ── Standards ────────────────────────────────
                _AboutCard(
                  icon: Icons.verified_rounded,
                  iconColor: AppTheme.safe,
                  iconBg: AppTheme.safeBg,
                  title: 'Standards & References',
                  content:
                      '• Philippine National Standards for Drinking Water (PNSDW)\n• World Health Organization (WHO) Drinking Water Guidelines\n• Department of Health (DOH) Water Safety Guidelines',
                ),

                const SizedBox(height: 24),

                // ── Footer ───────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.15)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.water_drop_rounded,
                          color: AppTheme.primary, size: 32),
                      const SizedBox(height: 10),
                      const Text(
                        'Reservoir WQS',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        AppConstants.barangayName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Developed as a capstone/thesis project\nfor barangay-level water quality monitoring.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'v1.0.0 • Powered by Firebase • Free Tier',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── About Card ───────────────────────────────────────────────────────────────
class _AboutCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String? content;
  final Widget? child;

  const _AboutCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    this.content,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppTheme.cardBorder),
          const SizedBox(height: 14),
          if (content != null)
            Text(
              content!,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          if (child != null) child!,
        ],
      ),
    );
  }
}

// ─── Param Explain ────────────────────────────────────────────────────────────
class _ParamExplain extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String name;
  final String desc;

  const _ParamExplain({
    required this.icon,
    required this.color,
    required this.name,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color)),
              const SizedBox(height: 2),
              Text(desc,
                  style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                      height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Tech Row ─────────────────────────────────────────────────────────────────
class _TechRow extends StatelessWidget {
  final IconData icon;
  final String name;
  final String desc;
  final Color color;

  const _TechRow({
    required this.icon,
    required this.name,
    required this.desc,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary)),
              Text(desc,
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textHint)),
            ],
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}