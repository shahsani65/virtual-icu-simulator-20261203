class PatientState {
  double heartRate, systolic, diastolic, map, spo2, respiratoryRate;
  double temperature, lactate, urineOutput, fio2, peep, tidalVolume;
  double setRate, norepinephrine, fluidBalance, compliance;
  double pao2, paco2, ph;
  int elapsedMinutes;
  String rhythm, mode, status;

  // Expanded shared physiology state
  double cardiacOutput;
  double svr;
  double preload;
  double oxygenDelivery;
  double airwayResistance;
  double plateauPressure;
  double drivingPressure;
  double etco2;
  double pFRatio;
  double potassium;
  double hemoglobin;
  double shuntFraction;
  double baselineMap;
  double fluidResponsiveness;

  PatientState({
    this.heartRate = 128,
    this.systolic = 78,
    this.diastolic = 42,
    this.map = 54,
    this.spo2 = 88,
    this.respiratoryRate = 30,
    this.temperature = 39.1,
    this.lactate = 5.6,
    this.urineOutput = 12,
    this.fio2 = 0.60,
    this.peep = 10,
    this.tidalVolume = 420,
    this.setRate = 22,
    this.norepinephrine = 0.08,
    this.fluidBalance = 0,
    this.compliance = 28,
    this.pao2 = 58,
    this.paco2 = 48,
    this.ph = 7.25,
    this.elapsedMinutes = 0,
    this.rhythm = 'Sinus tachycardia',
    this.mode = 'VC-AC',
    this.status = 'Critical',
    this.cardiacOutput = 4.2,
    this.svr = 850,
    this.preload = 0.45,
    this.oxygenDelivery = 450,
    this.airwayResistance = 12,
    this.plateauPressure = 25,
    this.drivingPressure = 15,
    this.etco2 = 32,
    this.pFRatio = 97,
    this.potassium = 4.2,
    this.hemoglobin = 10.0,
    this.shuntFraction = 0.35,
    this.baselineMap = 54,
    this.fluidResponsiveness = 0.65,
  });

  Map<String, dynamic> toJson() => {
    'heartRate': heartRate, 'systolic': systolic,
    'diastolic': diastolic, 'map': map, 'spo2': spo2,
    'respiratoryRate': respiratoryRate, 'temperature': temperature,
    'lactate': lactate, 'urineOutput': urineOutput, 'fio2': fio2,
    'peep': peep, 'tidalVolume': tidalVolume, 'setRate': setRate,
    'norepinephrine': norepinephrine, 'fluidBalance': fluidBalance,
    'compliance': compliance, 'pao2': pao2, 'paco2': paco2,
    'ph': ph, 'elapsedMinutes': elapsedMinutes, 'rhythm': rhythm,
    'mode': mode, 'status': status,
    'cardiacOutput': cardiacOutput, 'svr': svr, 'preload': preload,
    'oxygenDelivery': oxygenDelivery,
    'airwayResistance': airwayResistance,
    'plateauPressure': plateauPressure,
    'drivingPressure': drivingPressure, 'etco2': etco2,
    'pFRatio': pFRatio, 'potassium': potassium,
    'hemoglobin': hemoglobin, 'shuntFraction': shuntFraction,
    'baselineMap': baselineMap,
    'fluidResponsiveness': fluidResponsiveness,
  };

  factory PatientState.fromJson(Map<String, dynamic> j) {
    double n(String key, double fallback) =>
        j[key] is num ? (j[key] as num).toDouble() : fallback;
    int i(String key, int fallback) =>
        j[key] is num ? (j[key] as num).toInt() : fallback;
    String s(String key, String fallback) =>
        j[key] is String ? j[key] as String : fallback;

    return PatientState(
      heartRate: n('heartRate', 128),
      systolic: n('systolic', 78),
      diastolic: n('diastolic', 42),
      map: n('map', 54),
      spo2: n('spo2', 88),
      respiratoryRate: n('respiratoryRate', 30),
      temperature: n('temperature', 39.1),
      lactate: n('lactate', 5.6),
      urineOutput: n('urineOutput', 12),
      fio2: n('fio2', 0.60),
      peep: n('peep', 10),
      tidalVolume: n('tidalVolume', 420),
      setRate: n('setRate', 22),
      norepinephrine: n('norepinephrine', 0.08),
      fluidBalance: n('fluidBalance', 0),
      compliance: n('compliance', 28),
      pao2: n('pao2', 58),
      paco2: n('paco2', 48),
      ph: n('ph', 7.25),
      elapsedMinutes: i('elapsedMinutes', 0),
      rhythm: s('rhythm', 'Sinus tachycardia'),
      mode: s('mode', 'VC-AC'),
      status: s('status', 'Critical'),
      cardiacOutput: n('cardiacOutput', 4.2),
      svr: n('svr', 850),
      preload: n('preload', 0.45),
      oxygenDelivery: n('oxygenDelivery', 450),
      airwayResistance: n('airwayResistance', 12),
      plateauPressure: n('plateauPressure', 25),
      drivingPressure: n('drivingPressure', 15),
      etco2: n('etco2', 32),
      pFRatio: n('pFRatio', 97),
      potassium: n('potassium', 4.2),
      hemoglobin: n('hemoglobin', 10),
      shuntFraction: n('shuntFraction', 0.35),
      baselineMap: n('baselineMap', 54),
      fluidResponsiveness: n('fluidResponsiveness', 0.65),
    );
  }
}
