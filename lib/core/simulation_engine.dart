import 'dart:convert';
import 'dart:math' as math;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient_state.dart';

class SimulationEngine {
  PatientState patient = PatientState();
  final List<String> events = [
    'Patient admitted: severe community-acquired pneumonia, septic shock and ARDS.'
  ];
  final Map<String, String> historyAnswers = {};
  final Set<String> examined = {};
  String selectedCaseId = 'icu-01';
  bool paused = false;

  void log(String message) {
    events.insert(0, 'T+${patient.elapsedMinutes} min · $message');
    if (events.length > 500) events.removeLast();
  }

  double _clamp(double v, double lo, double hi) =>
      v.clamp(lo, hi).toDouble();

  // Fluid changes preload first. Haemodynamic and pulmonary effects
  // then emerge through the shared physiology calculation.
  void giveFluid({double volumeMl = 500}) {
    final volume = _clamp(volumeMl, 0, 2000);
    patient.fluidBalance += volume;
    patient.preload = _clamp(
      patient.preload + (volume / 1000) * patient.fluidResponsiveness,
      0.1, 1.5,
    );
    log('${volume.round()} mL crystalloid administered. Reassess response, perfusion and fluid tolerance.');
    _recalculate();
  }

  void setNorepinephrine(double dose) {
    patient.norepinephrine = _clamp(dose, 0, 1.5);
    log('Norepinephrine adjusted to ${patient.norepinephrine.toStringAsFixed(2)} microgram/kg/min.');
    _recalculate();
  }

  void setVentilator({
    String? mode,
    double? fio2,
    double? peep,
    double? tidalVolume,
    double? rate,
  }) {
    if (mode != null) patient.mode = mode;
    if (fio2 != null) patient.fio2 = _clamp(fio2, 0.21, 1.0);
    if (peep != null) patient.peep = _clamp(peep, 0, 24);
    if (tidalVolume != null) patient.tidalVolume = _clamp(tidalVolume, 100, 900);
    if (rate != null) patient.setRate = _clamp(rate, 6, 40);
    log('Ventilator adjusted: ${patient.mode}, FiO₂ ${(patient.fio2 * 100).round()}%, PEEP ${patient.peep.round()}, VT ${patient.tidalVolume.round()} mL, rate ${patient.setRate.round()}.');
    _recalculate();
  }

  void examine(String item) {
    examined.add(item);
    log('Examination completed: $item.');
  }

  // One shared model updates all linked systems.
  void _recalculate() {
    final p = patient;

    // Sepsis-related vasodilation plus norepinephrine-mediated SVR.
    final pressorEffect = 1 - math.exp(-p.norepinephrine * 2.2);
    p.svr = _clamp(520 + pressorEffect * 1150, 350, 2200);

    // Excess positive fluid balance worsens lung water and compliance.
    final excessFluid = math.max(0.0, p.fluidBalance - 1500);
    final edemaPenalty = excessFluid / 1000;
    p.compliance = _clamp(
      28 + (p.preload - 0.45) * 5 - edemaPenalty * 2.5,
      8, 70,
    );

    // PEEP improves recruitment in this scenario but can reduce venous return.
    final peepEffect = (p.peep - 10) * 0.018;
    final recruitment = _clamp(0.35 - peepEffect, 0.08, 0.65);
    p.shuntFraction = _clamp(
      0.35 - (p.peep - 10) * 0.012 + edemaPenalty * 0.025,
      0.08, 0.75,
    );

    final preloadEffect = (p.preload - 0.45) * 18;
    final peepHaemodynamicPenalty = math.max(0.0, p.peep - 8) * 0.65;
    final fluidOverloadPenalty = edemaPenalty * 1.5;
    final targetMap = _clamp(
      p.baselineMap +
      p.norepinephrine * 75 +
      preloadEffect -
      peepHaemodynamicPenalty -
      fluidOverloadPenalty,
      35, 115,
    );

    // Time-dependent approach to the haemodynamic target.
    p.map = _clamp(p.map + (targetMap - p.map) * 0.28, 30, 120);
    p.cardiacOutput = _clamp(
      2.5 + (p.preload * 2.2) - peepHaemodynamicPenalty * 0.08,
      1.0, 9.0,
    );
    p.systolic = _clamp(p.map + 25, 40, 180);
    p.diastolic = _clamp(p.map - 8, 20, 110);

    // Simplified oxygenation response: inspired oxygen, recruitment and shunt.
    final oxygenationFactor = (1 - p.shuntFraction) * (1 + (p.peep - 5) * 0.025);
    p.pao2 = _clamp(100 * (p.fio2 / 0.21) * oxygenationFactor * 0.32, 25, 450);
    p.pFRatio = p.pao2 / p.fio2;
    p.spo2 = _clamp(100 - math.exp((90 - p.pao2) / 24) * 8, 55, 100);

    // Ventilation and CO2: minute ventilation relative to reference settings.
    final minuteVentilation = math.max(1.0, p.tidalVolume * p.setRate);
    final referenceVentilation = 420 * 22;
    p.paco2 = _clamp(48 * referenceVentilation / minuteVentilation, 15, 110);
    p.etco2 = _clamp(p.paco2 * 0.82, 5, 90);
    p.plateauPressure = _clamp(
      p.peep + p.tidalVolume / math.max(5, p.compliance),
      p.peep, 60,
    );
    p.drivingPressure = p.plateauPressure - p.peep;

    // A simplified acid-base trend. Lactate contributes a metabolic component.
    final metabolicComponent = (p.lactate - 2) * 0.018;
    p.ph = _clamp(
      7.25 + (48 - p.paco2) * 0.006 - metabolicComponent,
      6.75, 7.65,
    );

    p.oxygenDelivery = _clamp(
      p.cardiacOutput * p.hemoglobin * 1.34 * (p.spo2 / 100) * 10,
      50, 1500,
    );

    p.heartRate = _clamp(
      128 - (p.map - 54) * 0.35 + (p.lactate - 5.6) * 1.2,
      45, 190,
    );
    p.respiratoryRate = _clamp(
      p.setRate + (p.paco2 > 50 ? 3 : 0),
      6, 45,
    );

    p.status = p.map < 55 || p.spo2 < 88
        ? 'Critical'
        : p.map < 65 || p.spo2 < 92
            ? 'Unstable'
            : 'Improving';
  }

  void advance(int minutes) {
    if (paused) return;
    final count = minutes.clamp(0, 1440);
    for (var i = 0; i < count; i++) {
      patient.elapsedMinutes++;

      _recalculate();
      final perfusionDeficit = math.max(0.0, 65 - patient.map);
      final oxygenDebt = math.max(0.0, 92 - patient.spo2);

      patient.lactate = _clamp(
        patient.lactate +
        (perfusionDeficit * 0.0008) +
        (oxygenDebt * 0.0005) -
        (patient.map >= 65 && patient.spo2 >= 92 ? 0.008 : 0),
        0.5, 20,
      );

      final renalPerfusion = _clamp((patient.map - 45) / 25, 0, 1);
      patient.urineOutput = _clamp(
        patient.urineOutput + (renalPerfusion * 0.035) - 0.012,
        0, 150,
      );

      // Slow fluid-related lung injury progression when overloaded.
      if (patient.fluidBalance > 2000) {
        patient.compliance = _clamp(patient.compliance - 0.003, 8, 70);
      }

      // Gradual recovery of preload responsiveness after a period of stability.
      if (patient.map >= 65 && patient.lactate < 4) {
        patient.fluidResponsiveness = _clamp(
          patient.fluidResponsiveness - 0.0005, 0.1, 0.9,
        );
      }
    }
    _recalculate();
    log('Simulation advanced by $count minutes.');
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('active_patient', jsonEncode(patient.toJson()));
    await p.setString('events', jsonEncode(events));
    await p.setString('history', jsonEncode(historyAnswers));
    await p.setString('examined', jsonEncode(examined.toList()));
    await p.setString('case_id', selectedCaseId);
    await p.setInt('patient_schema_version', 2);
  }

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('active_patient');
    if (raw != null) {
      try {
        patient = PatientState.fromJson(
          Map<String, dynamic>.from(jsonDecode(raw) as Map),
        );
        _recalculate();
      } catch (_) {
        log('Saved patient data could not be read; a new default patient was loaded.');
      }
    }

    final ev = p.getString('events');
    if (ev != null) {
      try {
        events
          ..clear()
          ..addAll((jsonDecode(ev) as List).cast<String>());
      } catch (_) {}
    }
    final h = p.getString('history');
    if (h != null) {
      try {
        historyAnswers.addAll(Map<String, String>.from(jsonDecode(h)));
      } catch (_) {}
    }
    final x = p.getString('examined');
    if (x != null) {
      try {
        examined.addAll((jsonDecode(x) as List).cast<String>());
      } catch (_) {}
    }
    selectedCaseId = p.getString('case_id') ?? 'icu-01';
  }
}
