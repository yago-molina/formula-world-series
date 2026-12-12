"""blender -b -P tools/optimize_2026.py -- /path/to/2026_f1_car.glb"""
import bpy,bmesh,os,sys,json,math
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.abspath(sys.argv[-1]))
objs=[o for o in bpy.context.scene.objects if o.type=='MESH']
assert sum(len(o.data.polygons) for o in objs)==714306
raw=[]
for o in objs:
    n=int(o.name.split('_')[1])
    if n==3:continue  # tiny etched detail on antenna
    mesh=o.data
    mesh.transform(o.matrix_world)
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00035)
    bmesh.ops.dissolve_limit(bm,angle_limit=math.radians(3),verts=list(bm.verts),edges=list(bm.edges))
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    budget={2:24,3:60,4:40,5:180,6:340,14:400,15:400,21:3500,23:220,24:220,25:650,35:260,36:260,37:370,38:1300,39:670,40:1400,41:250,42:2350,43:780}.get(n,240)
    if 8<=n<=12:budget=60
    bpy.context.view_layer.objects.active=o
    dec=o.modifiers.new('Race LOD','DECIMATE')
    dec.ratio=min(1,budget/max(1,len(mesh.polygons)))
    bpy.ops.object.modifier_apply(modifier=dec.name)
    mesh=o.data
    mesh.calc_loop_triangles()
    print(n,len(mesh.loop_triangles),flush=True)
    for t in mesh.loop_triangles:
        raw.append([n,[list(mesh.vertices[i].co) for i in t.vertices]])
json.dump(raw,open('/tmp/saif.json','w'))
print('Final',len(raw))
