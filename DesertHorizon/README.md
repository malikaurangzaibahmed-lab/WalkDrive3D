# Desert Horizon (Unity)

This directory is reserved for the separate Unity Android game `com.malik.deserthorizon`.

The existing Godot project remains at the repository root (`project.godot`, `scenes/`, `scripts/`, and `assets/`). Do not place Unity files at the repository root.

## Required project source

The Studio Master v4 Cloud Factory archive is an overlay of 50 files. It supplies scripts, editor tooling, asset-fetch tools, and workflow templates, but it does not include the Unity project foundation (`Packages/`, `ProjectSettings/`, or the base scene/assets). Those source files must be added here before the Android workflow can produce a valid game build.

## Intended cloud build

- Unity: `6000.6.11f1`
- Android application ID: `com.malik.deserthorizon`
- Build: APK
- Cloud asset factory: enabled
- Artifact: `DesertHorizon-Android-apk`

The Unity workflows must use this directory as their working/project path so they cannot affect the Godot game.