# Desert Horizon Unity project (isolated)

This folder is reserved for the Unity 6000.6.11f1 project. The Godot WalkDrive3D project remains at the repository root and is not modified by the Desert Horizon workflow.

## Current status

The Studio Master v4 ZIP is a cloud-factory overlay, not a complete Unity project. It contains scripts and build tooling but does not include the base Unity `Packages/`, `ProjectSettings/`, or playable scene/assets. The Android workflow deliberately checks for those prerequisites and stops with a clear error instead of producing a misleading or empty APK.

## Cloud workflows

- Repository workflow: `.github/workflows/desert-horizon-android.yml`
- Unity activation workflow: `.github/workflows/desert-horizon-activate.yml`

The Android workflow builds from this directory using GameCI's `projectPath: DesertHorizon`. Configure repository Actions secrets `UNITY_LICENSE`, `UNITY_EMAIL`, and `UNITY_PASSWORD` after completing Unity Personal manual activation.

Add the original full Unity project contents (including `Assets/`, `Packages/`, `ProjectSettings/`, and its playable scene) here, then merge the Studio Master overlay. Only then can the APK build proceed.
