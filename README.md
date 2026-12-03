# Virtual ICU Simulator — clean rebuild

Fresh Flutter Android project. It is independent of the previous Virtual ICU Pro source.

## Current prototype milestone
- Bedside dashboard with patient observations and a timeline
- Focused history prompts and recorded answers
- ABCDE / focused examination checklist
- Ventilator control surface and linked simplified gas-exchange model
- Initial interventions: crystalloid bolus and norepinephrine titration
- Persistent active encounter state using SharedPreferences
- 50 case catalogue entries (30 ICU + 20 Emergency)
- GitHub Actions Android APK build

## Important limitations
This is an educational prototype, not a clinically validated simulator. The current physiology equations are deliberately simplified. Ventilator modes, drug catalogue, pharmacokinetics, waveforms, investigations, case-specific branches, and assessment/debrief are not yet fully implemented. Do not use it for real patient care.

## Build
Push to GitHub and use Actions → Build Virtual ICU Simulator. Download the `Virtual-ICU-Simulator-APK` artifact.
