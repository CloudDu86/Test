# Chew Count MVP (iOS + watchOS)

Minimal SwiftUI sample showing a paired Apple Watch + iPhone chew counter MVP. The watch collects motion data, estimates chew count in real time, and sends finished sessions to the phone where they are saved to JSON and listed.

## Project layout
```
Shared/
  Models/MealSession.swift
watchOS/
  ChewCountWatchApp.swift
  Motion/MotionService.swift
  Detection/ChewDetector.swift
  Connectivity/WatchConnectivityManager.swift
  UI/MealView.swift
  UI/SummaryView.swift
iOS/
  ChewCountPhoneApp.swift
  Storage/SessionStore.swift
  Connectivity/PhoneConnectivityManager.swift
  UI/HistoryView.swift
```

## Running
1. Open the project in Xcode and create a Watch + iOS app target that includes the provided source files.
2. Use **real hardware** for best results. The watch motion pipeline relies on `CMMotionManager.startDeviceMotionUpdates` at 25 Hz; the watch simulator typically has no usable motion data.
3. Build & run the watch app on an Apple Watch paired with your iPhone. Start/Stop a meal on the watch to see the live chew counter and summary.
4. On Save, the watch sends the `MealSession` JSON to the iOS app via `WatchConnectivity`. The phone app appends it to a JSON file in the app’s documents directory and shows it in the history list.

## Notes
- The watch app assumes the watch is worn on the **left wrist**. No handedness toggle is included in this MVP.
- The chew detection algorithm uses a rule-based peak detector with configurable thresholds and suppression windows for hand-to-mouth motion.
- Session history persistence uses a simple JSON array for clarity.
