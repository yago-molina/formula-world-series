import pathlib,re,base64,struct,zstandard
from PIL import Image
root=pathlib.Path(__file__).resolve().parent.parent
data=(root/'src/client/CarAssetData.lua').read_text()
dec=zstandard.ZstdDecompressor()
texture=re.search(r'texture="([^"]+)"',data).group(1)
atlas=dec.decompress(base64.b64decode(texture))
assert len(atlas)==256*256*4
assert atlas==Image.open(root/'assets/fws-runtime-atlas.png').convert("RGBA").tobytes()
triangles=0;names=set()
for name,vc,fc,vs,fs in re.findall(r'name="([^"]+)", center=\{[^}]+\}, vertices=(\d+), triangles=(\d+), v="([^"]+)", f="([^"]+)"',data):
    v=int(vc);f=int(fc);vd=dec.decompress(base64.b64decode(vs));fd=dec.decompress(base64.b64decode(fs))
    assert len(vd)==v*13 and len(fd)==f*6 and v<60000
    assert all(len(set(ids))==3 and max(ids)<v for ids in struct.iter_unpack("<HHH",fd))
    assert all(125**2 < x*x+y*y+z*z < 129**2 for *_,x,y,z in struct.iter_unpack("<hhhHHbbb",vd))
    names.add(name);triangles+=f
assert names=={'body','accent','front_aero','rear_aero','wheel_FL','wheel_FR','wheel_RL','wheel_RR'}
assert triangles==11920
print('PASS embedded geometry, UV atlas, and triangle indexing:',triangles,'triangles,',len(names),'mesh groups')
