class ClinicalCase {
  final String id, title, category, summary, history, examination, expected;
  const ClinicalCase(this.id,this.title,this.category,this.summary,this.history,this.examination,this.expected);
}

const icuTitles = [
'Sepsis and septic shock','ARDS','Cardiogenic shock','Hypovolaemic shock','Obstructive shock',
'Diabetic ketoacidosis','Hyperosmolar hyperglycaemic state','Severe pneumonia','COPD respiratory failure',
'Acute severe asthma','Acute kidney injury','Severe hyperkalaemia','Severe hyponatraemia','Disseminated intravascular coagulation',
'Acute liver failure','Acute pancreatitis','Bacterial meningitis','Encephalitis','Status epilepticus','Raised intracranial pressure',
'Post-cardiac arrest care','Acute decompensated heart failure','Complete heart block','Massive transfusion','Postoperative respiratory failure',
'Neuromuscular respiratory failure','Difficult ventilator weaning','Severe metabolic acidosis','Multiple organ dysfunction','Postoperative ICU care'];
const emergencyTitles = [
'Cardiac arrest','Acute coronary syndrome','Anaphylaxis','Acute stroke','Traumatic brain injury','Polytrauma','Upper GI haemorrhage',
'Undifferentiated poisoning','Organophosphate poisoning','Acute abdomen','Ruptured ectopic pregnancy','Eclampsia','Obstetric haemorrhage',
'Difficult airway','Tension pneumothorax','Pulmonary embolism','Symptomatic bradyarrhythmia','Tachyarrhythmia','Major burns','Paediatric resuscitation'];

final List<ClinicalCase> caseLibrary = [
  const ClinicalCase('icu-01','Sepsis and septic shock','ICU','Septic shock with evolving ARDS.','Fever, productive cough, confusion and reduced urine output for 2 days.','Febrile, tachycardic, cool peripheries, delayed capillary refill, bilateral crackles.','Assess ABCDE, identify infection and shock, obtain cultures/lactate, support perfusion and oxygenation, reassess response.'),
  ...icuTitles.skip(1).toList().asMap().entries.map((e)=>ClinicalCase('icu-${(e.key+2).toString().padLeft(2,'0')}',e.value,'ICU','Advanced ICU case: ${e.value}.','Focused history is available from patient or relative.','Perform a structured ABCDE and focused system examination.','Prioritise threats, investigate, intervene, reassess and communicate.')),
  ...emergencyTitles.asMap().entries.map((e)=>ClinicalCase('ed-${(e.key+1).toString().padLeft(2,'0')}',e.value,'Emergency','Emergency department scenario: ${e.value}.','Obtain focused history including onset, risks and relevant background.','Perform primary survey and focused examination.','Stabilise immediate threats, treat reversible causes and reassess.')),
];
