import 'dart:convert';
import 'package:flutter/foundation.dart';

class PatientCase {
  final String id;
  final String patientName;
  final int age;
  final String gender;
  final String medicalHistory;
  final String pulpVitality;
  final String infectionStatus;
  final String symptoms;
  final String traumaHistory;
  final String rootDevelopment;
  final double apicalDiameter;
  final String? xrayImagePath;
  final Uint8List? xrayBytes; // ← web compatible image
  final DateTime dateCreated;
  String? treatment;
  String? reasoning;
  int? confidence;
  List<String>? keyFactors;

  PatientCase({
    required this.id,
    required this.patientName,
    required this.age,
    required this.gender,
    required this.medicalHistory,
    required this.pulpVitality,
    required this.infectionStatus,
    required this.symptoms,
    required this.traumaHistory,
    required this.rootDevelopment,
    required this.apicalDiameter,
    this.xrayImagePath,
    this.xrayBytes,
    required this.dateCreated,
    this.treatment,
    this.reasoning,
    this.confidence,
    this.keyFactors,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientName': patientName,
    'age': age,
    'gender': gender,
    'medicalHistory': medicalHistory,
    'pulpVitality': pulpVitality,
    'infectionStatus': infectionStatus,
    'symptoms': symptoms,
    'traumaHistory': traumaHistory,
    'rootDevelopment': rootDevelopment,
    'apicalDiameter': apicalDiameter,
    'xrayImagePath': xrayImagePath,
    'dateCreated': dateCreated.toIso8601String(),
    'treatment': treatment,
    'reasoning': reasoning,
    'confidence': confidence,
    'keyFactors': keyFactors,
  };

  factory PatientCase.fromJson(Map<String, dynamic> j) =>
      PatientCase(
        id: j['id'] ?? '',
        patientName: j['patientName'] ?? '',
        age: j['age'] ?? 0,
        gender: j['gender'] ?? '',
        medicalHistory: j['medicalHistory'] ?? '',
        pulpVitality: j['pulpVitality'] ?? '',
        infectionStatus: j['infectionStatus'] ?? '',
        symptoms: j['symptoms'] ?? '',
        traumaHistory: j['traumaHistory'] ?? '',
        rootDevelopment: j['rootDevelopment'] ?? '',
        apicalDiameter:
            (j['apicalDiameter'] ?? 0.0).toDouble(),
        xrayImagePath: j['xrayImagePath'],
        dateCreated: DateTime.parse(j['dateCreated']),
        treatment: j['treatment'],
        reasoning: j['reasoning'],
        confidence: j['confidence'],
        keyFactors: j['keyFactors'] != null
            ? List<String>.from(j['keyFactors'])
            : null,
      );
}