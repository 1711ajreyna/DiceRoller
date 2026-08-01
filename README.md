# Dice Roller

**Name:** Andrew Reyna  
**Course / Cohort:** [Add course and cohort]  
**Assignment:** Final Report - Sensors Mini-App: Dice Roller  
**Repository:** [Paste GitHub repository URL]

## Overview

This SwiftUI app uses Core Motion to detect a shake and roll a six-sided die. It follows the MVVM structure and includes Demo Mode for Simulator testing.

## Shake Detection

The app reads `deviceMotion.userAcceleration` using `CMMotionManager`.

- Shake threshold: 1.25 g
- Reset threshold: 0.45 g
- Cooldown: 1 second

The reset threshold and cooldown help prevent one shake from causing multiple rolls.

## Project Structure

```text
Models/
Services/
ViewModels/
Views/
```

- `MotionService` starts and stops motion updates.
- `DiceViewModel` detects shakes and rolls the die.
- `DiceView` displays the app interface.

## Testing

On an iPhone, tap Start, shake the phone, confirm the result changes, and tap Stop.

In the Simulator, turn on Demo Mode, tap Start, and use Simulate Shake.

## Screenshots

Add one or two screenshots to the `Screenshots` folder.

```markdown
![Main Screen](Screenshots/main-screen.png)
![Dice Rolled](Screenshots/dice-rolled.png)
```

## AI Disclosure

I used AI for help.
