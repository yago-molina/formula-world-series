"""Run after optimize_2026.py. Requires numpy, Pillow and zstandard."""
import json,numpy as np,re,base64,struct,zstandard
from PIL import Image,ImageDraw
from pathlib import Path
from collections import defaultdict
dest=Path('assets/2026')
client=Path('src/client')
dest.mkdir(exist_ok=True)
(client/'CarMeshes').mkdir(exist_ok=True)
def b64(x):
    return base64.b64encode(zstandard.ZstdCompressor(level=14).compress(x)).decode()
teams=re.findall(r'short="(\w+)", color=Color3.fromRGB\(([^)]*)',Path('src/shared/Config.lua').read_text())
trim=['#fff3db','#28e4ed','#fb3748','#78e8ff','#fff2a6','#fafaef','#f03542','#f2a8ff','#ffdd6e','#ffffff','#d8b782']
ink=['#161d2f','#101b26','#0c1640','#21212d','#063832','#102452','#142844','#231339','#4a153a','#181d26','#351620']
out=['local meshes=script.Parent:WaitForChild(\"CarMeshes\")','-- Abu Saif, 2026 F1 CAR, CC BY 4.0. See assets/LICENSE.md','return {atlasSize=256,skins={']
for i,(code,rgb) in enumerate(teams):
    main=tuple(map(int,rgb.split(',')))
    im=Image.new('RGBA',(256,256),main)
    d=ImageDraw.Draw(im)
    # X along the chassis, Y across. Mirrored swept stripes and cockpit spine.
    for k in [-1,1]:
        def band(points,color):
            d.polygon([(x,104+k*y) for x,y in points],fill=color)
        h=36+i%4*7
        band([(0,9),(68,14),(147,h),(200,25),(255,32),(255,105),(0,105)],ink[i])
        band([(0,8),(68,13),(147,h-3),(201,24),(161,h+6),(68,16)],trim[i])
        band([(93,94),(146,h+13),(240,41),(255,72),(160,h+16)],main)
        for j in range(2+i%4):
            x=115+7*j
            band([(x,76),(x+3,76),(x+22,h+8),(x+19,h+8)],trim[i])
        band([(9,0),(41+i*2,3),(96,1),(10,1)],trim[i])
    d.polygon([(145,104),(190,96-i%3*2),(250,104),(190,112+i%3*2)],ink[i])
    d.line((164,104,224,104),fill=trim[i],width=2)
    # Shared material swatches, accessible even without EditableImage.
    for j,c in enumerate(['#171921','#27282b','#3c414d','#acb2bd','#f42929',main,trim[i],ink[i]]):
        d.rectangle((32*j,212,32*j+31,255),c)
    im.save(dest/(code+'.png'),optimize=True)
    out.append(code+'="'+b64(im.tobytes())+'",')
out+=['},groups={']
by=defaultdict(list)
for n,t in json.load(open('/tmp/saif.json')):by[n].append(t)
def components(ts):
 parent=list(range(len(ts)))
 def root(i):
  while parent[i]!=i:
   parent[i]=parent[parent[i]]
   i=parent[i]
  return i
 seen={}
 for i,t in enumerate(ts):
  for v in t:
   j=seen.setdefault(tuple(v),i)
   parent[root(j)]=root(i)
 groups=defaultdict(list)
 for i,t in enumerate(ts):groups[root(i)].append(t)
 return sorted(groups.values(),key=len,reverse=True)
groups=defaultdict(list)
scale=19.5/(5.88-.52)
for n,ts in by.items():
    for component in components(ts):
        x,y,z=np.mean(component,(0,1))
        group='body'
        if n in (40,41,42,43) or (n==17 and abs(x)>.55):
            group='wheel_'+('F' if y<3 else 'R')+('L' if x>0 else 'R')
        elif n==37:group='front_aero'
        elif n in (28,31,5) and y>5.6:group='rear_aero'
        elif n in (21,14,15,39,18,19) or (n==38 and y>5):group='paint'
        swatch={4:4,5:3,6:3,14:5,15:5,18:5,19:5,28:6,35:2,36:2,37:5,38:7,39:5,40:2,41:2,42:1,43:1}.get(n,0)
        for t in component:
            tri=[]
            for a,b,c in t:
                u,v=(32*swatch+16)/256,234/256
                if group=='paint' and n in (21,38,39):
                    u=np.clip((b-.5)/5.41,.01,.99)
                    v=(104+np.clip(a*138,-100,100))/256
                tri.append((round(-a*scale,3),round((c+.391)*scale-1.7,3),round((b-3.2)*scale,3),u,v))
            groups[group].append(tri)
# glTF with one shared image, one node per moving group.
doc=dict(asset=dict(version='2.0',copyright='2026 F1 CAR by Abu Saif, CC BY 4.0. FWS adaptation'),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],bufferViews=[],accessors=[],textures=[dict(source=0)],materials=[dict(doubleSided=True,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicFactor=.18,roughnessFactor=.48))])
binary=bytearray()
def view(data):
    binary.extend(bytes(-len(binary)%4))
    doc['bufferViews'].append(dict(buffer=0,byteOffset=len(binary),byteLength=len(data)))
    binary.extend(data)
    return len(doc['bufferViews'])-1
def accessor(a,kind):
    spec=dict(bufferView=view(a.tobytes()),componentType=5123 if kind=='SCALAR' else 5126,count=len(a),type=kind)
    if kind=='VEC3':spec.update(min=a.min(0).tolist(),max=a.max(0).tolist())
    doc['accessors'].append(spec)
    return len(doc['accessors'])-1
total=0
for name,tris in sorted(groups.items()):
    arr=np.array(tris)
    p=arr[:,:,:3]
    normal=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0])
    length=np.linalg.norm(normal,axis=1)
    ok=length>1e-6
    arr=arr[ok]
    _,unique=np.unique(np.sort(np.unique(arr[:,:,:3].reshape(-1,3),axis=0,return_inverse=True)[1].reshape(-1,3),axis=1),axis=0,return_index=True)
    unique.sort()
    arr=arr[unique]
    normal=(normal[ok]/length[ok,None])[unique]
    # Smooth contiguous surfaces while retaining creases and aero edges.
    neighbors=defaultdict(list)
    for face,vec in zip(arr,normal):
        for v in face:neighbors[tuple(v[:3])].append(vec)
    center=(arr[:,:,:3].min((0,1))+arr[:,:,:3].max((0,1)))/2
    center=np.round(center,3)
    verts=[];faces=[];seen={}
    for face,vec in zip(arr,normal):
        ids=[]
        for v in face:
            ns=np.array(neighbors[tuple(v[:3])])
            avg=ns[ns@vec>.68].sum(0)
            q=tuple(np.rint(np.r_[(v[:3]-center)*1000,v[3:]*65535,avg*127/np.linalg.norm(avg)]).astype(int))
            if q not in seen:seen[q]=len(verts);verts.append(q)
            ids.append(seen[q])
        if len(set(ids))==3:faces.append(ids)
    vb=b''.join(struct.pack('<hhhHHbbb',*v) for v in verts)
    fb=b''.join(struct.pack('<HHH',*f) for f in faces)
    module='return {name="%s", center={%.6f,%.6f,%.6f}, vertices=%d, triangles=%d, v="%s", f="%s"}\n'%(name,*center,len(verts),len(faces),b64(vb),b64(fb))
    (client/'CarMeshes'/(name+'.lua')).write_text(module)
    out.append('require(meshes:WaitForChild("'+name+'")),')
    total+=len(faces)
    print(name,len(verts),len(faces),center,len(module))
    a=np.array(verts,dtype=float)
    normals=a[:,5:]
    attrs=dict(POSITION=accessor((a[:,:3]/1000/scale).astype('<f4'),'VEC3'),NORMAL=accessor((normals/np.linalg.norm(normals,axis=1)[:,None]).astype('<f4'),'VEC3'),TEXCOORD_0=accessor((a[:,3:5]/65535).astype('<f4'),'VEC2'))
    doc['scenes'][0]['nodes'].append(len(doc['nodes']))
    doc['nodes'].append(dict(mesh=len(doc['meshes']),name=name,translation=(center/scale).tolist()))
    doc['meshes'].append(dict(name=name,primitives=[dict(attributes=attrs,material=0,indices=accessor(np.array(faces,dtype='<u2').flatten(),'SCALAR'))]))
out.append('},triangles=%d}'%total)
(client/'CarAssetData.lua').write_text('\n'.join(out)+'\n')
doc['images']=[dict(mimeType='image/png',bufferView=view((dest/'APX.png').read_bytes()))]
doc['buffers']=[dict(byteLength=len(binary))]
def chunk(data,kind,pad):
    data+=pad*(-len(data)%4)
    return struct.pack('<I4s',len(data),kind)+data
payload=chunk(json.dumps(doc,separators=(',',':')).encode(),b'JSON',b' ')+chunk(binary,b'BIN\0',b'\0')
(dest/'FWS26.glb').write_bytes(struct.pack('<4sII',b'glTF',2,len(payload)+12)+payload)
print(total)
