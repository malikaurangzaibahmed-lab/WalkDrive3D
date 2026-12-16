# WalkDrive3D — Experience & Engineering Plan

## Product intent
A compact mobile walk-and-drive sandbox prototype. Priorities are readable controls, immediate feedback, quick return to play, and stable performance on mid-range Android hardware. The included city is a procedural blockout, not a claim of a finished open-world map.

## Design language
- **Palette:** graphite `#202522`, warm paper `#F3F1EB`, stone `#E5E1D7`, muted sage `#657B62`, restrained amber `#C18B52`.
- **Surfaces:** mostly opaque warm surfaces; blur is intentionally avoided to reduce GPU cost and visual noise.
- **Typography:** system sans-serif, bold display headings, compact uppercase metadata, high-contrast action labels.
- **Shape:** 12–22 px equivalent rounded corners, consistent 8 px spacing rhythm.
- **Motion:** short 220–260 ms cubic ease-out panel reveal; no perpetual decorative animation.
- **Accessibility:** strong text contrast, large touch hit areas, labels on driving controls, no color-only state communication.

## Screen inventory
1. **Main menu:** title, short product descriptor, Start Driving, Settings, Quit.
2. **Driving / on-foot HUD:** status/speed, pause, schematic map access, proximity-based enter/exit action, movement pad, driving pad.
3. **Pause:** Resume, Map, Settings, Main Menu; saves progress on transitions.
4. **Map:** schematic road grid, current-area marker, route/traffic context; intentionally not GPS navigation.
5. **Settings:** audio mute and three render-scale presets; persisted locally.

## Navigation model
- Main Menu → Start Driving → HUD.
- HUD → Pause → Resume → HUD.
- Pause → Map → Back → Pause.
- Pause or Main Menu → Settings → Back to originating context.
- Pause → Main Menu saves and exits the vehicle state before showing the menu.

## Reusable UI components
- `PanelContainer` with shared rounded `StyleBoxFlat` surface.
- Primary amber and secondary warm-stone buttons.
- Shared heading, eyebrow, subtitle and footnote labels.
- Persistent top status chip and contextual action button.
- On-foot directional pad and vehicle throttle/steering/brake pad.

## Runtime architecture
- `GameManager.gd`: game mode, pause state, enter/exit transitions and save orchestration.
- `TouchHUD.gd`: runtime UI composition, navigation, touch input and settings.
- `PlayerController.gd`: camera-relative walking and sprint/jump hooks.
- `VehicleController.gd`: VehicleBody3D throttle, reverse, braking and steering.
- `TrafficManager.gd`: waypoint loop, speed variation and proximity-based stopping.
- `WorldBuilder.gd`: lightweight roads, buildings and trees generated at runtime.
- `CameraRig.gd`: smoothed follow camera.
- `SaveBackend.gd`: versioned local JSON progress and ConfigFile preferences.

## Backend and data
The project is offline-first. Progress is stored in `user://savegame.json`; audio and quality preferences are stored in `user://settings.cfg`. There is no hosted account, remote database, multiplayer service or configured REST endpoint in the supplied archive. This avoids inventing a backend dependency or shipping credentials. A cloud backend can later be added behind the save interface with authenticated HTTPS, schema validation, retry/backoff and local-first conflict resolution.

## Asset inventory and rights
- Project icon: original vector SVG at `assets/icons/walkdrive.svg`.
- City, traffic vehicles, player capsule and hero car blockout: generated procedurally by project scripts or the scene.
- No third-party GLB, texture, audio or animation files were included in the supplied ZIP. No external asset has been silently substituted.
- Production asset handoff: add properly licensed character/car GLBs under `assets/models/`; include rig/animation clips and wheel pivots; optimize meshes/materials and texture sizes for mobile.

## Animation plan
- Current: eased panel entrance and smoothed camera follow.
- Next art pass: character idle/walk/run transitions, car wheel rotation, brake lights, turn signals, door/enter-exit transition, traffic indicator lights, subtle button press feedback.
- Keep animation state-driven and avoid expensive full-screen blur or heavy particle effects.

## Performance tiers
- **Low:** 0.75 3D render scale; reduce traffic count to 2–3; disable expensive shadows on weaker devices.
- **Balanced:** 1.0 render scale; current traffic count; single directional shadow.
- **High:** 1.15 render scale; modestly higher traffic count and shadow quality after device testing.
- The UI currently exposes the render-scale presets and persists the selected value. Traffic count and shadow toggles are documented tuning points, not yet dynamically switched by the preset.

## Known issues and practical workarounds
- **No imported hero models:** procedural capsule/car blockouts keep the game runnable; replace visuals only after licensed GLBs are available.
- **VehicleBody physics sensitivity:** Godot documents known limitations in its built-in vehicle system. Wheel radius, rest length, wheel positions, mass and force still require device/engine playtesting. The prototype uses a conservative engine-force baseline; if it jitters, lower engine force, increase damping and re-check wheel contact height.
- **Traffic is simple:** waypoint-following and proximity braking are a low-cost placeholder; a lane graph and physics-aware avoidance are future upgrades.
- **No collision on decorative buildings/trees:** they are visual blockout props. Add StaticBody3D collision only for gameplay-relevant obstacles to avoid excess physics cost.
- **No local Godot binary in authoring environment:** project source and CI export workflow are prepared, but a true engine parse and APK export must be confirmed by GitHub Actions or a local Godot 4.3+ install.
- **Debug APK only:** a signed release requires a private keystore stored in CI secrets; never commit the keystore or passwords.

## Validation checklist
- [ ] Godot 4.3+ imports project without parser errors.
- [ ] Main menu starts and pauses correctly on Android.
- [ ] Walk, enter car, drive, brake, reverse and exit.
- [ ] Traffic completes its route and stops behind nearby traffic.
- [ ] Map, settings, menu-return and audio controls work.
- [ ] Save survives force-close/relaunch.
- [ ] Test Low/Balanced/High on low-, mid- and high-tier devices.
- [ ] GitHub Actions produces a non-empty arm64 APK artifact.
