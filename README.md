# Formula World Series | 0.2.0 — visual overhaul

Competitive multiplayer single-seater racing prototype for Roblox. PT/EN interface foundation, original branding. The rules are inspired by the FIA 2026 technical and sporting regulations; this is not affiliated with Formula 1, and is not yet a certified physics simulation.

## First run (Windows / VS Code / Rojo 7)
1. Clone or pull this repository: `git pull origin main`.
2. In the repository root open the terminal and run `rojo serve`.
3. Open a Baseplate/new place in Roblox Studio and connect using the Rojo plugin (localhost port 34872). Inspect and approve the sync. Existing unrelated instances are preserved by this project.
4. **The model is now embedded in the scripts and loads automatically.** If needed, enable Allow Mesh / Image APIs under Experience Settings → Security and restart Play. The optimized FBX is also supplied for a native account-owned upload; see the 0.2.0 notes.
5. Press Play. The server creates Harbor Test Circuit automatically with the 22-slot grid. Click ENTRAR NO CARRO. If local mesh APIs cannot construct the car, the test chassis remains visible and an Output warning explains the problem.
6. To test multiplayer in Studio, use Test > Start with two clients. Only the first player in an unpublished Studio place gets test owner rights. In a published user-owned place the real creator automatically gets owner rights; group rank 255 is accepted for a group-owned place.

**No live Roblox asset publication was performed.** The embedded renderer does not require an asset ID. For an optional manually imported native visual, the orientation can be adjusted with `CarModelYaw` in `src/shared/Config.lua`.
The prototype does not require third-party scripts or admin models.

## Controls
| Keyboard | Gamepad | Action |
|---|---|---|
| W | RT | Throttle |
| S | LT | Brake |
| A / D | Left stick | Steering |
| E | X | Boost (hold) |
| Q | Y | Overtake (hold, only if eligible) |
| R | B | Active Aero (hold in allowed zones) |
| Z / X | LB / RB | Manual gear down / up |
| V | R3 | Camera mode |
| [ / ] | — | Spectator driver selection |
| F2 / F3 / F4 | — | Race Control / Broadcast / Engineer |

## Admin permissions
Edit `src/server/AdminConfig.lua`, e.g. `Admins = {[123456789] = true}`. Use Roblox **UserId**, not display name. The game creator automatically gets OWNER, configured admins get ADMIN, RaceDirectors get DIRECTOR, and Stewards get STEWARD. The server checks permissions on every request. Studio host access is only for unpublished test places; disable it in AdminConfig if not needed.

Commands can be entered in Roblox chat with `/fws` or in the Race Control command box without the prefix. See [all commands](docs/COMMANDS.md).

## Implemented
- 3 original development circuits: Harbor, Summit, Velocity Speedway; generated at runtime, no third-party track assets.
- 22-driver grid, eleven team selections (two drivers per team), equal physics.
- Server-side state and input validation, kinematic bicycle steering, power/drag and grip approximation, basic contact/separation, grass slowdown and recovery.
- ERS (4 MJ working capacity, configurable recharge per lap), boost, aero zones and detection-based overtake eligibility.
- Lap/sector timing with progress validation, invalid laps, grid, lights, race finish and penalties.
- Race Director controls, flags and global speed restrictions (SC/VSC simulated as flags, not a physical AI car).
- Driver HUD, timing tower, minimap, spectator camera modes, assigned engineer telemetry, audit log, original graphics for OBS game capture.
- Owner-only session-local Btools: add/move/delete temporary blocks. Admin fly, freeze, bring, teleport, respawn, kick.

## Important limitations
0.2.0 is a **playable prototype**, not the final sim. Physics use a server-authoritative planar kinematic model, not a wheel-by-wheel suspension/tyre solver. Exact interval timing, sector-specific 2026 rules, real track authorization, tyre compounds/pit stops, weather, radio, persistent league results, external OBS overlay feed and complete localization are later milestones. Steering assist, auto/manual gears, basic fuel and tyre degradation are present. No mechanical damage. Race gaps and minimap positions are approximate. The optimized dynamic mesh uses the original source geometry and a custom livery atlas with team-tinted accent pieces; unique sponsor textures for all 11 teams are future work.
Roblox Studio runtime, 22-client latency and mobile are not tested in this environment. PC and controller are the target.

## 0.2.0 — visual and circuit overhaul

- New compact driving, broadcast and Race Control interface. Press **P** to reopen the paddock while driving; F2/F3/F4 for the other panels.
- Three extended original circuits (2.55–3.15 km), shared-edge triangulated asphalt, wider track, straight 22-car grid, grass tiles, barriers, garages, pit lane and grandstand.
- Tevy model reduced from 11,920 to 6,494 triangles (~45.5% reduction), eight runtime mesh groups, shared 256×256 UV texture atlas, team-colored accents, rotating and steering wheels, animated aero, visual culling beyond 1,250 studs.
- **Automatic local car loading**: scripts construct the optimized model and its texture in each client using EditableMesh/EditableImage. No manual FBX import needed when these APIs work. The server retains authority over vehicle movement.
- In Studio, if Output reports that Mesh/Image APIs are unavailable, open Game/Experience Settings → Security → Allow Mesh / Image APIs (if eligible). Studio must be updated. Once enabled, restart Play. Published games need the explicit permission; see official Roblox EditableMesh documentation.
- If you prefer a permanent native uploaded asset, the optional `tools/upload_car.py` uploads the optimized FBX using a private Roblox Open Cloud key and writes only its asset ID into `src/server/CarAssetConfig.lua`. It does not save the key. The asset must belong to or be shared with the creator. An existing ServerStorage/FWSCarVisual still takes priority; the optimized renderer is the fallback.
- Dynamic model creation and on-screen visuals require Studio playtesting. The offline tests check compressed geometry, exact atlas payload, triangle indices, track projection/ribbon/grid, energy rules, Luau compile and Rojo build. Pit lane is scenery for now, no pit stops yet. Actual FIA-labeled circuits still require licensed data.
