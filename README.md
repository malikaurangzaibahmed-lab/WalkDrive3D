# WalkDrive3D — Godot 4 Android starter

A mobile-first third-person walk-and-drive prototype. The project deliberately uses procedural placeholder geometry so it opens and runs without external model downloads. Replace those placeholders with licensed rigged assets when available.

## Current implementation

- Main menu, pause, settings, map overlay and return-to-menu flow.
- On-foot movement and touch directional controls.
- Enter/exit vehicle interaction and mobile driving controls.
- VehicleBody3D with four wheel nodes, steering, throttle, reverse and brake input.
- Procedural city block, road layout, buildings, trees and waypoint traffic vehicles.
- Local JSON save with schema version and temporary-file replacement.
- Neutral graphite / warm-stone / restrained amber UI theme.
- Android arm64 debug APK GitHub Actions workflow.

## Open locally

1. Install Godot 4.3 or newer with Android export templates.
2. Import `project.godot` and run `scenes/MainWorld.tscn`.
3. Desktop controls: arrow keys; use the on-screen controls on touch devices.
4. Approach the car and tap **ENTER VEHICLE**. Use accelerator, reverse, steering and brake controls. Tap **EXIT VEHICLE** to leave.

## Android build

Install Android SDK/JDK and Godot Android export templates, then run:

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --export-debug "Android" build/WalkDrive3D.apk
```

GitHub Actions runs the same export on pushes to `main` or `master`, pull requests, and manual dispatch. Download `WalkDrive3D-Android-APK` from the workflow run's Artifacts section.

## Asset integration

The included character is a capsule and the vehicle is a procedural blockout. No third-party character/car files were present in the supplied archive. For a production art pass, add licensed GLB assets under `assets/models/`, preserve root transforms and collision dimensions, and replace the placeholder visual nodes in `scenes/MainWorld.tscn`. Keep mobile texture sizes and material counts modest.

## Known limitations / honest workarounds

- Traffic currently follows a closed waypoint loop and uses simple proximity braking; it is not a full lane graph, path planner or physics-driven AI.
- City geometry is a lightweight blockout, not a streamed open world.
- The map is a schematic overlay, not GPS or a navigable minimap.
- The local save is offline-only; `api_endpoint` is reserved for a future authenticated cloud service and is not wired to a backend.
- The Android workflow exports a debug APK. A distributable signed release needs a private keystore and CI secrets; never commit signing credentials.
- Godot is not installed in the current execution environment, so a local engine import/export test could not be run here. CI is configured to perform the real engine export.
