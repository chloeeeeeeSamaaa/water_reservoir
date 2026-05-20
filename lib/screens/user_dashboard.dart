import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../providers/water_provider.dart';
import '../models/water_data_model.dart';
import '../models/announcement_model.dart';
import '../utils/app_theme.dart';
import '../utils/app_colors.dart';
import '../utils/constants.dart';
import '../widgets/announcement_card.dart';
import 'login_screen.dart';
import 'profile_screen.dart';
import 'history_screen.dart';
import 'about_screen.dart';
import 'dart:ui' as ui;
class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _contentController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerSlide;
  late Animation<double> _contentOpacity;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _headerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.2),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOutCubic),
    );
    _contentOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
    );

    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _contentController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    final auth = context.read<AppAuthProvider>();
    await auth.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const LoginScreen(),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();
    final waterProvider = context.read<WaterProvider>();
    final firstName = auth.user?.name.split(' ').first ?? 'User';
    final initials = auth.user?.name
            .split(' ')
            .take(2)
            .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
            .join() ??
        'U';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: CustomScrollView(
          slivers: [
            // ── Hero Header ────────────────────────────────────
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _headerOpacity,
                child: SlideTransition(
                  position: _headerSlide,
                  child: StreamBuilder<List<WaterDataModel>>(
                    stream: waterProvider.waterStream,
                    builder: (context, snapshot) {
                      final latest = snapshot.data?.isNotEmpty == true
                          ? snapshot.data!.first
                          : null;
                      final status = latest?.status ?? 'LOADING';
                      final isSafe = status == 'SAFE';
                      return _HeroHeader(
                        firstName: firstName,
                        initials: initials,
                        status: status,
                        isSafe: isSafe,
                        latest: latest,
                        onLogout: _signOut,
                      );
                    },
                  ),
                ),
              ),
            ),

            // ── Body ──────────────────────────────────────────
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _contentOpacity,
                child: SlideTransition(
                  position: _contentSlide,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Live Parameters ──────────────────
                        const _SectionHeader(
                          icon: Icons.analytics_outlined,
                          title: 'Live Parameters',
                        ),
                        const SizedBox(height: 12),

                        StreamBuilder<List<WaterDataModel>>(
                          stream: waterProvider.waterStream,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return _LoadingCard();
                            }
                            if (!snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return const _EmptyStateCard(
                                icon: Icons.water_drop_outlined,
                                title: 'No data yet',
                                subtitle:
                                    'Admin has not added water data yet.',
                              );
                            }
                            return _ParametersCard(
                                data: snapshot.data!.first);
                          },
                        ),

                        const SizedBox(height: 28),
   

// ── pH Trend Chart ───────────────────────────────────
const _SectionHeader(
  icon: Icons.show_chart_rounded,
  title: 'pH Trend',
),
const SizedBox(height: 12),

StreamBuilder<List<WaterDataModel>>(
                          stream: waterProvider.waterStream,
                          builder: (context, snapshot) {
                            if (!snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            final records =
                                snapshot.data!.reversed.toList();
                            return _PhTrendChart(records: records);
                          },
                        ),

                        const SizedBox(height: 28),

                        // ── Safety Tips ──────────────────────
                        const _SectionHeader(
                          icon: Icons.tips_and_updates_outlined,
                          title: 'Safety Tips',
                        ),
                        const SizedBox(height: 12),

                        StreamBuilder<List<WaterDataModel>>(
                          stream: waterProvider.waterStream,
                          builder: (context, snapshot) {
                            final latest =
                                snapshot.data?.isNotEmpty == true
                                    ? snapshot.data!.first
                                    : null;
                            return _SafetyTipsCard(data: latest);
                          },
                        ),

                        const SizedBox(height: 28),

                        // ── Recent History ───────────────────
                        const _SectionHeader(
                          icon: Icons.history_rounded,
                          title: 'Recent History',
                        ),
                        const SizedBox(height: 12),

                        StreamBuilder<List<WaterDataModel>>(
                          stream: waterProvider.waterStream,
                          builder: (context, snapshot) {
                            if (!snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            final records =
                                snapshot.data!.take(5).toList();
                            return _HistoryList(records: records);
                          },
                        ),

                        const SizedBox(height: 28),

                        // ── Announcements ────────────────────
                        const _SectionHeader(
                          icon: Icons.campaign_outlined,
                          title: 'Announcements',
                        ),
                        const SizedBox(height: 12),

                        StreamBuilder<List<AnnouncementModel>>(
                          stream: waterProvider.announcementStream,
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return _LoadingCard();
                            }
                            if (!snapshot.hasData ||
                                snapshot.data!.isEmpty) {
                              return const _EmptyStateCard(
                                icon: Icons.campaign_outlined,
                                title: 'No announcements',
                                subtitle:
                                    'Check back later for updates.',
                              );
                            }
                            return Column(
                              children: snapshot.data!
                                  .map((a) => AnnouncementCard(
                                      announcement: a))
                                  .toList(),
                            );
                          },
                        ),

                        const SizedBox(height: 28),

                        // ── Quick Actions ────────────────────
                        const _SectionHeader(
                          icon: Icons.apps_rounded,
                          title: 'More',
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _ActionCard(
                                icon: Icons.history_rounded,
                                label: 'Full History',
                                subtitle: 'All water records',
                                color: AppTheme.primary,
                                bg: AppTheme.phIconBg,
                                onTap: () => Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        const HistoryScreen(),
                                    transitionsBuilder:
                                        (_, animation, __, child) =>
                                            SlideTransition(
                                              position: Tween<Offset>(
                                                begin: const Offset(1, 0),
                                                end: Offset.zero,
                                              ).animate(CurvedAnimation(
                                                parent: animation,
                                                curve: Curves.easeOutCubic,
                                              )),
                                              child: child,
                                            ),
                                    transitionDuration:
                                        const Duration(milliseconds: 400),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ActionCard(
                                icon: Icons.info_outline_rounded,
                                label: 'About',
                                subtitle: 'System info',
                                color: const Color(0xFF00897B),
                                bg: AppTheme.turbIconBg,
                                onTap: () => Navigator.of(context).push(
                                  PageRouteBuilder(
                                    pageBuilder: (_, __, ___) =>
                                        const AboutScreen(),
                                    transitionsBuilder:
                                        (_, animation, __, child) =>
                                            SlideTransition(
                                              position: Tween<Offset>(
                                                begin: const Offset(1, 0),
                                                end: Offset.zero,
                                              ).animate(CurvedAnimation(
                                                parent: animation,
                                                curve: Curves.easeOutCubic,
                                              )),
                                              child: child,
                                            ),
                                    transitionDuration:
                                        const Duration(milliseconds: 400),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Action Card ──────────────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textHint,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'View',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_forward_rounded, size: 12, color: color),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hero Header ──────────────────────────────────────────────────────────────
class _HeroHeader extends StatelessWidget {
  final String firstName;
  final String initials;
  final String status;
  final bool isSafe;
  final WaterDataModel? latest;
  final VoidCallback onLogout;

  const _HeroHeader({
    required this.firstName,
    required this.initials,
    required this.status,
    required this.isSafe,
    required this.latest,
    required this.onLogout,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning 👋';
    if (hour < 17) return 'Good afternoon 👋';
    return 'Good evening 👋';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = status == 'LOADING'
        ? Colors.white60
        : (isSafe ? AppTheme.safeLight : AppTheme.unsafeLight);
    final statusBgColor = status == 'LOADING'
        ? Colors.white.withValues(alpha: 0.1)
        : (isSafe
            ? Colors.white.withValues(alpha: 0.15)
            : AppTheme.unsafeLight.withValues(alpha: 0.15));

    return Container(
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
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.03),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            firstName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          // Profile avatar button
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder: (_, __, ___) =>
                                      const ProfileScreen(),
                                  transitionsBuilder:
                                      (_, animation, __, child) =>
                                          SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(1, 0),
                                              end: Offset.zero,
                                            ).animate(CurvedAnimation(
                                              parent: animation,
                                              curve: Curves.easeOutCubic,
                                            )),
                                            child: child,
                                          ),
                                  transitionDuration:
                                      const Duration(milliseconds: 400),
                                ),
                              );
                            },
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.15),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Logout
                          GestureDetector(
                            onTap: onLogout,
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: const Icon(
                                Icons.logout_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Status card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: statusBgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            status == 'LOADING'
                                ? Icons.hourglass_empty_rounded
                                : StatusColors.icon(status),
                            color: statusColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.location_on_rounded,
                                    color: Colors.white.withValues(alpha: 0.5),
                                    size: 11,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    AppConstants.barangayName,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.5),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Water Quality Status',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                status == 'LOADING' ? 'Fetching...' : status,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              if (latest != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'Updated ${DateFormat('MMM dd • hh:mm a').format(latest!.timestamp)}',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (status != 'LOADING')
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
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
                                    color: statusColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'LIVE',
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Quick stats
                  if (latest != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _QuickStat(
                          label: 'pH',
                          value: latest!.pH.toStringAsFixed(1),
                          icon: Icons.science_rounded,
                          ok: latest!.pH >= AppConstants.phMin &&
                              latest!.pH <= AppConstants.phMax,
                        ),
                        const SizedBox(width: 10),
                        _QuickStat(
                          label: 'Turbidity',
                          value: '${latest!.turbidity.toStringAsFixed(1)} NTU',
                          icon: Icons.water_drop_rounded,
                          ok: latest!.turbidity <= AppConstants.turbidityMax,
                        ),
                        const SizedBox(width: 10),
                        _QuickStat(
                          label: 'Temp',
                          value: '${latest!.temperature.toStringAsFixed(1)}°C',
                          icon: Icons.thermostat_rounded,
                          ok: true,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Quick Stat ───────────────────────────────────────────────────────────────
class _QuickStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool ok;

  const _QuickStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.ok,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: Colors.white60),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: ok ? Colors.white : AppTheme.unsafeLight,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Parameters Card ──────────────────────────────────────────────────────────
class _ParametersCard extends StatelessWidget {
  final WaterDataModel data;
  const _ParametersCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // Metric tiles — tappable for info dialog
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showParamInfo(context, 'pH'),
                    child: _MetricTile(
                      icon: Icons.science_rounded,
                      label: 'pH Level',
                      value: data.pH.toStringAsFixed(1),
                      iconBg: AppTheme.phIconBg,
                      iconColor: AppTheme.primary,
                      progress: data.pH / AppConstants.phScale,
                      barColor: (data.pH < AppConstants.phMin ||
                              data.pH > AppConstants.phMax)
                          ? AppTheme.unsafe
                          : AppTheme.primary,
                      safeRange: '6.5–8.5',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showParamInfo(context, 'Turbidity'),
                    child: _MetricTile(
                      icon: Icons.water_drop_rounded,
                      label: 'Turbidity',
                      value: data.turbidity.toStringAsFixed(1),
                      iconBg: AppTheme.turbIconBg,
                      iconColor: const Color(0xFF00897B),
                      progress: (data.turbidity / AppConstants.turbidityScale)
                          .clamp(0.0, 1.0),
                      barColor: data.turbidity > AppConstants.turbidityMax
                          ? AppTheme.unsafe
                          : const Color(0xFF00897B),
                      safeRange: '≤4.0 NTU',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showParamInfo(context, 'Temperature'),
                    child: _MetricTile(
                      icon: Icons.thermostat_rounded,
                      label: 'Temp °C',
                      value: '${data.temperature.toStringAsFixed(1)}°',
                      iconBg: AppTheme.tempIconBg,
                      iconColor: AppTheme.tempWarn,
                      progress: (data.temperature / AppConstants.temperatureScale)
                          .clamp(0.0, 1.0),
                      barColor: AppTheme.tempWarn,
                      safeRange: '≤30°C',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Tap hint
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app_rounded,
                    size: 11, color: AppTheme.textHint),
                const SizedBox(width: 4),
                const Text(
                  'Tap any parameter to learn more',
                  style: TextStyle(fontSize: 10, color: AppTheme.textHint),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Container(height: 1, color: AppTheme.cardBorder),
            const SizedBox(height: 16),

            // Detail bars
            _DetailBar(
              label: 'pH Level',
              displayValue: data.pH.toStringAsFixed(2),
              progress: data.pH / AppConstants.phScale,
              color: (data.pH < AppConstants.phMin ||
                      data.pH > AppConstants.phMax)
                  ? AppTheme.unsafe
                  : AppTheme.primary,
              note: 'Safe: 6.5 – 8.5',
            ),
            const SizedBox(height: 12),
            _DetailBar(
              label: 'Turbidity',
              displayValue: '${data.turbidity.toStringAsFixed(2)} NTU',
              progress: (data.turbidity / AppConstants.turbidityScale)
                  .clamp(0.0, 1.0),
              color: data.turbidity > AppConstants.turbidityMax
                  ? AppTheme.unsafe
                  : const Color(0xFF00897B),
              note: 'Safe: ≤ 4.0 NTU',
            ),
            const SizedBox(height: 12),
            _DetailBar(
              label: 'Temperature',
              displayValue: '${data.temperature.toStringAsFixed(2)}°C',
              progress: (data.temperature / AppConstants.temperatureScale)
                  .clamp(0.0, 1.0),
              color: AppTheme.tempWarn,
              note: 'Threshold: ≤ 30°C',
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Metric Tile ──────────────────────────────────────────────────────────────
class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconBg;
  final Color iconColor;
  final double progress;
  final Color barColor;
  final String safeRange;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconBg,
    required this.iconColor,
    required this.progress,
    required this.barColor,
    required this.safeRange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.cardBorder),
        ),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: barColor),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                  fontSize: 9,
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: barColor.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 4),
            Text(safeRange,
                style:
                    const TextStyle(fontSize: 8, color: AppTheme.textHint),
                textAlign: TextAlign.center),
          ],
        ),
    );
  }
}

// ─── Detail Bar ───────────────────────────────────────────────────────────────
class _DetailBar extends StatelessWidget {
  final String label;
  final String displayValue;
  final double progress;
  final Color color;
  final String note;

  const _DetailBar({
    required this.label,
    required this.displayValue,
    required this.progress,
    required this.color,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary)),
            Row(
              children: [
                Text(note,
                    style: const TextStyle(
                        fontSize: 10, color: AppTheme.textHint)),
                const SizedBox(width: 8),
                Text(displayValue,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

// ─── History List ─────────────────────────────────────────────────────────────
class _HistoryList extends StatelessWidget {
  final List<WaterDataModel> records;
  const _HistoryList({required this.records});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: records.asMap().entries.map((entry) {
          final index = entry.key;
          final record = entry.value;
          final statusColor = StatusColors.foreground(record.status);
          final isLast = index == records.length - 1;

          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(StatusColors.icon(record.status),
                          color: statusColor, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'pH ${record.pH.toStringAsFixed(1)} · ${record.turbidity.toStringAsFixed(1)} NTU · ${record.temperature.toStringAsFixed(1)}°C',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('MMM dd, yyyy • hh:mm a')
                                .format(record.timestamp),
                            style: const TextStyle(
                                fontSize: 10, color: AppTheme.textHint),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: statusColor.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        record.status,
                        style: TextStyle(
                            color: statusColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Divider(
                    height: 1,
                    color: AppTheme.cardBorder,
                    indent: 16,
                    endIndent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: AppTheme.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppTheme.primary,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}

// ─── Loading Card ─────────────────────────────────────────────────────────────
class _LoadingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: const Center(
        child: CircularProgressIndicator(
            color: AppTheme.primary, strokeWidth: 2.5),
      ),
    );
  }
}

// ─── Empty State Card ─────────────────────────────────────────────────────────
class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Center(
        child: Column(
          children: [
            Icon(icon, size: 40, color: AppTheme.cardBorder),
            const SizedBox(height: 10),
            Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            Text(subtitle,
                style:
                    const TextStyle(fontSize: 12, color: AppTheme.textHint),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ─── Safety Tips Card ─────────────────────────────────────────────────────────
class _SafetyTipsCard extends StatelessWidget {
  final WaterDataModel? data;
  const _SafetyTipsCard({this.data});

  List<_Tip> _getTips() {
    if (data == null) {
      return [
        const _Tip(
          icon: Icons.water_drop_rounded,
          text: 'Waiting for water quality data...',
          color: AppTheme.primary,
        ),
      ];
    }

    final isSafe = data!.status == 'SAFE';
    final phBad =
        data!.pH < AppConstants.phMin || data!.pH > AppConstants.phMax;
    final turbBad = data!.turbidity > AppConstants.turbidityMax;

    if (isSafe) {
      return [
        const _Tip(
          icon: Icons.check_circle_rounded,
          text: 'Water is currently safe for drinking and daily use.',
          color: AppTheme.safe,
        ),
        const _Tip(
          icon: Icons.opacity_rounded,
          text: 'Continue boiling water before drinking as a precaution.',
          color: AppTheme.primary,
        ),
        const _Tip(
          icon: Icons.event_rounded,
          text: 'Check announcements regularly for updates from admin.',
          color: AppTheme.primary,
        ),
        const _Tip(
          icon: Icons.recycling_rounded,
          text: 'Conserve water — avoid unnecessary usage during peak hours.',
          color: AppTheme.primary,
        ),
      ];
    }

    final tips = <_Tip>[
      const _Tip(
        icon: Icons.warning_rounded,
        text: 'Water quality is currently UNSAFE. Avoid direct consumption.',
        color: AppTheme.unsafe,
      ),
    ];
    if (phBad) {
      tips.add(const _Tip(
        icon: Icons.science_rounded,
        text: 'pH is outside safe range. Do not drink or cook with this water.',
        color: AppTheme.unsafe,
      ));
    }
    if (turbBad) {
      tips.add(const _Tip(
        icon: Icons.water_drop_rounded,
        text: 'High turbidity detected. Water may contain harmful particles.',
        color: AppTheme.unsafe,
      ));
    }
    tips.addAll([
      const _Tip(
        icon: Icons.local_hospital_rounded,
        text: 'Use bottled water for drinking, cooking, and brushing teeth.',
        color: AppTheme.primary,
      ),
      const _Tip(
        icon: Icons.campaign_rounded,
        text: 'Contact barangay officials if the situation persists.',
        color: AppTheme.primary,
      ),
    ]);
    return tips;
  }

  @override
  Widget build(BuildContext context) {
    final tips = _getTips();
    final isSafe = data?.status == 'SAFE';
    final headerColor = data == null
        ? AppTheme.primary
        : (isSafe ? AppTheme.safe : AppTheme.unsafe);
    final headerBg = data == null
        ? AppTheme.phIconBg
        : (isSafe ? AppTheme.safeBg : AppTheme.unsafeBg);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: headerBg,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  data == null
                      ? Icons.tips_and_updates_rounded
                      : (isSafe
                          ? Icons.check_circle_rounded
                          : Icons.warning_rounded),
                  color: headerColor,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  data == null
                      ? 'Safety Tips'
                      : (isSafe
                          ? 'Water is Safe — Tips'
                          : 'Water Unsafe — Action Required'),
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: headerColor),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: tips.asMap().entries.map((entry) {
                final tip = entry.value;
                final isLast = entry.key == tips.length - 1;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: tip.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(tip.icon, color: tip.color, size: 16),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(tip.text,
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                  height: 1.5)),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tip {
  final IconData icon;
  final String text;
  final Color color;
  const _Tip({required this.icon, required this.text, required this.color});
}

// ─── Parameter Info Dialog ────────────────────────────────────────────────────
void _showParamInfo(BuildContext context, String param) {
  final Map<String, Map<String, String>> info = {
    'pH': {
      'title': 'What is pH?',
      'desc':
          'pH measures how acidic or basic water is on a scale of 0 to 14. A pH of 7 is neutral. Below 7 is acidic, above 7 is basic (alkaline).',
      'safe': '6.5 – 8.5',
      'risk':
          'Water outside this range can cause stomach irritation, damage to pipes, and may indicate contamination.',
      'source': 'Philippine National Standards for Drinking Water',
    },
    'Turbidity': {
      'title': 'What is Turbidity?',
      'desc':
          'Turbidity measures how clear the water is. It is caused by suspended particles like silt, clay, algae, or organic matter.',
      'safe': '≤ 4.0 NTU',
      'risk':
          'High turbidity can shield harmful bacteria and viruses from disinfection, making water unsafe.',
      'source': 'WHO Drinking Water Guidelines',
    },
    'Temperature': {
      'title': 'What is Water Temperature?',
      'desc':
          'Water temperature affects the growth of microorganisms and the effectiveness of disinfection chemicals.',
      'safe': '≤ 30°C',
      'risk':
          'Warm water promotes bacterial growth including E. coli and other harmful pathogens.',
      'source': 'Philippine National Standards for Drinking Water',
    },
  };

  final data = info[param]!;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.cardBorder,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(data['title']!,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary)),
          const SizedBox(height: 14),
          Text(data['desc']!,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.6)),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.safeBg,
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppTheme.safe.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppTheme.safe, size: 18),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Safe Range',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.safe,
                            fontWeight: FontWeight.w600)),
                    Text(data['safe']!,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.safe)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.unsafeBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: AppTheme.unsafe.withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.warning_rounded,
                    color: AppTheme.unsafe, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Health Risk if Exceeded',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.unsafe,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(data['risk']!,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.unsafe,
                              height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.source_rounded,
                  size: 12, color: AppTheme.textHint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Source: ${data['source']!}',
                  style: const TextStyle(
                      fontSize: 10,
                      color: AppTheme.textHint,
                      fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Got it',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    ),
  );
}

// ─── pH Trend Chart ───────────────────────────────────────────────────────────
class _PhTrendChart extends StatelessWidget {
  final List<WaterDataModel> records;
  const _PhTrendChart({required this.records});

  @override
  Widget build(BuildContext context) {
    final data = records.take(7).toList();
    final highest = data.map((r) => r.pH).reduce((a, b) => a > b ? a : b);
    final lowest = data.map((r) => r.pH).reduce((a, b) => a < b ? a : b);
    final avg = data.map((r) => r.pH).reduce((a, b) => a + b) / data.length;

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
          // ── Legend ──────────────────────────────────────
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: AppTheme.safe.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Safe zone (6.5–8.5)',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 16,
                height: 3,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'pH reading',
                style: TextStyle(
                  fontSize: 10,
                  color: AppTheme.textHint,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                'Last ${data.length} readings',
                style: const TextStyle(
                  fontSize: 10,
                  color: AppTheme.textHint,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Chart canvas ─────────────────────────────────
          SizedBox(
            height: 160,
            width: double.infinity,
            child: CustomPaint(
              painter: _PhChartPainter(records: data),
            ),
          ),

          const SizedBox(height: 10),

          // ── X-axis labels ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: data
                  .map(
                    (r) => Text(
                      DateFormat('MM/dd').format(r.timestamp),
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppTheme.textHint,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: AppTheme.cardBorder),
          const SizedBox(height: 12),

          // ── Stats row ─────────────────────────────────────
          Row(
            children: [
              _ChartStat(
                label: 'Highest',
                value: highest.toStringAsFixed(2),
                color: highest > AppConstants.phMax ||
                        highest < AppConstants.phMin
                    ? AppTheme.unsafe
                    : AppTheme.primary,
              ),
              Container(
                width: 1,
                height: 32,
                color: AppTheme.cardBorder,
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
              _ChartStat(
                label: 'Lowest',
                value: lowest.toStringAsFixed(2),
                color: lowest < AppConstants.phMin ||
                        lowest > AppConstants.phMax
                    ? AppTheme.unsafe
                    : AppTheme.primary,
              ),
              Container(
                width: 1,
                height: 32,
                color: AppTheme.cardBorder,
                margin: const EdgeInsets.symmetric(horizontal: 8),
              ),
              _ChartStat(
                label: 'Average',
                value: avg.toStringAsFixed(2),
                color: avg >= AppConstants.phMin && avg <= AppConstants.phMax
                    ? AppTheme.safe
                    : AppTheme.unsafe,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Chart Painter ────────────────────────────────────────────────────────────
class _PhChartPainter extends CustomPainter {
  final List<WaterDataModel> records;

  static const double _phMin = 0;
  static const double _phMax = 14;
  static const double _safeMin = 6.5;
  static const double _safeMax = 8.5;
  static const double _padTop = 12;
  static const double _padBot = 12;
  static const double _padRight = 28;

  const _PhChartPainter({required this.records});

  double _y(double ph, double h) {
    final ch = h - _padTop - _padBot;
    return _padTop + ch * (1 - (ph - _phMin) / (_phMax - _phMin));
  }

  double _x(int i, double w) {
    if (records.length == 1) return (w - _padRight) / 2;
    return i * (w - _padRight) / (records.length - 1);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (records.isEmpty) return;
    final w = size.width;
    final h = size.height;

    // ── Safe zone background ────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(0, _y(_safeMax, h), w - _padRight, _y(_safeMin, h)),
        const Radius.circular(4),
      ),
      Paint()
        ..color = AppTheme.safe.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill,
    );

    // ── Safe zone dashed borders ────────────────────────────
    _dash(canvas, Offset(0, _y(_safeMax, h)),
        Offset(w - _padRight, _y(_safeMax, h)),
        AppTheme.safe.withValues(alpha: 0.5));
    _dash(canvas, Offset(0, _y(_safeMin, h)),
        Offset(w - _padRight, _y(_safeMin, h)),
        AppTheme.safe.withValues(alpha: 0.5));

    // ── Points ─────────────────────────────────────────────
    final pts = List.generate(
      records.length,
      (i) => Offset(_x(i, w), _y(records[i].pH, h)),
    );

    if (pts.length == 1) {
      _dot(canvas, pts[0], records[0].pH);
      _yLabels(canvas, w, h);
      return;
    }

    // ── Gradient fill ───────────────────────────────────────
    final fillPath = Path()
      ..moveTo(pts.first.dx, h - _padBot)
      ..lineTo(pts.first.dx, pts.first.dy);

    for (int i = 0; i < pts.length - 1; i++) {
      final cpx = (pts[i].dx + pts[i + 1].dx) / 2;
      fillPath.cubicTo(
        cpx, pts[i].dy,
        cpx, pts[i + 1].dy,
        pts[i + 1].dx, pts[i + 1].dy,
      );
    }

    fillPath
      ..lineTo(pts.last.dx, h - _padBot)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppTheme.primary.withValues(alpha: 0.18),
            AppTheme.primary.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h))
        ..style = PaintingStyle.fill,
    );

    // ── Smooth curve line ───────────────────────────────────
    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final cpx = (pts[i].dx + pts[i + 1].dx) / 2;
      linePath.cubicTo(
        cpx, pts[i].dy,
        cpx, pts[i + 1].dy,
        pts[i + 1].dx, pts[i + 1].dy,
      );
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppTheme.primary
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ── Dots ────────────────────────────────────────────────
    for (int i = 0; i < pts.length; i++) {
      _dot(canvas, pts[i], records[i].pH);
    }

    // ── Y labels ────────────────────────────────────────────
    _yLabels(canvas, w, h);
  }

  void _dot(Canvas canvas, Offset pt, double ph) {
    final safe = ph >= _safeMin && ph <= _safeMax;
    final color = safe ? AppTheme.primary : AppTheme.unsafe;
    canvas.drawCircle(pt, 6,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill);
    canvas.drawCircle(pt, 4,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill);
  }

  void _yLabels(Canvas canvas, double w, double h) {
    for (final val in [0.0, 6.5, 8.5, 14.0]) {
      final isSafe = val == 6.5 || val == 8.5;
      final tp = TextPainter(
        text: TextSpan(
          text: val.toStringAsFixed(1),
          style: TextStyle(
            color: isSafe
                ? AppTheme.safe.withValues(alpha: 0.9)
                : AppTheme.textHint,
            fontSize: 8,
            fontWeight:
                isSafe ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
       textDirection: ui.TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(w - _padRight + 4, _y(val, h) - tp.height / 2),
      );
    }
  }

  void _dash(Canvas canvas, Offset a, Offset b, Color color) {
    const dash = 5.0;
    const gap = 3.0;
    final total = (b - a).distance;
    final dir = (b - a) / total;
    double dist = 0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    while (dist < total) {
      canvas.drawLine(
        a + dir * dist,
        a + dir * (dist + dash).clamp(0.0, total),
        paint,
      );
      dist += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _PhChartPainter old) =>
      old.records != records;
}

// ─── Chart Stat ───────────────────────────────────────────────────────────────
class _ChartStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ChartStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppTheme.textHint,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}