# Requires Pillow and zstandard. Uses Blender-exported intermediate geometry.
from PIL import Image, ImageDraw
from pathlib import Path
from collections import defaultdict
import json, struct, base64, zstandard, math
raw=json.load(open('/tmp/fws-geometry.json'))
root=Path('.')
atlas=Image.new('RGBA',(256,256),(24,26,30,255))
carbon=Image.open(root/'assets/carbon.png').convert('RGBA').resize((60,60),Image.Resampling.LANCZOS)
# Neutral pearl, deep blue and red pinstripes for the runtime skin.
colors={(20,26,33):(211,220,233),(31,43,52):(244,247,252),(37,53,63):(155,171,199),(171,240,40):(227,32,54),(235,246,237):(30,36,59)}
source=Image.open(root/'assets/fws-26-livery.png').convert('RGB')
source.putdata([colors[p] for p in (source.get_flattened_data() if hasattr(source,"get_flattened_data") else source.getdata())])
paint=source.convert("RGBA").resize((124,124),Image.Resampling.LANCZOS)
atlas.paste(paint,(2,2)); atlas.paste(carbon,(130,2))
palette={'dark':(22,24,28),'tire':(33,34,36),'rim':(59,64,70),'wheel_nut':(160,168,173),'brake_duct':(30,34,38),'helmet':(235,239,241),'visor':(34,44,54),'suit':(63,72,87),'mirror':(190,202,211),'rain_light':(235,37,45),'exhaust':(145,134,120),'titanium':(162,163,164),'pad':(48,49,54),'plank':(115,87,64),'glove':(29,32,36),'display':(13,67,62),'accent':(255,255,255),'secondary':(165,176,201),'primary':(34,42,55)}
swatch={}
d=ImageDraw.Draw(atlas)
for i,(k,c) in enumerate(palette.items()):
 x=4+(i%10)*24;y=140+(i//10)*28
 d.rectangle((x,y,x+19,y+19),fill=(*c,255));swatch[k]=((x+9.5)/256,(y+9.5)/256)
atlas.save(root/'assets/fws-runtime-atlas.png',optimize=True)
def tileuv(m,u,v,g):
 if 'paint_primary' in m and 'body' in m:
  return ((2+123*max(0,min(1,u)))/256,(2+123*(1-max(0,min(1,v))))/256)
 if 'carbon' in m or 'wheel_cover' in m:
  # UVs outside the first tile intentionally fold into the weave.
  return ((130+59*(u%1))/256,(2+59*((1-v)%1))/256)
 if 'paint_accent' in m: return swatch['accent']
 if 'paint_secondary' in m:return swatch['secondary']
 if 'paint_primary' in m:return swatch['primary']
 for k in sorted(palette,key=len,reverse=True):
  if k in m:return swatch[k]
 return swatch['dark']
mins=[min(v[i] for _,_,vv in raw for v in vv) for i in range(3)]
maxs=[max(v[i] for _,_,vv in raw for v in vv) for i in range(3)]
scale=19.5/(maxs[2]-mins[2])
# source nose +Z in glTF -> Blender -Y -> Roblox -Z. Center longitudinally.
cx=(mins[0]+maxs[0])/2;cz=(mins[2]+maxs[2])/2
groups=defaultdict(list)
for g,m,vs in raw:
 t=[]
 for x,y,z,u,v,nx,ny,nz in vs:
  uv=tileuv(m,u,v,g)
  t.append(((x-cx)*scale,(y-mins[1])*scale-1.7,(z-cz)*scale,*uv,nx,ny,nz))
 groups[g].append([t[0],t[2],t[1]])  # reflection changes winding
compress=zstandard.ZstdCompressor(level=12)
def b64(x):return base64.b64encode(compress.compress(x)).decode()
out=['-- Generated from CC0 Tevy geometry; do not hand edit.','return {','    atlasSize=256,','    texture="'+b64(atlas.tobytes())+'",','    groups={']
total=0
for g,triangles in sorted(groups.items()):
 mid=[(min(v[i] for t in triangles for v in t)+max(v[i] for t in triangles for v in t))/2 for i in range(3)]
 seen={}; verts=[]; faces=[]
 for t in triangles:
  ids=[]
  for x,y,z,u,v,nx,ny,nz in t:
   q=(round((x-mid[0])*1000),round((y-mid[1])*1000),round((z-mid[2])*1000),round(u*65535),round(v*65535),round(nx*127),round(ny*127),round(nz*127))
   if q not in seen:seen[q]=len(verts);verts.append(q)
   ids.append(seen[q])
  if len(set(ids))==3:faces.append(ids)
 vb=b''.join(struct.pack('<hhhHHbbb',*v) for v in verts);fb=b''.join(struct.pack('<HHH',*f) for f in faces)
 out.append('        {name="%s", center={%.6f,%.6f,%.6f}, vertices=%d, triangles=%d, v="%s", f="%s"},'%(g,*mid,len(verts),len(faces),b64(vb),b64(fb)))
 print(g,len(verts),len(faces),mid)
 total+=len(faces)
out.extend(['    },','    triangles=%d,'%total,'}'])
(root/'src/client/CarAssetData.lua').write_text('\n'.join(out)+'\n')
print('Total runtime triangles',total,'atlas bytes',len(atlas.tobytes()))
