import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../theme/app_theme.dart';
import '../models/patient_case.dart';
import '../services/storage_service.dart';

class ResultScreen extends StatefulWidget {
  final PatientCase patientCase;
  const ResultScreen({super.key, required this.patientCase});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  bool _isSaved = false;
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;

  Color get _color =>
      AppTheme.treatmentColor(widget.patientCase.treatment ?? '');
  IconData get _icon =>
      AppTheme.treatmentIcon(widget.patientCase.treatment ?? '');

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this);
    _fadeAnim =
        CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _saveCase() async {
    await StorageService.saveCase(widget.patientCase);
    if (!mounted) return;
    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Case saved to Patient History!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pc = widget.patientCase;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Treatment Result'),
        leading: IconButton(
          icon: const Icon(Icons.home_rounded),
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
              context, '/patient', (_) => false),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () =>
                Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              // ══ TREATMENT BANNER ══════════════════════
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _color.withOpacity(0.18),
                      _color.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _color.withOpacity(0.35),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    // Treatment icon circle
                    Container(
                      width: 70, height: 70,
                      decoration: BoxDecoration(
                        color: _color.withOpacity(0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _color.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Icon(_icon,
                          size: 36, color: _color),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Recommended Treatment',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pc.treatment ?? 'Unknown',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _color,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 18),
                    // Confidence bar
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Confidence',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          )),
                        Text('${pc.confidence ?? 0}%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _color,
                          )),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (pc.confidence ?? 0) / 100,
                        backgroundColor: Colors.grey.shade200,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(_color),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ══ KEY FACTORS ═══════════════════════════
              _card(
                'Key Clinical Factors',
                Icons.checklist_rounded,
                Column(
                  children: (pc.keyFactors ?? [])
                      .map((f) => Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 4),
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: _color,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(f,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      height: 1.4,
                                    )),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),

              // ══ CLINICAL REASONING ════════════════════
              _card(
                'Clinical Reasoning',
                Icons.psychology_outlined,
                Text(
                  pc.reasoning ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.65,
                    color: Color(0xFF444444),
                  ),
                ),
              ),

              // ══ PATIENT SUMMARY ═══════════════════════
              _card(
                'Patient Summary',
                Icons.person_outline,
                Column(
                  children: [
                    _row('Name', pc.patientName),
                    _row('Age / Gender',
                        '${pc.age} yrs / ${pc.gender}'),
                    _row('Medical History', pc.medicalHistory),
                    _row('Pulp Vitality', pc.pulpVitality),
                    _row('Infection', pc.infectionStatus),
                    _row('Root Development', pc.rootDevelopment),
                    _row('Apical Diameter',
                        '${pc.apicalDiameter} mm'),
                    _row('Trauma', pc.traumaHistory),
                    _row('Symptoms', pc.symptoms),
                    _row('Date', _fmtDate(pc.dateCreated)),
                  ],
                ),
              ),

              // ══ X-RAY PREVIEW ════════════════════════
              // Works on both web and mobile
              if (pc.xrayBytes != null)
                _card(
                  'X-Ray Image',
                  Icons.image_outlined,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      pc.xrayBytes!,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

              const SizedBox(height: 8),

              // ══ SAVE BUTTON ═══════════════════════════
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSaved ? null : _saveCase,
                  icon: Icon(_isSaved
                      ? Icons.check_circle_rounded
                      : Icons.save_rounded),
                  label: Text(
                      _isSaved ? 'Case Saved ✓' : 'Save Case'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isSaved ? Colors.green : AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ══ NEW CASE BUTTON ════════════════════════
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamedAndRemoveUntil(
                          context, '/patient', (_) => false),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Analyze New Case'),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ── Reusable card widget ───────────────────────────────────
  Widget _card(String title, IconData icon, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primary.withOpacity(0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                  fontSize: 14,
                )),
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  // ── Summary row ────────────────────────────────────────────
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                )),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF333333),
                )),
          ),
        ],
      ),
    );
  }

  // ── Date formatter ─────────────────────────────────────────
  String _fmtDate(DateTime d) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}