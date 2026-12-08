# ECHOES – Kosmische Rendering-Architektur (P1.2)

**Dokument:** Technische Architektur des visuellen Systems (`ManifestationVisualIdentitySystem`, Shader-Bibliothek, Resonanz-/Energiefluss-Trennung, kosmische Umgebung & LOD)  
**Version:** 1.0  
**Stand:** 08.12.2026  
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` (Vulkan 1.4 Forward+)

---

## 1. Architekturprinzip: Strikte Entkopplung von Simulation und Darstellung

```
SimulationEngine / UniverseState (Single Source of Truth)
        │  read-only sync_from_state()
        ▼
WorldView (3D-Bühne, Nebel-Tiefenebenen, gedrosseltes LOD, Kamera)
  ├─ ManifestationVisual (schlanker 3D-Host je Instanz)
  │     └─ ManifestationVisualIdentitySystem (Fassade)
  │           ├─ VisualProfileRegistry (7 offizielle Familien + Custom-Erweiterung)
  │           ├─ ManifestationGeometryBuilders (prozedurale 3D-Meshes ohne Atomringe)
  │           └─ VisualShaderLibrary (global gecachte GPU-Shader)
  └─ EnergyFlowVisual (2 getrennte Schichten)
        ├─ ResonanceFieldLayer (stehende Interferenz-Wellenfelder)
        └─ EnergyTransferLayer (gerichtete Helix-Ströme + MultiMesh-Kometenpulse)
```

**Verbindliche Garantien (automatisiert getestet in `TestVisualIdentity`):**
- Kein Renderer, Shader oder Partikelsystem schreibt jemals auf `ManifestationInstance` oder `UniverseState`.
- Reduziertes LOD oder ausgeblendete visuelle Schichten verändern das deterministische Simulationsergebnis nicht.

---

## 2. Komponenten des Visual Identity Systems (`src/world/visual_identity/`)

| Modul | Verantwortung | Erweiterbarkeit |
|---|---|---|
| `visual_profile_registry.gd` | Deklarative Profile aller 7 offiziellen Phänomenfamilien (`PHENOMENON_SYSTEM.md` 5.1–5.7) inkl. automatischer Auflösung aus `manifestation_definitions.json` | Neue Profile über `register_profile()` oder `visual_profile.profile_id` im JSON ohne Renderer-Umbau |
| `visual_shader_library.gd` | Globaler GPU-Shader-Cache für 10 prozedurale Shader (`starfire_lattice`, `echo_membrane`, `echo_ribbon`, `sculpted_arc`, `interference_field`, `matter_basalt`, `stellar_photosphere`, `life_cytoplasm`, `consciousness_lattice`, `anomaly_horizon`, `accretion_spiral`) | Jeder Shader wird global genau **einmal** kompiliert (geringer Speicher- & Frame-Aufwand bei 200+ Instanzen) |
| `manifestation_geometry_builders.gd` | Prozedurale `SurfaceTool`/`ArrayMesh`-Generatoren: offene spitz zulaufende Energiebögen (`create_open_arc_mesh`), kalligrafische 3D-Spiralbänder (`create_spiral_ribbon_mesh`), organische gekrümmte Röhren (`create_curved_tube_mesh`), facettierte Kristall-/Basalt-Splitter (`create_crystal_shard_mesh`) | Wiederverwendbare Primitiven für zukünftige P2+-Phänomene |
| `manifestation_visual_identity_system.gd` | Baut typspezifische 3D-Hierarchien (`CoreLayer`, `StructureLayer`, `DetailLayer`, `MotesLayer`), synchronisiert 6 getrennte Zustandskanäle, führt typspezifische Bewegungs-Choreografien aus und steuert 3-stufiges LOD | Saubere Trennung zwischen Profil, Simulationswerten, Zustand und LOD |

---

## 3. Visuelle Trennung von Resonanz und Energiefluss (`src/world/energy_flow_visual.gd`)

1. **Resonanz-Schicht (`ResonanceFieldLayer`):**
   - Gekreuzte transparente Wellenbänder mit `RESONANCE_FIELD_SHADER` (stehende symmetrische Interferenz-Knoten ohne gerichtete Strömung).
   - Bleibt auch bei energetischem Gleichgewicht (`flow_state == "dormant"`) sichtbar; Farbe & Ruhe reflektieren `harmony` und `strength`.
2. **Energiefluss-Schicht (`EnergyTransferLayer`):**
   - Zwei gegenläufige GPU-Helix-Ströme (`ENERGY_STREAM_SHADER`) + 12 tangentenausgerichtete Kometen-Energiepulse in einem einzelnen `MultiMeshInstance3D` (1 Draw-Call je Verbindung!).
   - In warmem Gold-Cyan gehalten, damit der gerichtete Transport (`Quelle → Ziel`) sofort vom kühlen violett-blauen Resonanzfeld unterscheidbar ist. Blendet sich automatisch aus, sobald kein aktiver Fluss besteht.

---

## 4. Kosmische Umgebung, Kamera & Level of Detail (LOD)

- **Umgebung (`src/world/world_view.gd`):** Mehrschichtige Galaxie-Nebel-Skybox mit Staublinien und radialen Pinpoint-Sternen + 860 Parallax-3D-Sterne + 4 weit entfernte 3D-Tiefen-Nebelschleier (`CosmicDepthLayers`) für echte räumliche Parallaxe beim Orbitieren + 180 nahe Sternenstaub-Partikel.
- **Kamera (`src/world/cosmic_camera_rig.gd`):** Bildratenunabhängige exponentielle Dämpfung (`1.0 - exp(-SMOOTH_SPEED * delta)`) für ruhige, präzise Orbit-, Pan-, Zoom- und Fokusübergänge bei voller Spielerkontrolle.
- **3-stufiges Level-of-Detail (gedrosselt 4×/Sekunde):**
  - `LOD_HIGH` (`< 15 u`): Alle 4 Layer (`CoreLayer`, `StructureLayer`, `DetailLayer`, `MotesLayer`, lokales `OmniLight3D`, volle Kometen-Energiepulse).
  - `LOD_MEDIUM` (`15 – 28 u`): Blendet feine Sekundärdetails (`DetailLayer`, z. B. Obelisken/Interferenzebene) aus; Kern, Hauptsilhouette, Motes und Licht bleiben voll erkennbar.
  - `LOD_LOW` (`>= 28 u`): Blendet `DetailLayer`, `MotesLayer`, lokales `OmniLight3D` und feine Flusspulse aus; die unverwechselbare Hauptsilhouette (`CoreLayer` + `StructureLayer`) bleibt klar lesbar.
