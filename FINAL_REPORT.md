# Final Report Submission

**Name:** Andrew Reyna  
**Course / Cohort:** [Add course and cohort]  
**Assignment:** Final Report — Sensors Mini-App: Dice Roller  
**GitHub Repository Link:** [Paste repository link]

## Evidence of Functionality

### Frontend/UI — Attach 3 Screenshots Only

1. **Main screen:** App stopped with the instruction, dice display, and Start button visible.
2. **One interaction working:** App running after a shake, showing a dice result and recent-roll history.
3. **One validation/error state:** Simulator without Demo Mode, or Demo Mode button pressed before Start.

### Backend/Logic

Attach one screenshot from `Services/MotionService.swift` showing `startDeviceMotionUpdates`, `userAcceleration`, the magnitude calculation, and the `Task { @MainActor ... }` callback.

## Retrospective

**1. What was most challenging?**  
The most challenging part was preventing one shake from rolling the dice several times. I used a threshold, reset value, and cooldown to make each shake count only once.

**2. What did you enjoy or learn most?**  
I enjoyed seeing the phone’s movement control the app. I learned how Core Motion, MVVM, and background sensor updates work together in SwiftUI.

## AI Disclosure

I used AI for help.
