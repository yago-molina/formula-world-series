# Studio acceptance testing

1. Connect Rojo in a new baseplate. Open Output. Play solo. Confirm [FWS] ready and no script errors.
2. Confirm track, spawn grid, tower, minimap, Paddock. Spawn car, accelerate W, brake S, turn A/D. Change camera V. Switch assists and manual gears.
3. Check real FBX model is used (HUD says FWS-26 READY). Check orientation, scale and paint; adjust CarModelYaw only if needed.
4. Drive a full lap, check sectors, last and best lap; cut across grass and ensure invalid lap. Cross starting line in reverse; no lap should be awarded. Test reset and deletion.
5. Check ERS depletion under Boost and recovery on braking. Active Aero works only in zones, Overtake only after detection eligibility.
6. In a two-client local server, connect both players, spawn two cars. Assign race session via owner, grid, five-light countdown, green. Check flags and that unauthorized second client cannot change them. Test penalties and finish.
7. Assign engineer access to second player; verify telemetry graph from the correct driver; remove assignment and confirm other players cannot access private telemetry.
8. Test fly and Btools as owner, plus freeze, teleport and respawn. Btools must not delete or move track parts. Test using non-owner client.
9. Switch circuits with Race Control, respawn each driver, verify track loads and timing resets.
10. Test controller triggers, stick, camera, gears. Verify OBS game capture shows clean UI in broadcast mode.
11. Increase clients gradually to 22 drivers plus staff; measure server FPS, network latency, frame times and camera jitter. Do not publish as a production league until these tests pass.

## 0.2.0 visual acceptance
- Start Play without FWSCarVisual in ServerStorage. Wait for "[FWS] Optimized textured car loaded locally: 6494 triangles." The model should replace the debug body after spawn. If an API warning appears, enable Mesh/Image APIs in Settings → Security and restart Play.
- Confirm all four wheels rotate; front wheels turn; aero components visibly change in permitted zones. Confirm colors differ when choosing a different team.
- Inspect asphalt, curves, grid, garages, barriers and grass while driving. No overlapping asphalt rectangles should remain; ribbon corners should line up.
- Check 1280×720 and 1920×1080 with HUD, timing tower, map, paddock, race control and broadcast mode. Verify P opens/closes menu without obstructing driving by default.

## 0.3.0 Studio acceptance — pending
- Without a native visual, check the lightweight car while loading and confirm the 18,520 triangle message in Output. Inspect wheels, shadows, halo, team accents, nose alignment and both aero states. Disable mesh access and verify lightweight fallback, including respawn and track changes.
- Spawn both profiles. Verify manual gears Z/X, assisted straight-line aero in a permitted zone, combined braking and steering, and E/Q overrides. Compare ERS consumption on the same straight for each mode.
- Cycle MFD pages, test PT/EN, hold touch throttle while steering in landscape, drag fingers outside buttons, then release. Check menu focus and gear changes with a gamepad.
- Use two clients, then a full grid. Switch timing metrics and TV cameras, remove the followed driver, verify engineer telemetry and check client frame time and memory after respawns.

## 0.4.0 Studio checks — pending
- On a fresh Rojo sync, check Output for 18520 triangles. Confirm a stale FWSCarVisual is ignored with UseNativeVisual=false and ModelAssetId=0.
- Spawn two different teams, then a second car for the same team. Inspect the shared skins, wheel axes and flap travel, including with low graphics. Switch tracks and respawn. Compare APX with the Blender preview.
- Confirm approach markers face the driver, the checkerboard is continuous, the rail closes on Summit and Velocity, and all garage signs face pit lane. Verify mesh/image budget fallback and frame times with a full grid.
