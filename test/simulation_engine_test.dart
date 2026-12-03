import 'package:flutter_test/flutter_test.dart';
import 'package:virtual_icu_simulator/core/simulation_engine.dart';
import 'package:virtual_icu_simulator/data/case_library.dart';

void main(){
 test('case library contains 30 ICU and 20 emergency scenarios',(){expect(caseLibrary.length,50);expect(caseLibrary.where((c)=>c.category=='ICU').length,30);expect(caseLibrary.where((c)=>c.category=='Emergency').length,20);});
 test('fluid and vasopressor actions update linked haemodynamics',(){final e=SimulationEngine();final before=e.patient.map;e.giveFluid();expect(e.patient.map,greaterThan(before));final map=e.patient.map;e.setNorepinephrine(.2);expect(e.patient.map,greaterThan(map));});
 test('ventilator controls update simulated gas exchange',(){final e=SimulationEngine();e.setVentilator(fio2:.8,rate:28);expect(e.patient.pao2,greaterThan(58));expect(e.patient.paco2,lessThan(48));});
}
