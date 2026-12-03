class PatientState {
  double heartRate;
  double systolic;
  double diastolic;
  double map;
  double spo2;
  double respiratoryRate;
  double temperature;
  double lactate;
  double urineOutput;
  double fio2;
  double peep;
  double tidalVolume;
  double setRate;
  double norepinephrine;
  double fluidBalance;
  double compliance;
  double pao2;
  double paco2;
  double ph;
  int elapsedMinutes;
  String rhythm;
  String mode;
  String status;

  PatientState({
    this.heartRate = 128, this.systolic = 78, this.diastolic = 42,
    this.map = 54, this.spo2 = 88, this.respiratoryRate = 30,
    this.temperature = 39.1, this.lactate = 5.6, this.urineOutput = 12,
    this.fio2 = 0.60, this.peep = 10, this.tidalVolume = 420,
    this.setRate = 22, this.norepinephrine = 0.08, this.fluidBalance = 0,
    this.compliance = 28, this.pao2 = 58, this.paco2 = 48, this.ph = 7.25,
    this.elapsedMinutes = 0, this.rhythm = 'Sinus tachycardia',
    this.mode = 'VC-AC', this.status = 'Critical',
  });

  Map<String, dynamic> toJson() => {
    'heartRate':heartRate,'systolic':systolic,'diastolic':diastolic,'map':map,
    'spo2':spo2,'respiratoryRate':respiratoryRate,'temperature':temperature,
    'lactate':lactate,'urineOutput':urineOutput,'fio2':fio2,'peep':peep,
    'tidalVolume':tidalVolume,'setRate':setRate,'norepinephrine':norepinephrine,
    'fluidBalance':fluidBalance,'compliance':compliance,'pao2':pao2,
    'paco2':paco2,'ph':ph,'elapsedMinutes':elapsedMinutes,'rhythm':rhythm,
    'mode':mode,'status':status,
  };

  factory PatientState.fromJson(Map<String, dynamic> j) => PatientState(
    heartRate:(j['heartRate'] as num).toDouble(), systolic:(j['systolic'] as num).toDouble(),
    diastolic:(j['diastolic'] as num).toDouble(), map:(j['map'] as num).toDouble(),
    spo2:(j['spo2'] as num).toDouble(), respiratoryRate:(j['respiratoryRate'] as num).toDouble(),
    temperature:(j['temperature'] as num).toDouble(), lactate:(j['lactate'] as num).toDouble(),
    urineOutput:(j['urineOutput'] as num).toDouble(), fio2:(j['fio2'] as num).toDouble(),
    peep:(j['peep'] as num).toDouble(), tidalVolume:(j['tidalVolume'] as num).toDouble(),
    setRate:(j['setRate'] as num).toDouble(), norepinephrine:(j['norepinephrine'] as num).toDouble(),
    fluidBalance:(j['fluidBalance'] as num).toDouble(), compliance:(j['compliance'] as num).toDouble(),
    pao2:(j['pao2'] as num).toDouble(), paco2:(j['paco2'] as num).toDouble(),
    ph:(j['ph'] as num).toDouble(), elapsedMinutes:j['elapsedMinutes'] as int,
    rhythm:j['rhythm'] as String, mode:j['mode'] as String, status:j['status'] as String,
  );
}
