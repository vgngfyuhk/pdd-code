import '../models/patient_case.dart';

class TreatmentResult {
  final String treatment;
  final String reasoning;
  final int confidence;
  final List<String> keyFactors;

  TreatmentResult({
    required this.treatment,
    required this.reasoning,
    required this.confidence,
    required this.keyFactors,
  });
}

class DecisionEngine {
  static TreatmentResult analyze(PatientCase c) {

    final severe = ['uncontrolled diabetes', 'cardiac',
      'bleeding disorder', 'immunocompromised',
      'cancer', 'organ transplant'];
    final hasSevere = severe.any(
      (s) => c.medicalHistory.toLowerCase().contains(s));
    if (hasSevere) {
      return TreatmentResult(
        treatment: 'Specialist Referral',
        reasoning: 'Patient has a significant systemic medical '
          'condition. Specialist evaluation is required before '
          'any dental treatment to ensure patient safety.',
        confidence: 95,
        keyFactors: [
          'Severe systemic condition detected',
          'Medical clearance required',
          'Multi-disciplinary approach recommended',
        ],
      );
    }

    if (c.rootDevelopment == 'Mature') {
      return TreatmentResult(
        treatment: 'Root Canal Treatment',
        reasoning: 'The root apex is fully formed. Standard '
          'root canal treatment is the appropriate '
          'intervention to address pulp pathology.',
        confidence: 91,
        keyFactors: [
          'Mature root with closed apex',
          'Standard RCT protocol applicable',
          'Conventional obturation feasible',
        ],
      );
    }

    if (c.pulpVitality == 'Vital') {
      return TreatmentResult(
        treatment: 'Apexogenesis',
        reasoning: 'Vital pulp with immature root. '
          'Apexogenesis preserves Hertwig\'s Epithelial '
          'Root Sheath allowing continued root development.',
        confidence: 88,
        keyFactors: [
          'Immature root — open apex',
          'Vital pulp tissue present',
          'Root development still possible',
          'MTA pulp capping recommended',
        ],
      );
    }

    if (c.infectionStatus == 'Present' ||
        c.infectionStatus == 'Severe') {
      return TreatmentResult(
        treatment: 'Apexification',
        reasoning: 'Non-vital pulp with periapical infection '
          'in an immature tooth. MTA apexification creates '
          'an artificial apical barrier.',
        confidence: 85,
        keyFactors: [
          'Non-vital pulp confirmed',
          'Periapical infection present',
          'Immature root — open apex',
          'MTA apical plug required',
        ],
      );
    }

    return TreatmentResult(
      treatment: 'Revascularization',
      reasoning: 'Non-vital immature tooth with no active '
        'infection. Regenerative endodontic procedure '
        'allows continued root maturation.',
      confidence: 83,
      keyFactors: [
        'Immature root — open apex',
        'Non-vital pulp',
        'No active infection — ideal for REP',
        'Antibiotic intracanal medicament required',
      ],
    );
  }
}