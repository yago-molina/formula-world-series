# Formula World Series | 0.1.0 — playable foundation

Competitive multiplayer single-seater racing prototype for Roblox. PT/EN interface foundation, original branding. The rules are inspired by the FIA 2026 technical and sporting regulations; this is not affiliated with Formula 1, and is not yet a certified physics simulation.

## First run (Windows / VS Code / Rojo 7)
1. Clone or pull this repository: `git pull origin main`.
2. In the repository root open the terminal and run `rojo serve`.
3. Open a Baseplate/new place in Roblox Studio and connect using the Rojo plugin (localhost port 34872). Inspect and approve the sync. Existing unrelated instances are preserved by this project.
4. **For the actual car visual:** Studio > File > Import, choose `assets/fws-26.fbx`. If FBX materials are not retained, try `assets/fws-26.glb` using the supported glTF importer. Keep the imported objects grouped in a Model. Rename the model **FWSCarVisual** and move it to **ServerStorage**. Do this in edit mode (not Play), then save the place. Rojo will preserve it. The model must be the direct child of ServerStorage. Do not insert a random Toolbox chassis.
5. Press Play. The server creates Harbor Test Circuit automatically with the 22-slot grid. Click ENTRAR NO CARRO. Without the imported model the clearly labelled test chassis is automatically used, so scripts can still be tested.
6. To test multiplayer in Studio, use Test > Start with two clients. Only the first player in an unpublished Studio place gets test owner rights. In a published user-owned place the real creator automatically gets owner rights; group rank 255 is accepted for a group-owned place.

**No live Roblox asset publication was performed.** The mesh must be imported once in your Studio account; FBX (embedded textures) and GLB are prepared. If the nose points backward, set `CarModelYaw = 0` in `src/shared/Config.lua`.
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
0.1.0 is a **playable prototype**, not the final sim. Physics use a server-authoritative planar kinematic model, not a wheel-by-wheel suspension/tyre solver. Exact interval timing, sector-specific 2026 rules, animated aero, wheels, real track authorization, tyre compounds/pit stops, weather, radio, persistent league results, external OBS overlay feed and complete localization are later milestones. Steering assist, auto/manual gears, basic fuel and tyre degradation are present. No mechanical damage. Race gaps and minimap positions are approximate. The FBX contains the original source mesh with a custom livery, not a finished set of 11 unique textured cars; team colors are applied to named paint pieces where possible.
Roblox Studio runtime, 22-client latency and mobile are not tested in this environment. PC and controller are the target.
