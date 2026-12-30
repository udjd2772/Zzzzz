# StreetDrive

StreetDrive is a new Android-first, open-world street-driving game prototype built with Godot 4.8.

## Current playable-slice foundation

- A procedural 7-by-7 road grid with 36 city blocks and varied building heights.
- Sixteen moving ambient traffic cars following an urban perimeter route.
- A four-wheel, suspension-based player car with keyboard and large touch controls.
- A first-person cockpit and chase camera, with live speed / RPM readouts and a center-console display.
- Clear, cloudy, rain and night weather presets.
- A wet-asphalt shader that changes roughness and specular response, emissive building-window shader, night street lights, fog and rain particles.
- Landscape Android layout and a GitHub Actions debug-APK export workflow.

This is the first gameplay slice, not the final art or world scale. Buildings and cars are currently procedural prototype geometry. The next visual milestone is replacing the blockout models with high-quality vehicle, cockpit, road and environment assets, then expanding the district into a much larger connected map.

## Design pillars

- A broad, connected road network with ambient traffic and landmarks.
- Free driving with a physics-based player vehicle and cockpit / chase camera views.
- Selectable weather with dynamic lighting, fog and wet-road response.
- A detailed first-person cockpit, mobile touch controls and a landscape HUD.
- Android APK builds on GitHub Actions, with pinned engine / export-template versions and dependency caches.

## Build locally

1. Install Godot 4.8 stable and its matching export templates.
2. Open project.godot.
3. Run the main scene.
4. For Android, configure the Android SDK and Java 17 in Godot, then export using the Android preset.

## Controls

- W / Up: accelerate
- S / Down: brake; at low speed, reverse
- A / Left and D / Right: steer
- Use the on-screen buttons on touch devices.
- Select weather and switch cockpit / chase camera from the HUD.

## Roadmap

1. Finish handling, cockpit ergonomics and reliable Android build validation.
2. Expand the road network into larger districts with intersections, traffic lights, lane-aware traffic and landmarks.
3. Replace prototype geometry with detailed vehicles, cockpit materials, road props, vegetation and environment art.
4. Add reflections, rain-on-glass, wipers, vehicle lights, sound, customization and save data.
5. Add performance tiers, graphics settings and profiling on representative Android devices.

StreetDrive is an original project inspired by the open-world street-driving genre. It does not include Test Drive Unlimited's proprietary assets.
