# FWS26 (0.4.0)

[2026 F1 CAR](https://sketchfab.com/3d-models/2026-f1-car-2ab508a1dc614e9d9c82e29a7c05dfe2) by [Abu Saif](https://sketchfab.com/abuhossain844), [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). Attribution from the supplied GLB metadata. Keep attribution and license with redistributed derivatives and in game credits.

FWS changes include mesh simplification, duplicate removal, component grouping, axis and scale conversion, normals, UV mapping, team artwork and runtime serialization. This covers assets/2026, src/client/CarMeshes and CarAssetData in 0.4.0. The author does not endorse this adaptation.

## Legacy Tevy visual (0.2–0.3)

Original geometry: **Open-Wheel Formula Car** by Tevy, v1 LOD1 (CC0 1.0 Universal).
Source: https://tevy.dev/models/formula-car
Original file: https://tevy.dev/models/formula-car/v1/lod1.glb
License: https://creativecommons.org/publicdomain/zero/1.0/

Adapted for Formula World Series: decoded meshopt geometry, replaced original KTX2 maps with custom graphite/lime livery and carbon texture, converted to FBX with Blender. No official team trademarks or logos included. Geometry is not newly modeled. The exact geometry is a generic open-wheel car, not a claimed homologated FIA 2026 car.
Files: fws-26.fbx (Studio import), fws-26.glb (alternative), fws-26-livery.png, carbon.png.

0.2.0 additions: fws-26-optimized.fbx (6,494 triangles), fws-runtime-atlas.png (original FWS palette and texture atlas), and embedded compressed geometry/texture data in src/client/CarAssetData.lua. Optimized from the same CC0 model, not a separate newly modeled vehicle. Source preparation scripts are in tools/.

0.3.0: restored full LOD1 geometry (11,920 triangles) and authored normals from the Tevy source. Runtime pearl/red atlas derived from the FWS skin. Legacy FBX and GLB files unchanged.
