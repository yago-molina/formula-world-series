# Run from repository root: blender -b -P tools/prepare_car.py
import bpy, os, math, json, struct
from mathutils import Vector
root=os.getcwd()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(root,'assets/fws-26.glb'))
objs=[o for o in bpy.context.scene.objects if o.type=='MESH']
original=sum(len(o.data.polygons) for o in objs)
# Controlled decimation preserves UV layers / separate wheels and aero assemblies.
for o in objs:
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
    dec=o.modifiers.new('Runtime LOD','DECIMATE');dec.ratio=0.48 if o.name=='body' else 0.61
    bpy.ops.object.modifier_apply(modifier=dec.name)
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
            vs.append([float(p.x),float(p.z),float(p.y),float(uv[0]),float(uv[1])])
        raw.append([group,m,vs])
with open('/tmp/fws-geometry.json','w') as f: json.dump(raw,f,separators=(',',':'))
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.fbx(filepath=os.path.join(root,'assets/fws-26-optimized.fbx'),path_mode='COPY',embed_textures=True,add_leaf_bones=False)
print('Original triangles:',original,'Optimized triangles:',len(raw))
print('Bounds',[(min(v[i] for _,_,vv in raw for v in vv),max(v[i] for _,_,vv in raw for v in vv)) for i in range(3)])
