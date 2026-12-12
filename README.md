# Formula World Series | 0.4.0 — FWS26

Competitive multiplayer single-seater racing prototype for Roblox. PT/EN interface foundation, original branding. The rules are inspired by the FIA 2026 technical and sporting regulations; this is not affiliated with Formula 1, and is not yet a certified physics simulation.

![FWS26 Apex Racing rendered from the optimized GLB in Blender](assets/2026/APX-preview.jpg)

## 0.4.0 — modelo 2026 e circuitos

- [2026 F1 CAR de Abu Saif](https://sketchfab.com/3d-models/2026-f1-car-2ab508a1dc614e9d9c82e29a7c05dfe2), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). A adaptação reduz 714.306 triângulos para 18.520, com oito grupos animáveis, novas normais, UVs e 11 pinturas originais do FWS. Mantenha o crédito também na descrição da experiência publicada.
- [FWS26.glb](assets/2026/FWS26.glb) inclui a pintura APX. As demais texturas PNG usam o mesmo mapeamento. Rojo sincroniza os módulos gerados em src/client/CarMeshes e CarAssetData. O jogo escolhe a textura pelo código da equipe. Não importe o GLB por cima desse modo automático.
- Se a memória de imagens for insuficiente, a pintura passa a usar a cor da equipe. Se o cliente não conseguir criar malhas, aparece o modelo leve. Confira o Output. Para usar deliberadamente uma importação estática, nomeie o Model como FWSCarVisual em ServerStorage e defina UseNativeVisual=true. Esse modo usa a textura importada sem as animações do modo automático. ModelAssetId deve permanecer zero para o modo automático.
- Para regenerar os dados a partir do arquivo original use Blender 4.3.2 com `blender -b -P tools/optimize_2026.py -- /caminho/2026_f1_car.glb` e depois `python tools/pack_2026.py` (numpy, Pillow, zstandard). O intermediário usa /tmp. Os scripts prepare_car.py, pack_car.py e upload_car.py são exclusivos do modelo Tevy antigo.
- Harbor, Summit e Velocity receberam zebras nas curvas, áreas de escape coloridas, sinalização de aproximação em metros até referências de curva, boxes identificados por equipe e nova linha de chegada. Os traçados continuam fictícios e planos.

## First run (Windows / VS Code / Rojo 7)
1. Clone or pull this repository: `git pull origin main`.
2. In the repository root open the terminal and run `rojo serve`.
3. Open a Baseplate/new place in Roblox Studio and connect using the Rojo plugin (localhost port 34872). Inspect and approve the sync. Existing unrelated instances are preserved by this project.
4. **The model is now embedded in the scripts and loads automatically.** If needed, enable Allow Mesh / Image APIs under Experience Settings → Security and restart Play. Check Output for 18520 triangles.
5. Press Play. The server creates Harbor Test Circuit automatically with the 22-slot grid. Click ENTRAR NO CARRO. If local mesh APIs cannot construct the car, the local lightweight car stays visible and an Output warning explains the problem.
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
0.4.0 is a **playable prototype**, not the final sim. Physics use a server-authoritative planar kinematic model, not a wheel-by-wheel suspension/tyre solver. Exact interval timing, sector-specific 2026 rules, real track authorization, tyre compounds/pit stops, weather, radio, persistent league results, external OBS overlay feed and complete localization are later milestones. Steering assist, auto/manual gears, basic fuel and tyre degradation are present. No mechanical damage. Race gaps and minimap positions are approximate. The optimized dynamic mesh uses the original source geometry and a custom livery atlas with team-tinted accent pieces; unique sponsor textures for all 11 teams are future work.
Roblox Studio runtime, 22-client latency and mobile are not tested in this environment. Touch controls target landscape devices.

## Historical notes (0.2.0 and 0.3.0 only, superseded by 0.4.0)

### 0.2.0 — visual and circuit overhaul

- New compact driving, broadcast and Race Control interface. Press **P** to reopen the paddock while driving; F2/F3/F4 for the other panels.
- Three extended original circuits (2.55–3.15 km), shared-edge triangulated asphalt, wider track, straight 22-car grid, grass tiles, barriers, garages, pit lane and grandstand.
- Tevy model reduced from 11,920 to 6,494 triangles (~45.5% reduction), eight runtime mesh groups, shared 256×256 UV texture atlas, team-colored accents, rotating and steering wheels, animated aero, visual culling beyond 1,250 studs.
- **Automatic local car loading**: scripts construct the optimized model and its texture in each client using EditableMesh/EditableImage. No manual FBX import needed when these APIs work. The server retains authority over vehicle movement.
- In Studio, if Output reports that Mesh/Image APIs are unavailable, open Game/Experience Settings → Security → Allow Mesh / Image APIs (if eligible). Studio must be updated. Once enabled, restart Play. Published games need the explicit permission; see official Roblox EditableMesh documentation.
- If you prefer a permanent native uploaded asset, the optional `tools/upload_car.py` uploads the optimized FBX using a private Roblox Open Cloud key and writes only its asset ID into `src/server/CarAssetConfig.lua`. It does not save the key. The asset must belong to or be shared with the creator. An existing ServerStorage/FWSCarVisual still takes priority; the optimized renderer is the fallback.
- Dynamic model creation and on-screen visuals require Studio playtesting. The offline tests check compressed geometry, exact atlas payload, triangle indices, track projection/ribbon/grid, energy rules, Luau compile and Rojo build. Pit lane is scenery for now, no pit stops yet. Actual FIA-labeled circuits still require licensed data.

### 0.3.0 — piloto e transmissão

- No paddock, escolha Assistido ou Simulação antes de entrar. O primeiro usa câmbio e aero automáticos e direção progressiva. O segundo usa marchas manuais, aero manual e uma aproximação de aderência combinada em frenagens e acelerações. As duas opções podem ser ajustadas na terceira página do MFD.
- M ou direcional horizontal troca a página do MFD. G ou direcional para cima alterna Economia, Equilibrado e Ataque (75, 200 e 300 kW de base em aceleração plena, sujeitos aos limites de energia e velocidade). O comando também aceita `ers save`, `ers balanced` e `ers attack`. Os LEDs indicam proximidade da troca por velocidade relativa à marcha, sem simular RPM.
- Em tela sensível ao toque, use o aparelho na horizontal. BRK freia, GAS acelera e OT solicita ultrapassagem quando habilitada. Os botões de troca e aero aparecem no modo manual correspondente.
- F3 abre a transmissão. Clique no cabeçalho GAP/TIME para alternar entre tempo, velocidade e melhor volta. Os intervalos em corrida são estimados.
- A malha automática usa o Tevy LOD1 completo, com normais de superfície, pintura pérola e detalhes por equipe. A versão leve local aparece durante a carga ou em caso de falha. O modelo nativo em ServerStorage/FWSCarVisual tem prioridade e conserva sua própria pintura. Os FBX de 0.2.0 continuam disponíveis como arquivos legados.
- Para regenerar a malha automática na raiz do repositório, rode `blender -b -P tools/prepare_car.py` e `python tools/pack_car.py` com Blender 4.3, Pillow e zstandard. Testes locais com `python tests/verify_asset.py`, `luau tests/*.luau`, `python tests/ui_smoke.py` e `luau-compile --null src/*/*.lua`. O teste de UI usa objetos simulados.
