import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/patient_state.dart';

class SimulationEngine {
  PatientState patient = PatientState();
  final List<String> events = ['Patient admitted: severe community-acquired pneumonia, septic shock and ARDS.'];
  final Map<String,String> historyAnswers = {};
  final Set<String> examined = {};
  String selectedCaseId = 'icu-01';
  bool paused = false;

  void log(String message) { events.insert(0, 'T+${patient.elapsedMinutes} min · $message'); }

  void giveFluid() {
    patient.fluidBalance += 500;
    patient.map = (patient.map + (patient.fluidBalance < 1500 ? 5 : 1)).clamp(35, 110);
    patient.systolic = patient.map + 25;
    patient.diastolic = patient.map - 8;
    patient.spo2 = (patient.spo2 - (patient.fluidBalance > 1500 ? 1.5 : 0)).clamp(60, 100);
    log('500 mL crystalloid bolus recorded. Reassess perfusion and fluid tolerance.');
  }

  void setNorepinephrine(double dose) {
    patient.norepinephrine = dose.clamp(0, 1.5);
    patient.map = (54 + patient.norepinephrine * 75 + (patient.fluidBalance > 0 ? 2 : 0)).clamp(35, 115);
    patient.systolic = patient.map + 25;
    patient.diastolic = patient.map - 8;
    log('Norepinephrine infusion adjusted to ${patient.norepinephrine.toStringAsFixed(2)} microgram/kg/min (simulated).');
  }

  void setVentilator({String? mode,double? fio2,double? peep,double? tidalVolume,double? rate}) {
    if (mode != null) patient.mode = mode;
    if (fio2 != null) patient.fio2 = fio2.clamp(0.21, 1.0);
    if (peep != null) patient.peep = peep.clamp(0, 24);
    if (tidalVolume != null) patient.tidalVolume = tidalVolume.clamp(100, 900);
    if (rate != null) patient.setRate = rate.clamp(6, 40);
    final ratio = patient.fio2 / 0.60;
    patient.pao2 = (58 * ratio + (patient.peep - 10) * 2.0).clamp(35, 350);
    patient.spo2 = (80 + patient.pao2 / 5.0).clamp(60, 100);
    patient.paco2 = (48 + (22 - patient.setRate) * 1.2 + (420 - patient.tidalVolume) / 80).clamp(20, 90);
    patient.ph = (7.25 + (48 - patient.paco2) * 0.006).clamp(6.8, 7.6);
    log('Ventilator changed: ${patient.mode}, FiO₂ ${(patient.fio2*100).round()}%, PEEP ${patient.peep.round()}, VT ${patient.tidalVolume.round()} mL, RR ${patient.setRate.round()}.');
  }

  void examine(String item) { examined.add(item); log('Examination completed: $item. Findings displayed in examination record.'); }

  void advance(int minutes) {
    if (paused) return;
    for (var i=0;i<minutes;i++) {
      patient.elapsedMinutes++;
      final perfusion = (patient.map - 55) / 100;
      patient.lactate = (patient.lactate - perfusion * 0.012 + (patient.map < 60 ? 0.018 : -0.002)).clamp(0.5, 15);
      patient.urineOutput = (patient.map < 60 ? patient.urineOutput - 0.04 : patient.urineOutput + 0.03).clamp(0, 100);
      patient.heartRate = (patient.heartRate + (patient.map < 60 ? 0.015 : -0.01)).clamp(45, 180);
      if (patient.fluidBalance > 2000) patient.compliance = (patient.compliance - 0.002).clamp(10, 80);
      patient.status = patient.map < 55 || patient.spo2 < 88 ? 'Critical' : patient.map < 65 || patient.spo2 < 92 ? 'Unstable' : 'Improving';
    }
    log('Simulation advanced by $minutes minutes.');
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('active_patient', jsonEncode(patient.toJson()));
    await p.setString('events', jsonEncode(events));
    await p.setString('history', jsonEncode(historyAnswers));
    await p.setString('examined', jsonEncode(examined.toList()));
    await p.setString('case_id', selectedCaseId);
  }

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('active_patient');
    if (raw != null) patient = PatientState.fromJson(jsonDecode(raw));
    final ev = p.getString('events'); if (ev != null) events..clear()..addAll((jsonDecode(ev) as List).cast<String>());
    final h = p.getString('history'); if (h != null) historyAnswers.addAll(Map<String,String>.from(jsonDecode(h)));
    final x = p.getString('examined'); if (x != null) examined.addAll((jsonDecode(x) as List).cast<String>());
    selectedCaseId = p.getString('case_id') ?? 'icu-01';
  }
}
