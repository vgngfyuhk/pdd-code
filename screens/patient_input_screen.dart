import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../models/patient_case.dart';

class PatientInputScreen extends StatefulWidget {
  const PatientInputScreen({super.key});

  @override
  State<PatientInputScreen> createState() =>
      _PatientInputScreenState();
}

class _PatientInputScreenState extends State<PatientInputScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _ageCtrl      = TextEditingController();
  final _diameterCtrl = TextEditingController();

  String _gender          = 'Male';
  String _medicalHistory  = 'None';
  String _pulpVitality    = 'Vital';
  String _infectionStatus = 'Absent';
  String _traumaHistory   = 'No trauma';
  String _rootDevelopment = 'Immature';

  final Set<String> _selectedSymptoms = {'No symptoms'};

  XFile? _xrayImage;
  Uint8List? _xrayBytes;
  final _picker = ImagePicker();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _diameterCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source, imageQuality: 85);
      if (image != null) {
        final bytes = await image.readAsBytes();
        setState(() {
          _xrayImage = image;
          _xrayBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not pick image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text('Upload X-Ray Image',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primary,
                )),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _sourceButton(
                Icons.photo_library_outlined, 'Gallery', () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              )),
              if (!kIsWeb) ...[
                const SizedBox(width: 16),
                Expanded(child: _sourceButton(
                  Icons.camera_alt_outlined, 'Camera', () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                )),
              ],
            ]),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _sourceButton(
      IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: AppTheme.primary.withOpacity(0.2)),
        ),
        child: Column(children: [
          Icon(icon, size: 32, color: AppTheme.primary),
          const SizedBox(height: 8),
          Text(label,
              style: GoogleFonts.plusJakartaSans(
                color: AppTheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              )),
        ]),
      ),
    );
  }

  void _analyzeCase() {
    if (!_formKey.currentState!.validate()) return;

    final patientCase = PatientCase(
      id: const Uuid().v4(),
      patientName: _nameCtrl.text.trim(),
      age: int.parse(_ageCtrl.text.trim()),
      gender: _gender,
      medicalHistory: _medicalHistory,
      pulpVitality: _pulpVitality,
      infectionStatus: _infectionStatus,
      symptoms: _selectedSymptoms.join(', '),
      traumaHistory: _traumaHistory,
      rootDevelopment: _rootDevelopment,
      apicalDiameter:
          double.tryParse(_diameterCtrl.text.trim()) ?? 1.0,
      xrayImagePath: _xrayImage?.path,
      xrayBytes: _xrayBytes,
      dateCreated: DateTime.now(),
    );

    Navigator.pushNamed(context, '/analysis', arguments: patientCase);
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameCtrl.clear();
    _ageCtrl.clear();
    _diameterCtrl.clear();
    setState(() {
      _gender = 'Male';
      _medicalHistory = 'None';
      _pulpVitality = 'Vital';
      _infectionStatus = 'Absent';
      _traumaHistory = 'No trauma';
      _rootDevelopment = 'Immature';
      _selectedSymptoms..clear()..add('No symptoms');
      _xrayImage = null;
      _xrayBytes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Patient Case'),
        // FIXED: back button now shows
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushReplacementNamed(context, '/home');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            onPressed: () =>
                Navigator.pushNamed(context, '/history'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Banner ────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(children: [
                  Container(
                    width: 50, height: 50,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: ClipOval(
                      child: Image.asset('assets/logo.png',
                          fit: BoxFit.contain),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text('Clinical Assessment',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            )),
                        const SizedBox(height: 2),
                        Text(
                          'Fill in the patient data below to get an AI-based treatment recommendation.',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),

              // ══ Patient Info ══════════════════════════
              _sectionHeader('Patient Information',
                  Icons.person_outline),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                style: GoogleFonts.plusJakartaSans(fontSize: 15),
                decoration: const InputDecoration(
                  labelText: 'Patient Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                  hintText: 'e.g. John Kumar',
                ),
                validator: (v) => v != null && v.trim().length >= 2
                    ? null
                    : 'Enter full name (min 2 chars)',
              ),
              const SizedBox(height: 12),

              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _ageCtrl,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.plusJakartaSans(fontSize: 15),
                    decoration: const InputDecoration(
                      labelText: 'Age (years)',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v ?? '');
                      return (n != null && n >= 1 && n <= 120)
                          ? null
                          : 'Enter valid age';
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _dropdown(
                    label: 'Gender',
                    value: _gender,
                    items: ['Male', 'Female', 'Other'],
                    icon: Icons.wc_outlined,
                    onChanged: (v) => setState(() => _gender = v!),
                  ),
                ),
              ]),
              const SizedBox(height: 12),

              _dropdown(
                label: 'Medical History',
                value: _medicalHistory,
                items: [
                  'None',
                  'Hypertension',
                  'Diabetes (Controlled)',
                  'Uncontrolled Diabetes',
                  'Cardiac Condition',
                  'Bleeding Disorder',
                  'Immunocompromised',
                  'Cancer',
                  'Organ Transplant',
                  'Other',
                ],
                icon: Icons.medical_information_outlined,
                onChanged: (v) =>
                    setState(() => _medicalHistory = v!),
              ),
              const SizedBox(height: 24),

              // ══ Clinical Findings ══════════════════════
              _sectionHeader('Clinical Findings',
                  Icons.biotech_outlined),
              const SizedBox(height: 12),

              _dropdown(
                label: 'Pulp Vitality',
                value: _pulpVitality,
                items: ['Vital', 'Non-vital', 'Uncertain'],
                icon: Icons.favorite_outline,
                onChanged: (v) =>
                    setState(() => _pulpVitality = v!),
              ),
              const SizedBox(height: 12),

              _dropdown(
                label: 'Infection Status',
                value: _infectionStatus,
                items: ['Absent', 'Present', 'Severe'],
                icon: Icons.coronavirus_outlined,
                onChanged: (v) =>
                    setState(() => _infectionStatus = v!),
              ),
              const SizedBox(height: 12),

              // Symptoms
              _sectionLabel('Symptoms (select all that apply)'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: [
                  'No symptoms', 'Pain', 'Swelling',
                  'Sinus tract', 'Sensitivity to percussion',
                  'Mobility', 'Discoloration',
                ].map((s) {
                  final sel = _selectedSymptoms.contains(s);
                  return FilterChip(
                    label: Text(s,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : AppTheme.primary,
                        )),
                    selected: sel,
                    backgroundColor: Colors.white,
                    selectedColor: AppTheme.primary,
                    checkmarkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: sel
                            ? AppTheme.primary
                            : AppTheme.primary.withOpacity(0.3),
                      ),
                    ),
                    onSelected: (val) {
                      setState(() {
                        if (s == 'No symptoms') {
                          _selectedSymptoms..clear()
                              ..add('No symptoms');
                        } else {
                          _selectedSymptoms.remove('No symptoms');
                          val
                              ? _selectedSymptoms.add(s)
                              : _selectedSymptoms.remove(s);
                          if (_selectedSymptoms.isEmpty) {
                            _selectedSymptoms.add('No symptoms');
                          }
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              _dropdown(
                label: 'Trauma History',
                value: _traumaHistory,
                items: [
                  'No trauma',
                  'Recent trauma (< 1 year)',
                  'Old trauma (> 1 year)',
                ],
                icon: Icons.warning_amber_outlined,
                onChanged: (v) =>
                    setState(() => _traumaHistory = v!),
              ),
              const SizedBox(height: 24),

              // ══ Root Details ══════════════════════════
              _sectionHeader('Root Development',
                  Icons.analytics_outlined),
              const SizedBox(height: 12),

              _dropdown(
                label: 'Root Development Stage',
                value: _rootDevelopment,
                items: ['Immature', 'Mature'],
                icon: Icons.adjust_outlined,
                onChanged: (v) =>
                    setState(() => _rootDevelopment = v!),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _diameterCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                style: GoogleFonts.plusJakartaSans(fontSize: 15),
                decoration: const InputDecoration(
                  labelText: 'Apical Diameter (mm)',
                  prefixIcon: Icon(Icons.straighten_outlined),
                  hintText: 'e.g. 1.5',
                  suffixText: 'mm',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  final d = double.tryParse(v);
                  if (d == null || d <= 0) return 'Enter valid diameter';
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // ══ X-Ray Upload ══════════════════════════
              _sectionHeader('Dental X-Ray Image',
                  Icons.image_outlined),
              const SizedBox(height: 12),
              _xrayWidget(),
              const SizedBox(height: 32),

              // ══ Buttons ═══════════════════════════════
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: _analyzeCase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.biotech_rounded,
                      color: Colors.white),
                  label: Text('Analyze Case',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      )),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: _resetForm,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text('Reset Form',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(icon, size: 18, color: AppTheme.accent),
        const SizedBox(width: 10),
        Text(title,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontSize: 15,
            )),
      ]),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTheme.textDark,
        ));
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
      dropdownColor: Colors.white,
      style: GoogleFonts.plusJakartaSans(
          fontSize: 14, color: AppTheme.textDark),
      items: items
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item,
                    style: GoogleFonts.plusJakartaSans(
                        fontSize: 14)),
              ))
          .toList(),
      onChanged: onChanged,
    );
  }

  Widget _xrayWidget() {
    if (_xrayBytes != null) {
      return Stack(children: [
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.primary, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(_xrayBytes!, fit: BoxFit.cover),
          ),
        ),
        Positioned(
          top: 8, right: 8,
          child: GestureDetector(
            onTap: () => setState(() {
              _xrayImage = null;
              _xrayBytes = null;
            }),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                  color: Colors.red, shape: BoxShape.circle),
              child: const Icon(Icons.close,
                  color: Colors.white, size: 18),
            ),
          ),
        ),
      ]);
    }

    return GestureDetector(
      onTap: _showImagePicker,
      child: Container(
        width: double.infinity,
        height: 150,
        decoration: BoxDecoration(
          color: AppTheme.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppTheme.primary.withOpacity(0.3),
            width: 1.5,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined,
                size: 48,
                color: AppTheme.primary.withOpacity(0.5)),
            const SizedBox(height: 10),
            Text('Tap to upload X-Ray image',
                style: GoogleFonts.plusJakartaSans(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                )),
            const SizedBox(height: 4),
            Text('Gallery  •  JPG / PNG',
                style: GoogleFonts.plusJakartaSans(
                    color: Colors.grey[500], fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
