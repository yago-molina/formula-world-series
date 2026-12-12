"""Check all liveries and compare the actual game mesh with the standalone GLB."""
import pathlib,re,base64,struct,zstandard,json
from PIL import Image
root=pathlib.Path(__file__).resolve().parent.parent
client=root/'src/client'
assets=root/'assets/2026'
data=(client/'CarAssetData.lua').read_text()
dec=zstandard.ZstdDecompressor()
codes=re.findall(r'short="(\w+)"',(root/'src/shared/Config.lua').read_text())
skins=dict(re.findall(r'([A-Z]{3})="([^"]+)"',data))
assert len(set(skins.values()))==11 and set(skins)==set(codes)
for code,encoded in skins.items():
    atlas=dec.decompress(base64.b64decode(encoded))
    assert len(atlas)==256*256*4 and atlas==Image.open(assets/(code+'.png')).convert("RGBA").tobytes()
glb=(assets/'FWS26.glb').read_bytes()
magic,version,length,n=struct.unpack_from('<4sIII',glb)
assert (magic,version,length)==(b'glTF',2,len(glb))
doc=json.loads(glb[20:20+n])
def view(i):
    v=doc['bufferViews'][i]
    start=28+n+v['byteOffset']
    return glb[start:start+v['byteLength']]
assert view(doc['images'][0]['bufferView'])==(assets/'APX.png').read_bytes()
names=set()
triangles=0
for mesh in doc['meshes']:
    name=mesh['name']
    assert 'WaitForChild("'+name+'")' in data
    module=(client/'CarMeshes'/(name+'.lua')).read_text()
    assert len(module)<190000
    center,vc,fc,vs,fs=re.search(r'center=\{([^}]+)\}, vertices=(\d+), triangles=(\d+), v="([^"]+)", f="([^"]+)"',module).groups()
    v=int(vc);f=int(fc);vd=dec.decompress(base64.b64decode(vs));fd=dec.decompress(base64.b64decode(fs))
    assert len(vd)==v*13 and len(fd)==f*6 and v<60000
    prim=mesh['primitives'][0]
    assert view(doc['accessors'][prim['indices']]['bufferView'])==fd
    assert doc['accessors'][prim['attributes']['POSITION']]['count']==v
    assert all(len(set(ids))==3 and max(ids)<v for ids in struct.iter_unpack("<HHH",fd))
    assert all(125**2 < x*x+y*y+z*z < 129**2 for *_,x,y,z in struct.iter_unpack("<hhhHHbbb",vd))
    if name.startswith('wheel'):
        x,y,z=map(float,center.split(','))
        assert (x<0)==name.endswith('L') and (z<0)==('_F' in name)
        assert abs(y-1.164+1.7)<.01
    names.add(name);triangles+=f
assert names=={'body','paint','front_aero','rear_aero','wheel_FL','wheel_FR','wheel_RL','wheel_RR'}
assert triangles==18520 and 'triangles=18520}' in data
print('PASS GLB and embedded model:',triangles,'triangles,',len(names),'groups,',len(skins),'liveries')
