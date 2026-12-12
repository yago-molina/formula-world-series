# Run from repository root: blender -b -P tools/prepare_car.py
import bpy, os, math, json, struct
from mathutils import Vector
root=os.getcwd()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(root,'assets/fws-26.glb'))
objs=[o for o in bpy.context.scene.objects if o.type=='MESH']
original=sum(len(o.data.polygons) for o in objs)
# Embed full LOD1. The separate optimized FBX remains the legacy export.
raw=[]
for o in objs:
    mesh=o.data;mesh.calc_loop_triangles()
    uv_layer=mesh.uv_layers.active.data if mesh.uv_layers.active else None
    for tri in mesh.loop_triangles:
        mat=o.data.materials[tri.material_index] if tri.material_index<len(o.data.materials) else None
        m=mat.name if mat else 'dark'
        group='body'
        if 'wheel_' in o.name and 'steering' not in o.name: group=o.name.split('_mesh')[0]
        elif 'front_wing' in o.name: group='front_aero'
        elif 'drs_flap' in o.name: group='rear_aero'
        elif 'paint_accent' in m or 'paint_secondary' in m: group='accent'
        vs=[]
        for vi,li in zip(tri.vertices,tri.loops):
            p=o.matrix_world@mesh.vertices[vi].co
            uv=uv_layer[li].uv if uv_layer else (0,0)
            normal=(o.matrix_world.to_3x3().inverted().transposed()@mesh.corner_normals[li].vector).normalized()
            vs.append([float(p.x),float(p.z),float(p.y),float(uv[0]),float(uv[1]),normal.x,normal.z,normal.y])
        raw.append([group,m,vs])
with open('/tmp/fws-geometry.json','w') as f: json.dump(raw,f,separators=(',',':'))
bpy.ops.object.select_all(action='SELECT')
print('Original triangles:',original,'Runtime triangles:',len(raw))
print('Bounds',[(min(v[i] for _,_,vv in raw for v in vv),max(v[i] for _,_,vv in raw for v in vv)) for i in range(3)])
