# StreetDrive

StreetDrive is a new Android-first, open-world street-driving game prototype built with Godot 4.8.

## Design pillars

- A broad, procedural urban road district with connected streets, landmarks and traffic.
- Free driving with a physics-based player vehicle and cockpit / chase camera views.
- Selectable clear, cloudy, rain and night weather, with dynamic lighting, fog and wet-road shader response.
- A detailed first-person cockpit, touch controls and a landscape mobile HUD.
- Android APK builds on GitHub Actions, with pinned engine / export-template versions and dependency caches.

## Current build

This repository starts from a clean slate. The first milestone is a playable procedural driving slice; it is not yet a finished 1:1 recreation of Test Drive Unlimited and it does not ship licensed vehicle or map assets.

## Build locally

1. Install Godot 4.8 stable and its matching export templates.
2. Open project.godot.
3. Run the main scene.
4. For Android, configure the Android SDK and Java 17 in Godot, then export using the Android preset.

## Controls

- W / Up: accelerate
- S / Down: brake / reverse
- A / Left and D / Right: steer
- C: toggle cockpit / chase camera

On-screen controls are provided for touch devices.

## Roadmap

1. Driving slice, camera, traffic and weather.
2. More city districts, road variety, landmarks and denser traffic logic.
3. Cockpit instrumentation, mirrors, wipers, lighting and vehicle customization.
4. Performance tiers, graphics settings, save data and device profiling.
