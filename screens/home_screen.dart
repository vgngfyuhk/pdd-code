import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../models/patient_case.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<PatientCase> _recentCases = [];
  String _userName  = 'Doctor';
  String _userEmail = '';
  int _totalCases   = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final name  = await StorageService.getCurrentUserName();
    final email = await StorageService.getCurrentUserEmail();
    final cases = await StorageService.loadAllCases();
    if (mounted) {
      setState(() {
        _userName    = name ?? 'Doctor';
        _userEmail   = email ?? '';
        _recentCases = cases.take(3).toList();
        _totalCases  = cases.length;
      });
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: GoogleFonts.plusJakartaSans(color: Colors.white)),
        backgroundColor: AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppTheme.bgGrey,
      drawer: _buildDrawer(),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: AppTheme.accent,
        child: CustomScrollView(
          slivers: [
            // ── SliverAppBar ──────────────────────────────
            SliverAppBar(
              expandedHeight: 190,
              floating: false,
              pinned: true,
              backgroundColor: AppTheme.primary,
              leading: IconButton(
                icon: const Icon(Icons.menu_rounded,
                    color: Colors.white, size: 26),
                onPressed: () =>
                    _scaffoldKey.currentState?.openDrawer(),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined,
                      color: Colors.white),
                  onPressed: () => Navigator.pushNamed(
                      context, '/notifications'),
                ),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  color: AppTheme.primary,
                  child: SafeArea(
                    child: Padding(
                      padding:
                          const EdgeInsets.fromLTRB(20, 60, 20, 20),
                      child: Row(children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                                color: AppTheme.accent, width: 2.5),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: ClipOval(
                            child: Image.asset('assets/logo.png',
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Good Day,',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    color: Colors.white60,
                                  )),
                              Text('Dr. $_userName',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  )),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppTheme.accent.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: AppTheme.accent
                                          .withOpacity(0.5)),
                                ),
                                child: Text('Open Apex DSS — AI Active',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppTheme.accent,
                                      fontWeight: FontWeight.w600,
                                    )),
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
            ),

            // ── Dashboard Content ─────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Stats row
                    Row(children: [
                      Expanded(child: _statCard(
                          'Total Cases', '$_totalCases',
                          Icons.folder_special_rounded,
                          AppTheme.primary)),
                      const SizedBox(width: 12),
                      Expanded(child: _statCard(
                          'AI Analyses', '$_totalCases',
                          Icons.psychology_rounded,
                          const Color(0xFF2E7D32))),
                      const SizedBox(width: 12),
                      Expanded(child: _statCard(
                          'Recent', '${_recentCases.length}',
                          Icons.calendar_today_rounded,
                          const Color(0xFF1565C0))),
                    ]),
                    const SizedBox(height: 28),

                    // Quick Actions
                    Text('Quick Actions',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        )),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(child: _actionCard(
                          'New\nAnalysis',
                          Icons.biotech_rounded,
                          AppTheme.primary,
                          () => Navigator.pushNamed(context, '/patient'))),
                      const SizedBox(width: 12),
                      Expanded(child: _actionCard(
                          'Patient\nHistory',
                          Icons.history_rounded,
                          const Color(0xFF1565C0),
                          () => Navigator.pushNamed(context, '/history'))),
                      const SizedBox(width: 12),
                      Expanded(child: _actionCard(
                          'Decision\nTree',
                          Icons.account_tree_rounded,
                          const Color(0xFF2E7D32),
                          () => _showDecisionTree())),
                      const SizedBox(width: 12),
                      Expanded(child: _actionCard(
                          'My\nProfile',
                          Icons.person_rounded,
                          const Color(0xFFE65100),
                          () => _showProfile())),
                    ]),
                    const SizedBox(height: 28),

                    // AI Analysis big button
                    _buildAIButton(),
                    const SizedBox(height: 28),

                    // Recent Cases
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recent Cases',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                            )),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/history'),
                          child: Text('View All',
                              style: GoogleFonts.plusJakartaSans(
                                color: AppTheme.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              )),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _recentCases.isEmpty
                        ? _emptyRecentCases()
                        : Column(
                            children: _recentCases
                                .map((c) => _recentCaseCard(c))
                                .toList()),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Decision Tree bottom sheet ─────────────────────────────
  void _showDecisionTree() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, ctrl) => _DecisionTreeSheet(ctrl: ctrl),
      ),
    );
  }

  // ── Profile bottom sheet ───────────────────────────────────
  void _showProfile() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _ProfileSheet(
        userName: _userName,
        userEmail: _userEmail,
        totalCases: _totalCases,
        onLogout: () async {
          Navigator.pop(context);
          await StorageService.logout();
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
      ),
    );
  }

  // ── Drawer ─────────────────────────────────────────────────
  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
          color: AppTheme.primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                      color: AppTheme.accent, width: 2.5),
                ),
                padding: const EdgeInsets.all(8),
                child: ClipOval(
                  child: Image.asset('assets/logo.png',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high),
                ),
              ),
              const SizedBox(height: 14),
              Text('Dr. $_userName',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  )),
              const SizedBox(height: 2),
              Text(_userEmail,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white60,
                    fontSize: 13,
                  )),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppTheme.accent.withOpacity(0.5)),
                ),
                child: Text('Open Apex DSS',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppTheme.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    )),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              _drawerItem(Icons.home_rounded, 'Home', true,
                  () => Navigator.pop(context)),
              _drawerItem(Icons.person_outline_rounded, 'Profile', false, () {
                Navigator.pop(context);
                _showProfile();
              }),
              _drawerItem(Icons.assignment_outlined, 'New Case', false, () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/patient');
              }),
              _drawerItem(Icons.history_rounded, 'History', false, () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/history');
              }),
              _drawerItem(Icons.account_tree_rounded, 'Decision Tree', false,
                  () {
                Navigator.pop(context);
                _showDecisionTree();
              }),
              const Divider(height: 24, indent: 20, endIndent: 20),
              _drawerItem(Icons.lock_outline_rounded, 'Change Password', false,
                  () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/change-password');
              }),
              _drawerItem(Icons.settings_outlined, 'Settings', false, () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/settings');
              }),
              const Divider(height: 24, indent: 20, endIndent: 20),
              _drawerItem(Icons.logout_rounded, 'Logout', false, () async {
                Navigator.pop(context);
                await StorageService.logout();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              }, isLogout: true),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Open Apex DSS v2.0',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: Colors.grey[400],
              )),
        ),
      ]),
    );
  }

  Widget _drawerItem(IconData icon, String title, bool isActive,
      VoidCallback onTap,
      {bool isLogout = false}) {
    final color = isLogout
        ? Colors.red
        : isActive
            ? AppTheme.primary
            : const Color(0xFF374151);
    return ListTile(
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: isActive
              ? AppTheme.primary.withOpacity(0.1)
              : isLogout
                  ? Colors.red.withOpacity(0.08)
                  : Colors.grey.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: color,
          )),
      selected: isActive,
      selectedTileColor: AppTheme.lightPurple.withOpacity(0.5),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onTap: onTap,
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 10),
          Text(value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDark,
              )),
          Text(title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppTheme.textGrey,
                fontWeight: FontWeight.w500,
              )),
        ],
      ),
    );
  }

  Widget _actionCard(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 8),
          Text(label,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.3,
              )),
        ]),
      ),
    );
  }

  Widget _buildAIButton() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/patient'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.primary,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppTheme.buttonShadow,
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.biotech_rounded,
                color: AppTheme.accent, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Start AI Analysis',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    )),
                Text('Enter patient data for clinical decision',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.white60,
                    )),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded,
              color: AppTheme.accent, size: 18),
        ]),
      ),
    );
  }

  Widget _recentCaseCard(PatientCase pc) {
    final color = AppTheme.treatmentColor(pc.treatment ?? '');
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, '/result', arguments: pc),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(AppTheme.treatmentIcon(pc.treatment ?? ''),
                color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pc.patientName,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppTheme.textDark,
                    )),
                const SizedBox(height: 2),
                Text(pc.treatment ?? 'Unknown',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: color,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('${pc.confidence ?? 0}%',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: color,
                )),
          ),
        ]),
      ),
    );
  }

  Widget _emptyRecentCases() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(children: [
        Icon(Icons.folder_open_rounded,
            size: 52, color: AppTheme.primary.withOpacity(0.25)),
        const SizedBox(height: 12),
        Text('No cases yet',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textGrey,
            )),
        const SizedBox(height: 4),
        Text('Start your first AI analysis',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppTheme.textGrey.withOpacity(0.7),
            )),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Decision Tree Sheet
// ─────────────────────────────────────────────────────────────
class _DecisionTreeSheet extends StatelessWidget {
  final ScrollController ctrl;
  const _DecisionTreeSheet({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final nodes = [
      {
        'condition': 'Severe systemic medical condition?',
        'yes': 'Specialist Referral',
        'color': const Color(0xFF4A148C),
      },
      {
        'condition': 'Root apex fully formed (Mature)?',
        'yes': 'Root Canal Treatment',
        'color': const Color(0xFFC62828),
      },
      {
        'condition': 'Pulp is Vital?',
        'yes': 'Apexogenesis',
        'color': const Color(0xFF2E7D32),
      },
      {
        'condition': 'Infection Present or Severe?',
        'yes': 'Apexification',
        'color': const Color(0xFFE65100),
      },
      {
        'condition': 'No active infection + non-vital?',
        'yes': 'Revascularization (REP)',
        'color': const Color(0xFF1565C0),
      },
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(children: [
        const SizedBox(height: 12),
        Container(
          width: 40, height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.account_tree_rounded,
                  color: AppTheme.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Text('Clinical Decision Tree',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                )),
          ]),
        ),
        Expanded(
          child: ListView(
            controller: ctrl,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              Text(
                'The AI decision engine follows this clinical pathway:',
                style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: AppTheme.textGrey,
                    height: 1.5),
              ),
              const SizedBox(height: 20),
              ...List.generate(nodes.length, (i) {
                final n = nodes[i];
                return _treeNode(
                  step: i + 1,
                  condition: n['condition'] as String,
                  result: n['yes'] as String,
                  color: n['color'] as Color,
                  isLast: i == nodes.length - 1,
                );
              }),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: AppTheme.accent.withOpacity(0.3)),
                ),
                child: Row(children: [
                  Icon(Icons.info_outline,
                      color: AppTheme.accentDark, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This tree evaluates conditions in order. The first matching branch determines the recommended treatment.',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          color: AppTheme.textDark,
                          height: 1.5),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _treeNode({
    required int step,
    required String condition,
    required String result,
    required Color color,
    required bool isLast,
  }) {
    return Column(children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Column(children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text('$step',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  )),
            ),
          ),
          if (!isLast)
            Container(
                width: 2, height: 50, color: Colors.grey.shade200),
        ]),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(condition,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    )),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.arrow_forward_rounded,
                      size: 14, color: color),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border:
                          Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(result,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        )),
                  ),
                ]),
                if (!isLast) const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ]),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────
// Profile Sheet
// ─────────────────────────────────────────────────────────────
class _ProfileSheet extends StatelessWidget {
  final String userName;
  final String userEmail;
  final int totalCases;
  final VoidCallback onLogout;
  const _ProfileSheet({
    required this.userName,
    required this.userEmail,
    required this.totalCases,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Column(children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Avatar
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: AppTheme.primary,
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppTheme.accent, width: 3),
            ),
            child: Center(
              child: Text(
                userName.isNotEmpty
                    ? userName[0].toUpperCase()
                    : 'D',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          Text('Dr. $userName',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textDark,
              )),
          const SizedBox(height: 4),
          Text(userEmail.isEmpty ? 'Not provided' : userEmail,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: AppTheme.textGrey,
              )),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('Open Apex DSS User',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                )),
          ),
          const SizedBox(height: 28),

          // Stats
          Row(children: [
            _statTile('Total Cases', '$totalCases',
                Icons.folder_rounded),
            const SizedBox(width: 12),
            _statTile('Role', 'Dentist', Icons.medical_services_rounded),
            const SizedBox(width: 12),
            _statTile('Status', 'Active', Icons.check_circle_rounded),
          ]),
          const SizedBox(height: 28),

          // Info tiles
          _infoTile(Icons.person_outline, 'Full Name', 'Dr. $userName'),
          _infoTile(Icons.email_outlined, 'Email', userEmail.isEmpty ? 'Not provided' : userEmail),
          _infoTile(Icons.medical_services_outlined, 'Role', 'Dentist'),
          _infoTile(Icons.security_outlined, 'Account Type', 'Registered User'),
          const SizedBox(height: 24),

          // Logout button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text('Logout',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  )),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _statTile(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgGrey,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Icon(icon, color: AppTheme.primary, size: 22),
          const SizedBox(height: 6),
          Text(value,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppTheme.textDark,
              )),
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                color: AppTheme.textGrey,
              )),
        ]),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Icon(icon, size: 18, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(
            child: Text(label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppTheme.textGrey,
                ))),
        Text(value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            )),
      ]),
    );
  }
}
