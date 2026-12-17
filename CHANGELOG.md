# Changelog

## 1.3.9 — Anomalous Adaptation
- Added per-player anomaly progression with four phases: Dormant, Observation, Interference and Critical.
- SourceBox gradually observes players who approach it or keep it in their sights; shooting it advances the signal more quickly.
- Added brief personalized HUD signal messages and subtle audio/scanline feedback.
- Progression is cosmetic, local to the observing player, and does not cause damage, forced death, real crashes or persistent input changes.


## 1.3.8 — Possession Illusion
- Added a brief player-control interference sequence after shooting SourceBox.
- In single-player only, the shooter's character performs short hops, small movements, and view turns.
- Uses the actual player's nickname in the in-game signal messages.
- Added the server convar `sb_possession_illusion` (default: 1) to enable or disable the effect.
- The sequence lasts about 5.6 seconds and then restores normal control.
- No forced death, `kill` command, damage, weapon firing, or multiplayer player-control interference.

## 1.3.7
- Added a menu toggle for the Fake Crash visual effect.
- Added optional proximity-based `fps_max` adjustment with a conservative 30–60 FPS range.
- Saves and restores the previous FPS cap; respects manual changes made during the effect.
- Fake Crash remains cosmetic and never terminates or freezes the game.

# Changelog

## 1.3.6
- Added gradual proximity-based visual interference near SourceBox.
- Simulated FPS counter decreases from 60 toward 0 as the player approaches.
- Effect fades smoothly when moving away.
- Actual game rendering is not throttled.

# Changelog

## 1.3.5 — Simulated zero-FPS scare
- Added a temporary in-game `0 FPS` illusion when a player shoots the SourceBox.
- Briefly locks the affected player's movement and displays a signal-failure overlay.
- The game continues rendering normally; no CPU/GPU stress, real freeze, or process termination is used.

## 1.3.4 — Safe random teleport
- Shooting the SourceBox with bullet damage now teleports the shooter to a randomly selected map spawn area.
- Candidate positions are checked with the player's collision hull and a ground trace to avoid walls, solid objects, and unsupported locations.
- If no safe location is found, the player is not moved and receives an explanatory chat message.
- Retains the in-game horror notification/audio illusion; the addon never terminates Garry's Mod or manipulates Windows processes.

- Explicitly enabled VPhysics motion for SourceBox.
- Added server hooks allowing pickup with the Physics Gun and Gravity Gun, including on servers that restrict scripted entities.
- Kept gravity disabled so the cube continues to hover when released.

## 1.3.2
- Added a Windows-style simulated error notification during the SourceBox horror sequence.
- The notification is rendered inside Garry's Mod; it does not create a real Windows notification or affect `garrysmod.exe`.

# Changelog

## 1.1.0 — Resonance Update
- Added Resonance Pulse: a cyan expanding wave around the nearest SourceBox.
- Pulse gives a gentle, distance-scaled impulse to nearby movable physics props only.
- Players, NPCs and SourceBox entities are excluded from pulse physics.
- Added a five-second server-side pulse cooldown.
- Added menu buttons and the `sourcebox_pulse` console command.
- Updated network action width and addon metadata.

## 1.0.0
- Initial release: SourceBox entity, PULL, Void HUD, tracker, settings and event log.


## [1.2.0] - Gaze Horror

### Added
- Cyan signal glitches while the player looks at SourceBox.
- Core-gaze trigger with a timed fake fatal-error screen and horror sound.
- Earlier 1.2.0 builds exposed client horror controls; these were removed in 1.3.0.
- Cooldown and safe visual-only recovery; the game process is never crashed or frozen.


## 1.3.0 — Mandatory Gaze Horror & Weapon Interference
- Made the gaze horror effect mandatory; removed its client enable and volume convars.
- Added server-confirmed bullet-hit detection for SourceBox.
- Added a rate-limited fake fatal-error scare and horror audio for the shooter.
- Kept the effect non-destructive: no actual crash, freeze, disconnect, or file changes.


## 1.3.1 — Detection Fix
- Robust gaze detection using view-cone and visibility tracing.
- Server-side bullet impact detection using EntityTakeDamage and DMG_BULLET.


## 1.4.0 — Advanced Glitch Visuals
- Added layered cyan/magenta screen-channel offsets and horizontal corruption slices.
- Added jittered signal telemetry and intermittent dark scan bands.
- Glitch strength reacts to proximity, gaze interference and bullet-hit horror events.
- Added `sb_cl_glitch_intensity` client setting (0.25–1.5).
- All visuals are temporary HUD effects; no display settings, files or game processes are modified.


## 1.5.0 — Liquid Appearance & Proximity Brightness

- Added Standard and highly liquid visual styles, selectable in the client Visual Settings menu.
- Liquid style uses an animated translucent shell; entity physics and collision are unchanged.
- SourceBox model brightness and dynamic light smoothly intensify as the local player approaches.
- Added `sb_cl_model_style` client setting.
