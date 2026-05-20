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
import 'login_screen.dart';
import 'profile_screen.dart';
import 'about_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _headerController;
  late AnimationController _contentController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerSlide;
  late Animation<double> _contentOpacity;
  late Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
    _tabController.dispose();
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
    final initials = auth.user?.name
            .split(' ')
            .take(2)
            .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
            .join() ??
        'A';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _headerOpacity,
                child: SlideTransition(
                  position: _headerSlide,
                  child: _AdminHeader(
                    auth: auth,
                    initials: initials,
                    waterProvider: waterProvider,
                    tabController: _tabController,
                    onLogout: _signOut,
                  ),
                ),
              ),
            ),
          ],
          body: FadeTransition(
            opacity: _contentOpacity,
            child: SlideTransition(
              position: _contentSlide,
              child: TabBarView(
                controller: _tabController,
                children: const [
                  _AddDataTab(),
                  _RecordsTab(),
                  _AnnouncementsTab(),
                  _UsersTab(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Admin Header ─────────────────────────────────────────────────────────────
class _AdminHeader extends StatelessWidget {
  final AppAuthProvider auth;
  final String initials;
  final WaterProvider waterProvider;
  final TabController tabController;
  final VoidCallback onLogout;

  const _AdminHeader({
    required this.auth,
    required this.initials,
    required this.waterProvider,
    required this.tabController,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryDeep,
            AppTheme.primaryDark,
            Color(0xFF283593),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          Positioned(
            bottom: 60,
            left: -40,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.03),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top Row ──────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left side — shrinks if name is long
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: AppTheme.safeLight,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'ADMIN PANEL',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              auth.user?.name ?? 'Admin',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis, // ← prevents overflow
                            ),
                            Text(
                              auth.user?.email ?? '',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis, // ← prevents overflow
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Right side — fixed width buttons
                      // Right side — fixed width buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Avatar — tappable → Profile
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
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.15),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // About button
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(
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
                              );
                            },
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Logout
                          GestureDetector(
                            onTap: onLogout,
                            child: Container(
                              width: 38,
                              height: 38,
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
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ── Stats Row ─────────────────────────────────
                  StreamBuilder<List<WaterDataModel>>(
                    stream: waterProvider.waterStream,
                    builder: (context, snapshot) {
                      final records = snapshot.data ?? [];
                      final safeCount =
                          records.where((r) => r.status == 'SAFE').length;
                      final unsafeCount =
                          records.where((r) => r.status == 'UNSAFE').length;
                      final total = records.length;

                      return Row(
                        children: [
                          _StatChip(
                            label: 'Total Records',
                            value: total.toString(),
                            icon: Icons.list_alt_rounded,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 10),
                          _StatChip(
                            label: 'Safe',
                            value: safeCount.toString(),
                            icon: Icons.check_circle_rounded,
                            color: AppTheme.safeLight,
                          ),
                          const SizedBox(width: 10),
                          _StatChip(
                            label: 'Unsafe',
                            value: unsafeCount.toString(),
                            icon: Icons.warning_rounded,
                            color: AppTheme.unsafeLight,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // ── Tab Bar ───────────────────────────────────
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                    ),
                    child: // Replace entire TabBar widget:
                        TabBar(
                      controller: tabController,
                      indicator: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      padding: const EdgeInsets.all(4),
                      labelPadding: EdgeInsets.zero,
                      tabs: const [
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_circle_outline_rounded, size: 13),
                              SizedBox(width: 3),
                              Text('Add', style: TextStyle(fontSize: 9)),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.list_alt_rounded, size: 13),
                              SizedBox(width: 3),
                              Text('Records', style: TextStyle(fontSize: 9)),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.campaign_rounded, size: 13),
                              SizedBox(width: 3),
                              Text('Announce', style: TextStyle(fontSize: 9)),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_rounded, size: 13),
                              SizedBox(width: 3),
                              Text('Users', style: TextStyle(fontSize: 9)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stat Chip ────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── TAB 1: Add Data ──────────────────────────────────────────────────────────
class _AddDataTab extends StatefulWidget {
  const _AddDataTab();

  @override
  State<_AddDataTab> createState() => _AddDataTabState();
}

class _AddDataTabState extends State<_AddDataTab> {
  final _formKey = GlobalKey<FormState>();
  final _phController = TextEditingController();
  final _turbidityController = TextEditingController();
  final _tempController = TextEditingController();
  String? _previewStatus;
  double _phProgress = 0;
  double _turbProgress = 0;
  double _tempProgress = 0;

  @override
  void dispose() {
    _phController.dispose();
    _turbidityController.dispose();
    _tempController.dispose();
    super.dispose();
  }

  void _updatePreview() {
    final ph = double.tryParse(_phController.text);
    final turb = double.tryParse(_turbidityController.text);
    final temp = double.tryParse(_tempController.text);

    setState(() {
      _phProgress =
          ph != null ? (ph / AppConstants.phScale).clamp(0.0, 1.0) : 0;
      _turbProgress = turb != null
          ? (turb / AppConstants.turbidityScale).clamp(0.0, 1.0)
          : 0;
      _tempProgress = temp != null
          ? (temp / AppConstants.temperatureScale).clamp(0.0, 1.0)
          : 0;

      if (ph != null && turb != null) {
        final provider = context.read<WaterProvider>();
        _previewStatus = provider.computeStatus(pH: ph, turbidity: turb);
      } else {
        _previewStatus = null;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<WaterProvider>();
    final success = await provider.addWaterData(
      pH: double.parse(_phController.text),
      turbidity: double.parse(_turbidityController.text),
      temperature: double.parse(_tempController.text),
    );
    if (success && mounted) {
      _phController.clear();
      _turbidityController.clear();
      _tempController.clear();
      setState(() {
        _previewStatus = null;
        _phProgress = 0;
        _turbProgress = 0;
        _tempProgress = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text(
                'Water data saved successfully!',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          backgroundColor: AppTheme.safe,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Status Preview Banner ───────────────────────────
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: _previewStatus != null
                  ? _StatusPreviewBanner(status: _previewStatus!)
                  : _GuideBanner(),
            ),

            const SizedBox(height: 20),

            // ── Input Card ──────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.edit_note_rounded,
                            color: AppTheme.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'WATER PARAMETERS',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primary,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // pH
                    _InputWithBar(
                      controller: _phController,
                      label: 'pH Level',
                      hint: 'e.g. 7.2',
                      icon: Icons.science_rounded,
                      iconBg: AppTheme.phIconBg,
                      iconColor: AppTheme.primary,
                      helperText: 'Safe range: 6.5 – 8.5',
                      progress: _phProgress,
                      // FIXED
                      barColor: (_phController.text.isNotEmpty &&
                              ((double.tryParse(_phController.text) ?? 0) >
                                      AppConstants.phMin ||
                                  (double.tryParse(_phController.text) ?? 0) >
                                      AppConstants.phMax))
                          ? AppTheme.unsafe
                          : AppTheme.primary,
                      onChanged: (_) => _updatePreview(),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'pH is required';
                        }
                        final v = double.tryParse(val);
                        if (v == null) return 'Enter a valid number';
                        if (v < 0 || v > 14) return 'pH must be 0–14';
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Turbidity
                    _InputWithBar(
                      controller: _turbidityController,
                      label: 'Turbidity (NTU)',
                      hint: 'e.g. 2.5',
                      icon: Icons.water_drop_rounded,
                      iconBg: AppTheme.turbIconBg,
                      iconColor: const Color(0xFF00897B),
                      helperText: 'Safe range: ≤ 4.0 NTU',
                      progress: _turbProgress,
                      barColor:
                          (double.tryParse(_turbidityController.text) ?? 0) >
                                  AppConstants.turbidityMax
                              ? AppTheme.unsafe
                              : const Color(0xFF00897B),
                      onChanged: (_) => _updatePreview(),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Turbidity is required';
                        }
                        final v = double.tryParse(val);
                        if (v == null) return 'Enter a valid number';
                        if (v < 0) return 'Must be positive';
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Temperature
                    _InputWithBar(
                      controller: _tempController,
                      label: 'Temperature (°C)',
                      hint: 'e.g. 25.0',
                      icon: Icons.thermostat_rounded,
                      iconBg: AppTheme.tempIconBg,
                      iconColor: AppTheme.tempWarn,
                      helperText: 'Threshold: ≤ 30°C',
                      progress: _tempProgress,
                      barColor: AppTheme.tempWarn,
                      onChanged: (_) => _updatePreview(),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Temperature is required';
                        }
                        final v = double.tryParse(val);
                        if (v == null) return 'Enter a valid number';
                        return null;
                      },
                    ),

                    const SizedBox(height: 24),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: water.isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: water.isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.save_rounded, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Save Water Data',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ── Thresholds Reference Card ────────────────────────
            _ThresholdsCard(),
          ],
        ),
      ),
    );
  }
}

// ─── Status Preview Banner ────────────────────────────────────────────────────
class _StatusPreviewBanner extends StatelessWidget {
  final String status;
  const _StatusPreviewBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    final isSafe = status == 'SAFE';
    final color = isSafe ? AppTheme.safe : AppTheme.unsafe;
    final bg = isSafe ? AppTheme.safeBg : AppTheme.unsafeBg;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(StatusColors.icon(status), color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Computed Status',
                style: TextStyle(
                  fontSize: 11,
                  color: color.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                status,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: color,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Text(
              isSafe ? 'Within limits' : 'Exceeds limits',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Guide Banner ─────────────────────────────────────────────────────────────
class _GuideBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: AppTheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enter water parameters',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Status will be auto-computed as you type.',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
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

// ─── Input With Bar ───────────────────────────────────────────────────────────
class _InputWithBar extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String helperText;
  final double progress;
  final Color barColor;
  final void Function(String) onChanged;
  final String? Function(String?) validator;

  const _InputWithBar({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.helperText,
    required this.progress,
    required this.barColor,
    required this.onChanged,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: onChanged,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            helperText: helperText,
            prefixIcon: Container(
              margin: const EdgeInsets.all(10),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
          ),
          validator: validator,
        ),
        if (progress > 0) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: barColor.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
              minHeight: 5,
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Thresholds Card ──────────────────────────────────────────────────────────
class _ThresholdsCard extends StatelessWidget {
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
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.rule_rounded,
                  color: AppTheme.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'SAFE THRESHOLDS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _ThresholdRow(
            icon: Icons.science_rounded,
            iconBg: AppTheme.phIconBg,
            iconColor: AppTheme.primary,
            label: 'pH Level',
            range: '6.5 – 8.5',
            note: 'Neutral range for safe drinking water',
          ),
          const Divider(height: 20, color: AppTheme.cardBorder),
          const _ThresholdRow(
            icon: Icons.water_drop_rounded,
            iconBg: AppTheme.turbIconBg,
            iconColor: Color(0xFF00897B),
            label: 'Turbidity',
            range: '≤ 4.0 NTU',
            note: 'Nephelometric turbidity units',
          ),
          const Divider(height: 20, color: AppTheme.cardBorder),
          const _ThresholdRow(
            icon: Icons.thermostat_rounded,
            iconBg: AppTheme.tempIconBg,
            iconColor: AppTheme.tempWarn,
            label: 'Temperature',
            range: '≤ 30°C',
            note: 'Maximum safe temperature',
          ),
        ],
      ),
    );
  }
}

class _ThresholdRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String range;
  final String note;

  const _ThresholdRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.range,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                note,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textHint,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppTheme.safeBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.safe.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            range,
            style: const TextStyle(
              color: AppTheme.safe,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── TAB 2: Records ───────────────────────────────────────────────────────────
// ─── TAB 2: Records ───────────────────────────────────────────────────────────
class _RecordsTab extends StatefulWidget {
  const _RecordsTab();

  @override
  State<_RecordsTab> createState() => _RecordsTabState();
}

class _RecordsTabState extends State<_RecordsTab> {
  String _filter = 'ALL';

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded,
                color: AppTheme.unsafe, size: 22),
            SizedBox(width: 10),
            Text(
              'Delete Record',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete this water record? This cannot be undone.',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<WaterProvider>();
              await provider.deleteWaterData(id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text('Record deleted',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    backgroundColor: AppTheme.unsafe,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.unsafe,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              minimumSize: const Size(80, 36),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waterProvider = context.read<WaterProvider>();

    return StreamBuilder<List<WaterDataModel>>(
      stream: waterProvider.waterStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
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
                  child: const Icon(Icons.water_drop_outlined,
                      size: 34, color: AppTheme.textHint),
                ),
                const SizedBox(height: 16),
                const Text('No records yet',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary)),
                const SizedBox(height: 6),
                const Text('Add water data from the Add Data tab',
                    style: TextStyle(fontSize: 13, color: AppTheme.textHint)),
              ],
            ),
          );
        }

        final allRecords = snapshot.data!;
        final safeCount = allRecords.where((r) => r.status == 'SAFE').length;
        final unsafeCount =
            allRecords.where((r) => r.status == 'UNSAFE').length;

        // ── Compute averages ──
        final avgPh = allRecords.isEmpty
            ? 0.0
            : allRecords.map((r) => r.pH).reduce((a, b) => a + b) /
                allRecords.length;
        final avgTurb = allRecords.isEmpty
            ? 0.0
            : allRecords.map((r) => r.turbidity).reduce((a, b) => a + b) /
                allRecords.length;
        final avgTemp = allRecords.isEmpty
            ? 0.0
            : allRecords.map((r) => r.temperature).reduce((a, b) => a + b) /
                allRecords.length;

        // ── Apply filter ──
        final filtered = _filter == 'ALL'
            ? allRecords
            : allRecords.where((r) => r.status == _filter).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // ── Summary Boxes ────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _SummaryBox(
                    label: 'Safe',
                    count: safeCount,
                    color: AppTheme.safe,
                    bg: AppTheme.safeBg,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryBox(
                    label: 'Unsafe',
                    count: unsafeCount,
                    color: AppTheme.unsafe,
                    bg: AppTheme.unsafeBg,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // ── Averages Card ────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.bar_chart_rounded,
                            size: 15, color: AppTheme.primary),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'AVERAGES',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Based on ${allRecords.length} records',
                        style: const TextStyle(
                            fontSize: 10, color: AppTheme.textHint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _AvgChip(
                        label: 'Avg pH',
                        value: avgPh.toStringAsFixed(2),
                        icon: Icons.science_rounded,
                        color: (avgPh < AppConstants.phMin ||
                                avgPh > AppConstants.phMax)
                            ? AppTheme.unsafe
                            : AppTheme.primary,
                        bg: AppTheme.phIconBg,
                      ),
                      const SizedBox(width: 8),
                      _AvgChip(
                        label: 'Avg Turb',
                        value: '${avgTurb.toStringAsFixed(2)} NTU',
                        icon: Icons.water_drop_rounded,
                        color: avgTurb > AppConstants.turbidityMax
                            ? AppTheme.unsafe
                            : const Color(0xFF00897B),
                        bg: AppTheme.turbIconBg,
                      ),
                      const SizedBox(width: 8),
                      _AvgChip(
                        label: 'Avg Temp',
                        value: '${avgTemp.toStringAsFixed(1)}°C',
                        icon: Icons.thermostat_rounded,
                        color: AppTheme.tempWarn,
                        bg: AppTheme.tempIconBg,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ── Filter Bar ───────────────────────────────────
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.history_rounded,
                      size: 15, color: AppTheme.primary),
                ),
                const SizedBox(width: 8),
                const Text(
                  'ALL RECORDS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                // Filter chips
                _FilterChip(
                  label: 'All',
                  active: _filter == 'ALL',
                  onTap: () => setState(() => _filter = 'ALL'),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Safe',
                  active: _filter == 'SAFE',
                  color: AppTheme.safe,
                  onTap: () => setState(() => _filter = 'SAFE'),
                ),
                const SizedBox(width: 6),
                _FilterChip(
                  label: 'Unsafe',
                  active: _filter == 'UNSAFE',
                  color: AppTheme.unsafe,
                  onTap: () => setState(() => _filter = 'UNSAFE'),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // ── Record count after filter ────────────────────
            if (_filter != 'ALL')
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'Showing ${filtered.length} ${_filter.toLowerCase()} records',
                  style:
                      const TextStyle(fontSize: 11, color: AppTheme.textHint),
                ),
              ),

            // ── Records List ─────────────────────────────────
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.cardBorder),
                ),
                child: Center(
                  child: Text(
                    'No $_filter records found',
                    style:
                        const TextStyle(fontSize: 13, color: AppTheme.textHint),
                  ),
                ),
              )
            else
              ...filtered.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final statusColor = StatusColors.foreground(item.status);
                final isLast = index == filtered.length - 1;

                return Container(
                  margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        // Index badge
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(9),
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

                        // Data
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _MiniStat(
                                    label: 'pH',
                                    value: item.pH.toStringAsFixed(1),
                                    ok: item.pH >= AppConstants.phMin &&
                                        item.pH <= AppConstants.phMax,
                                  ),
                                  const SizedBox(width: 6),
                                  _MiniStat(
                                    label: 'NTU',
                                    value: item.turbidity.toStringAsFixed(1),
                                    ok: item.turbidity <=
                                        AppConstants.turbidityMax,
                                  ),
                                  const SizedBox(width: 6),
                                  _MiniStat(
                                    label: '°C',
                                    value: item.temperature.toStringAsFixed(1),
                                    ok: true,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.access_time_rounded,
                                      size: 11, color: AppTheme.textHint),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('MMM dd, yyyy • hh:mm a')
                                        .format(item.timestamp),
                                    style: const TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.textHint,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: statusColor.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            item.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Delete button
                        GestureDetector(
                          onTap: () => item.id != null
                              ? _confirmDelete(context, item.id!)
                              : null,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AppTheme.unsafe.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: AppTheme.unsafe.withValues(alpha: 0.2),
                              ),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppTheme.unsafe,
                              size: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        );
      },
    );
  }
}

// ─── Filter Chip ──────────────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color? color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppTheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? c.withValues(alpha: 0.12) : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? c.withValues(alpha: 0.4) : AppTheme.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? c : AppTheme.textHint,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

// ─── Avg Chip ─────────────────────────────────────────────────────────────────
class _AvgChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;

  const _AvgChip({
    required this.label,
    required this.value,
    required this.icon,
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
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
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

// ─── Mini Stat ────────────────────────────────────────────────────────────────
class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final bool ok;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.ok,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: value,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: ok ? AppTheme.textPrimary : AppTheme.unsafe,
              ),
            ),
            TextSpan(
              text: ' $label',
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textHint,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;

  const _SummaryBox({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                'Records',
                style: TextStyle(
                  fontSize: 11,
                  color: color.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── TAB 3: Announcements ─────────────────────────────────────────────────────
class _AnnouncementsTab extends StatefulWidget {
  const _AnnouncementsTab();

  @override
  State<_AnnouncementsTab> createState() => _AnnouncementsTabState();
}

class _AnnouncementsTabState extends State<_AnnouncementsTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<WaterProvider>();
    final success = await provider.addAnnouncement(
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
    );
    if (success && mounted) {
      _titleController.clear();
      _messageController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              SizedBox(width: 10),
              Text('Announcement posted!',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  void _confirmDeleteAnnouncement(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.delete_outline_rounded,
                color: AppTheme.unsafe, size: 22),
            SizedBox(width: 10),
            Text(
              'Delete Announcement',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete this announcement? This cannot be undone.',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<WaterProvider>();
              await provider.deleteAnnouncement(id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text('Announcement deleted',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    backgroundColor: AppTheme.unsafe,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(16),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.unsafe,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              minimumSize: const Size(80, 36),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final water = context.watch<WaterProvider>();
    final waterProvider = context.read<WaterProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
        children: [
          // ── Post Form ─────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.cardBorder),
            ),
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.campaign_rounded,
                            color: AppTheme.primary, size: 17),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'POST ANNOUNCEMENT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(
                      labelText: 'Announcement title',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (val) =>
                        val == null || val.isEmpty ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _messageController,
                    maxLines: 4,
                    style: const TextStyle(
                        color: AppTheme.textPrimary, fontSize: 14),
                    decoration: const InputDecoration(
                      labelText: 'Message',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 60),
                        child: Icon(Icons.message_rounded),
                      ),
                    ),
                    validator: (val) => val == null || val.isEmpty
                        ? 'Message is required'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: water.isLoading ? null : _post,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: water.isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.send_rounded, size: 18),
                                SizedBox(width: 8),
                                Text('Post Announcement',
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.3)),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Posted Announcements ──────────────────────────
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.history_rounded,
                    size: 15, color: AppTheme.primary),
              ),
              const SizedBox(width: 10),
              const Text(
                'POSTED ANNOUNCEMENTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          StreamBuilder<List<AnnouncementModel>>(
            stream: waterProvider.announcementStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(color: AppTheme.primary),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.cardBorder),
                  ),
                  child: const Center(
                    child: Column(
                      children: [
                        Icon(Icons.campaign_outlined,
                            size: 40, color: AppTheme.cardBorder),
                        SizedBox(height: 10),
                        Text('No announcements yet',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: snapshot.data!.map((a) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.cardBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Icon
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.campaign_rounded,
                              color: AppTheme.primary, size: 22),
                        ),
                        const SizedBox(width: 14),

                        // Content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.title,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                a.message,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.access_time_rounded,
                                      size: 11, color: AppTheme.textHint),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('MMM dd, yyyy')
                                        .format(a.createdAt),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textHint,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Delete button
                        GestureDetector(
                          onTap: () => a.id != null
                              ? _confirmDeleteAnnouncement(context, a.id!)
                              : null,
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppTheme.unsafe.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color:
                                      AppTheme.unsafe.withValues(alpha: 0.2)),
                            ),
                            child: const Icon(Icons.delete_outline_rounded,
                                color: AppTheme.unsafe, size: 16),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── TAB 4: Users ─────────────────────────────────────────────────────────────
class _UsersTab extends StatelessWidget {
  const _UsersTab();

  @override
  Widget build(BuildContext context) {
    final waterProvider = context.read<WaterProvider>();

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: waterProvider.usersStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppTheme.primary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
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
                  child: const Icon(Icons.people_outline_rounded,
                      size: 34, color: AppTheme.textHint),
                ),
                const SizedBox(height: 16),
                const Text('No users found',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textSecondary)),
              ],
            ),
          );
        }

        final users = snapshot.data!;
        final adminCount = users.where((u) => u['role'] == 'admin').length;
        final userCount = users.where((u) => u['role'] == 'user').length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // ── User Summary ─────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.people_rounded,
                            color: AppTheme.primary, size: 20),
                        const SizedBox(height: 8),
                        Text(
                          users.length.toString(),
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primary,
                          ),
                        ),
                        const Text('Total Users',
                            style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.safeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.safe.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.shield_rounded,
                                color: AppTheme.safe, size: 16),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(adminCount.toString(),
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.safe)),
                                const Text('Admins',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.safe,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.phIconBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.primary.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.person_rounded,
                                color: AppTheme.primary, size: 16),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(userCount.toString(),
                                    style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.primary)),
                                const Text('Regular Users',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Users List Header ─────────────────────────────
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.people_rounded,
                      size: 15, color: AppTheme.primary),
                ),
                const SizedBox(width: 8),
                const Text(
                  'REGISTERED USERS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                Text(
                  '${users.length} total',
                  style:
                      const TextStyle(fontSize: 11, color: AppTheme.textHint),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ── Users List ────────────────────────────────────
            ...users.asMap().entries.map((entry) {
              final index = entry.key;
              final user = entry.value;
              final isAdmin = user['role'] == 'admin';
              final name = user['name'] ?? 'Unknown';
              final email = user['email'] ?? '';
              final role = user['role'] ?? 'user';
              final createdAt = user['createdAt'];
              final isLast = index == users.length - 1;

              // Get initials
              final initials = name
                  .toString()
                  .split(' ')
                  .take(2)
                  .map((e) => e.isNotEmpty ? e[0].toUpperCase() : '')
                  .join();

              return Container(
                margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isAdmin
                        ? AppTheme.safe.withValues(alpha: 0.3)
                        : AppTheme.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isAdmin
                            ? AppTheme.safe.withValues(alpha: 0.12)
                            : AppTheme.primary.withValues(alpha: 0.1),
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isAdmin ? AppTheme.safe : AppTheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Role badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: isAdmin
                                      ? AppTheme.safeBg
                                      : AppTheme.phIconBg,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isAdmin
                                        ? AppTheme.safe.withValues(alpha: 0.3)
                                        : AppTheme.primary
                                            .withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isAdmin
                                          ? Icons.shield_rounded
                                          : Icons.person_rounded,
                                      size: 10,
                                      color: isAdmin
                                          ? AppTheme.safe
                                          : AppTheme.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      role.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: isAdmin
                                            ? AppTheme.safe
                                            : AppTheme.primary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (createdAt != null) ...[
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded,
                                    size: 10, color: AppTheme.textHint),
                                const SizedBox(width: 4),
                                Text(
                                  'Joined ${DateFormat('MMM dd, yyyy').format((createdAt).toDate())}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.textHint,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
