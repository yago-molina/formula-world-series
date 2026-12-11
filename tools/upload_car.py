"""Optional one-run native asset upload. API key is read privately, never saved.
Run from repository root: python tools/upload_car.py
Requires a Roblox Open Cloud key with asset write permission and matching creator.
The in-game embedded renderer does not require this script.
"""
import getpass, json, pathlib, urllib.request, urllib.error, uuid, time
path=pathlib.Path(__file__).resolve().parent.parent
asset=path/'assets'/'fws-26-optimized.fbx'
kind=input('Creator type (user or group) [user]: ').strip().lower() or 'user'
if kind not in ('user','group'): raise SystemExit('Invalid creator type')
creator=input('Numeric Roblox creator ID: ').strip()
if not creator.isdigit() or int(creator)<=0: raise SystemExit('Invalid creator ID')
key=getpass.getpass('Roblox Open Cloud API key (not stored): ').strip()
if not key: raise SystemExit('Missing key')
origin='https://apis.roblox.com'
def req(url, data=None, extra=None):
    headers={'x-api-key':key}
    headers.update(extra or {})
    with urllib.request.urlopen(urllib.request.Request(url,data=data,headers=headers),timeout=120) as r:return json.load(r)
boundary='fws'+uuid.uuid4().hex
request={'assetType':'Model','displayName':'FWS-26 Optimized','description':'Original FWS livery on CC0 Tevy geometry.','creationContext':{'creator':{('userId' if kind=='user' else 'groupId'):creator}}}
body=bytearray()
for name,value,ctype,filename in [('request',json.dumps(request).encode(),'application/json',None),('fileContent',asset.read_bytes(),'model/fbx',asset.name)]:
    disp=f'Content-Disposition: form-data; name="{name}"'+(f'; filename="{filename}"' if filename else '')
    body.extend(f'--{boundary}\r\n{disp}\r\nContent-Type: {ctype}\r\n\r\n'.encode()+value+b'\r\n')
body.extend(f'--{boundary}--\r\n'.encode())
try:
    result=req(origin+'/assets/v1/assets',bytes(body),{'Content-Type':'multipart/form-data; boundary='+boundary})
    operation=result.get('path')
    if not operation: raise RuntimeError('No operation returned: '+str(result))
    operation=operation.lstrip('/')
    if not operation.startswith('operations/'): raise RuntimeError('Unexpected operation path')
    for i in range(60):
        r=req(origin+'/assets/v1/'+operation)
        if r.get('done'):
            if 'error' in r: raise RuntimeError(str(r['error']))
            data=r.get('response',{})
            aid=data.get('assetId') or str(data.get('path','')).split('/')[-1]
            if not str(aid).isdigit(): raise RuntimeError('Missing asset ID: '+str(data))
            (path/'src/server/CarAssetConfig.lua').write_text('-- Native FWS model uploaded by owner. No API keys stored.\nreturn {ModelAssetId='+str(aid)+'}\n')
            print('Uploaded Model ID:',aid,'— config updated. Save and restart Studio Play.')
            break
        print('Waiting for processing / moderation...',i+1);time.sleep(3)
    else: raise RuntimeError('Still processing; operation '+operation+' — check Creator Dashboard.')
except urllib.error.HTTPError as e:
    raise SystemExit('Roblox returned HTTP '+str(e.code)+': '+e.read().decode(errors='replace'))
