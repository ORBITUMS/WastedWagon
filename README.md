# WASTED WAGON

**Institutional Technical Specification & Operational Risk Mandate**  
**Division:** Interactive Systems & Real-Time Telemetry Engineering  
**Platform:** Godot Engine 4.8 (GL Compatibility) | Android / Linux / Cross-Platform  
**Version:** 1.0-RELEASE

---

## 1. Executive Summary

**WastedWagon** is a deterministic, cross-platform 2D multi-variable survival and telemetry management simulation engineered on **Godot Engine 4.8** using native **GDScript**. Designed with a zero-dependency procedural rendering and audio architecture, the application evaluates operator performance under compounded cognitive, mechanical, and environmental stress across a continuous 8-lane nocturnal highway environment.

The software operates without external binary audio assets or third-party runtime libraries, relying exclusively on programmatic vector/pixel rasterization and real-time 8-bit PCM/WAV audio synthesis.

---

## 2. Operational Risk Architecture & Subsystems

The core runtime loop enforces continuous compliance across seven concurrent operational vectors. Failure to maintain any primary metric within acceptable thresholds results in immediate session termination.

| Risk Vector                           | Operational Subsystem                          | Governance Mechanism & Failure Condition                                                                                                                                                                                                  |
| :------------------------------------ | :--------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Cardiovascular Continuity**         | Heart Rate Monitor (`BPM`)                     | Pulse scales proportionally with vehicle velocity. Sustained readings below `100 BPM` trigger cardiac arrest.                                                                                                                             |
| **Mechanical Integrity**              | 5-Speed Iron H-Gate Transmission & Ignition    | Strict linear gate constraints (`1–5`; Reverse `R` structurally compromised). Improper gear-to-velocity ratios stall the combustion engine, requiring manual ignition key cycling.                                                        |
| **Thermal & Visibility Control**      | Cabin Wood Stove & Windshield Condensation     | Solid-fuel combustion maintains cabin warmth against external frost accumulation while inducing windshield fogging, requiring manual tactile clearing.                                                                                    |
| **Neurochemical Stability**           | Dopamine Telemetry & Mobile Terminal           | Continuous dopaminergic decay mitigated via an integrated slide-out mobile viewport delivering randomized short-form visual feeds.                                                                                                        |
| **Ocular & Respiratory Compliance**   | Manual Blinking & Nicotine Management          | Neglecting ocular hydration induces vascular screen degradation; nicotine depletion triggers respiratory distress.                                                                                                                        |
| **Stochastic Liability**              | Dashboard Piggy Bank & 6-Sided Die             | Periodic alarm-triggered audits require rolling the visor die and depositing the exact corresponding coin allocation. Non-compliance results in steering column destruction.                                                              |
| **Acoustic & Environmental Dynamics** | 5-Channel Procedural Radio & Biome Progression | Synthesized audio broadcasts (Classical, Phonk, 3× Synthwave) subject to periodic signal interference requiring physical impact restoration. Highway sectors transition every `500 m` (City, Industrial Zone, Snow Forest, Night Bridge). |

---

## 3. Repository Topology

The codebase adheres to a modular separation between global state singletons, scene definitions, and runtime logic:

```text
WastedWagon/
├── autoload/
│   ├── game_state.gd         # Persistent session configuration, default radio presets, distance records
│   └── sound_fx.gd           # Zero-dependency procedural 8-bit WAV synthesizer (11,025 Hz) & radio engine
├── scenes/
│   ├── main_menu.tscn        # Entry interface, settings modal, credits, and dynamic snowfall backdrop
│   ├── loading_screen.tscn   # Pre-session transition handler
│   └── gameplay.tscn         # Primary simulation container
├── scripts/
│   ├── main_menu.gd          # Menu state management and styled UI rendering
│   ├── loading_screen.gd     # Transition telemetry and loader animation
│   └── gameplay.gd           # Core simulation loop, pseudo-3D projection, input routing, and HUD
├── icon_192x192.png          # Application launcher asset (Android / Desktop)
└── project.godot             # Engine configuration (480×270 native viewport, Nearest filtering)
```

---

## 4. Technical Specifications

- **Engine & Language:** Godot Engine 4.8+ / GDScript (strictly typed).
- **Rendering Pipeline:** `GL Compatibility` (optimized for low-overhead mobile and desktop GPUs).
- **Display Architecture:** Native `480×270` (16:9 landscape) integer-scaled viewport with `Nearest` texture filtering.
- **Audio Pipeline:** Real-time procedural `AudioStreamWAV` generation (8-bit mono, `11,025 Hz`) covering engine combustion loops, starter cranking, mechanical clunks, static interference, and five synthesized musical loops.
- **Input Abstraction:** Unified multi-touch (`InputEventScreenTouch` / `InputEventScreenDrag`) and desktop pointer/keyboard handler with automated touch-emulation deduplication.

---

## 5. Build & Deployment Protocols

### Local Execution (Linux / Desktop)

Ensure **Godot 4.8** is available in the system `PATH`:

```bash

# Direct runtime execution

godot --path .

# Launch visual editor

godot -e --path .
```

### Android APK Compilation

1. Verify **OpenJDK 17** and **Android SDK** (`platform-tools`, `build-tools`, `platforms`) are configured under **Editor -> Editor Settings -> Export -> Android**.
2. Install official Godot 4.8 Export Templates via **Editor -> Manage Export Templates**.
3. Export the binary via **Project -> Export -> Android -> Export Project** (`Export APK` format, `arm64-v8a`, `Sensor Landscape`).
4. Deploy to a connected device via ADB:

```bash
~/Android/Sdk/platform-tools/adb install -r WastedWagon.apk
```

---

## 6. Disclaimer

This software is provided strictly for interactive entertainment and technical demonstration purposes. All depicted operational behaviors, simulated telemetry metrics, and vehicular maneuvers are entirely fictional and do not constitute operational guidance or endorsement of unsafe driving practices. All source code and procedural assets are distributed on an "AS IS" basis without warranty of any kind.
