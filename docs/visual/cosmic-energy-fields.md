# ECHOES – Kosmische Energiefelder & Volumetrische Filamente

**Phase:** P1.2 Extension – Cosmic Energy Fields, Volumetric Filaments & Dynamic Impulse Propagation  
**Geltungsbereich:** Visuelle Darstellung der äußeren Energieerscheinungen aller 7 offiziellen Phänomenfamilien  
**Zentrale Implementierung:** `src/world/visual_identity/cosmic_energy_field_renderer.gd`, `src/world/visual_identity/manifestation_visual_identity_system.gd`

---

## 1. Visuelle Leitidee: Vollständige Abkehr von Ring- und Kreisstrukturen

Bis zur ersten P1.2-Stufe besaßen einige Manifestationen und Interaktions-Effekte noch geschlossene oder teilweise geschlossene geometrische Bogen-, Spiral- oder Torusstrukturen (u. a. Bogensegmente am Resonanzknoten, Spiralschleifen am Harmonischen Echo, Fokus-Torusringe und kreisförmige Impuls-Ripples).

Mit der **P1.2 Extension** werden sämtliche geometrischen Ring- und Kreisformen vollständig entfernt und durch eine neue kosmische Bildsprache ersetzt:

1. **Weit ausladende volumetrische Energiefelder (`VOLUMETRIC_FIELD_SHADER`):** Mehrschichtige, sanft leuchtende kosmische Nebelschleier aus einer kameragerichteten Kern-Nebelschicht und bis zu zwei asymmetrisch gekippten 3D-Raumschichten.
2. **Organisch verzweigte 3D-Filamentnetzwerke (`FILAMENT_NET_SHADER`):** Gekreuzte, spitz zulaufende 3D-Volumenbänder mit Primär- und Sekundärverzweigungen, die sich wie lebendige kosmische Energiebahnen weit über den Kern hinaus in den Raum erstrecken.
3. **Filament-geführte Partikelströme (`MultiMeshInstance3D`):** Feine Lichtfunken, die entlang der tatsächlichen 3D-Filament-Splines fließen statt starr auf Kreisbahnen zu rotieren.
4. **Silhouettenschonende Fokus- und Auswahlmarker (`ManifestationVisual`):** Vier dezente schwebende Kristall-Diamantmarker ersetzen sämtliche geschlossenen Auswahl- und Hover-Ringe.

---

## 2. Technische Shader- und Geometrie-Prinzipien

### 2.1 Seidiges Domain-Warping & Artefaktfreiheit (`VOLUMETRIC_FIELD_SHADER`)
- **Quintische Rauschinterpolation (`6t^5 - 15t^4 + 10t^3`)** mit sinusfreiem 2D-Hash verhindert Gitter- und Blockartefakte vollständig.
- **Asymmetrisches Domain-Warping** bricht jede mögliche Kreisform in unregelmäßige, lebendig wogende Energiearme auf.
- **Grazing-Angle-Fade (`smoothstep(0.18, 0.62, abs(dot(NORMAL, VIEW)))`):** Schräg im Raum liegende Nebelebenen blenden bei streifendem Blickwinkel weich aus, sodass beim freien Kameraschwenk niemals scharfe Ebenenkanten oder Schnittlinien entstehen.
- **Zentrale Kern-Aussparung (`core_clear = smoothstep(0.11, 0.32, r)`):** Das Energiefeld umhüllt den Manifestationskern atmosphärisch, ohne dessen innere Facetten, Membranen oder Strukturen durch Überbelichtung zu verdecken.

### 2.2 Lebendige 3D-Filamente (`FILAMENT_NET_SHADER`)
- Jedes Filament wird prozedural aus zwei orthogonal gekreuzten, spitz zulaufenden Bändern entlang einer gekrümmten 3D-Spline erzeugt – damit bleibt jedes Filament aus allen Blickwinkeln räumlich plastisch.
- Ein Vertex-Sway sorgt für langsames, frequenz- und instabilitätsabhängiges kosmisches Wiegen.
- Wandernde Lichtpulse und eine subtile kohärenzabhängige Atmung lassen Energiebahnen organisch verdichten und an ihren Spitzen sanft im Raum verwehen.

---

## 3. Typspezifische Energie- & Filamentprofile aller 7 Phänomenfamilien

Jede offizielle Phänomenfamilie aus `docs/game-design/PHENOMENON_SYSTEM.md` besitzt in `CosmicEnergyFieldRenderer.FIELD_PROFILES` ein eigenständiges Energiefeld- und Filamentprofil:

| # | Profil-ID | Phänomenfamilie | Feld-Skala | Primär- / Sekundäräste | Charakteristik |
|---|---|---|---|---|---|
| 1 | `profile_resonance_structure` | Resonanzphänomene | `5.8×` | `7` / je `2` (`21` Äste) | Weit ausladender Cyan-Violett-Nebel, präzise gekrümmte kristalline Energiebahnen |
| 2 | `profile_origin_echo` | Ursprüngliche Phänomene | `5.4×` | `5` / je `2` (`15` Äste) | Weicher Aurora-Schleier mit weit schwingenden, schwerelosen Echo-Filamenten (`curl = 1.45`) |
| 3 | `profile_matter_formation` | Materiephänomene | `4.0×` | `4` / je `1` (`8` Äste) | Kompakter, zurückhaltender mineralischer Glut-Schleier und kurze gebundene Adern |
| 4 | `profile_stellar_phenomenon` | Stellare Phänomene | `6.6×` | `8` / je `2` (`24` Äste) | Mächtige gold-orange Korona mit weit reichenden solaren Plasma-Eruptionen (`reach = 3.8×`) |
| 5 | `profile_life_phenomenon` | Lebensphänomene | `5.0×` | `6` / je `2` (`18` Äste) | Biolumineszenter Türkis-Smaragd-Nebel mit organisch rankenden, sanft pulsierenden Bahnen |
| 6 | `profile_consciousness_phenomenon` | Bewusstseinsphänomene | `5.5×` | `7` / je `2` (`21` Äste) | Feine, hochkohärente silber-goldene synaptische Lichtfäden (`width = 0.085`, `curl = 0.65`) |
| 7 | `profile_unknown_anomaly` | Unbekannte Anomalien | `5.2×` | `6` / je `2` (`18` Äste) | Stark verwirbelte (`curl = 1.65`), chaotisch brechende Violett-Magenta-Verwerfungen |

---

## 4. Bindung an reale Simulationszustände & Übergänge

Die Energiefelder lesen ausschließlich den unveränderten `UniverseState`:
- **Frequenz (`frequency_hz`):** Steuert Fließgeschwindigkeit der Nebelschleier, Impulstempo der Filamente und Geschwindigkeit der Partikelströme.
- **Resonanz (`resonance`):** Verstärkt Leuchtintensität und Dichte der feinen Filament-Strukturen.
- **Stabilität / Instabilität (`stability`):** Erhöht Domain-Warping-Turbulenz und räumliches Auslenken der Filament-Spitzen bei sinkender Stabilität.
- **Kohärenz (`coherence`):** Synchronisiert das Pulsieren der Filamente oder lässt sie bei niedriger Kohärenz unruhig flackern.
- **Energiepotenzial (`energy_potential`):** Moduliert die atmosphärische Sättigung und Ausdehnung des Feldes.
- **Visuelle Entstehungs- & Auflösungsübergänge (`u_transition`):** Neu entstandene Manifestationen kondensieren weich über `1,35 s` aus Energie; aufgelöste Manifestationen lösen sich über `1,15 s` organisch auf, bevor ihr 3D-Knoten freigegeben wird.
