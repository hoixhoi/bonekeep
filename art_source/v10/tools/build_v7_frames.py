"""Rebuild isolated sprite frames from generated source sheets; requires Pillow/numpy/scipy."""
from pathlib import Path
import json,io
import numpy as np
from PIL import Image
from scipy.ndimage import label,find_objects,binary_dilation
p=Path(__file__).resolve().parents[1]
f=p/'scripts/animation_data.gd';data=json.loads(f.read_text().split('const DATA = ',1)[1])
for path in sorted((p/'assets/animations/source_v7').glob('*.png')):
 kind=path.stem; im=Image.open(path).convert('RGBA'); ar=np.array(im);labs,n=label(ar[:,:,3]>100); objs=find_objects(labs)
 comps=[]
 for idx,b in enumerate(objs):
  area=int((labs[b]==idx+1).sum())
  if area>10000: comps.append((idx+1,b,area))
 assert len(comps)==10,(kind,len(comps))
 comps.sort(key=lambda v:((v[1][0].start+v[1][0].stop)/2))
 comps=sorted(comps[:5],key=lambda v:v[1][1].start)+sorted(comps[5:],key=lambda v:v[1][1].start)
 sheet=Image.new('RGBA',(2560,1024));frames=[];pivots=[]
 for i,(idx,b,area) in enumerate(comps):
  y0=max(0,b[0].start-3);y1=min(im.height,b[0].stop+3);x0=max(0,b[1].start-3);x1=min(im.width,b[1].stop+3)
  crop=ar[y0:y1,x0:x1].copy();mask=binary_dilation(labs[y0:y1,x0:x1]==idx,iterations=2);crop[:,:,3]*=mask
  sprite=Image.fromarray(crop);assert sprite.width<512 and sprite.height<512
  ox=(i%5)*512;oy=(i//5)*512;sheet.paste(sprite,(ox,oy))
  yy,xx=np.where((crop[:,:,3]>100)&(np.indices(crop.shape[:2])[0]>crop.shape[0]*.78));pivot=float(np.median(xx))
  frames.append([ox,oy,sprite.width,sprite.height]);pivots.append([pivot,sprite.height-3])
  if i==0: base=sprite.height-6
 buffer=io.BytesIO();sheet.save(buffer,format='PNG');dest=p/'assets/animations'/('v7_'+kind+'.png');dest.write_bytes(buffer.getvalue());Image.open(dest).load()
 data[kind]={'sheet':'v7_'+kind+'.png','frames':frames,'pivots':pivots,'base_height':base}
f.write_text('extends RefCounted\n## Isolated v7 frames: see tools/build_v7_frames.py\nconst DATA = '+json.dumps(data,indent=2)+'\n')
(p/'assets/animations/regions.json').write_text(json.dumps(data,indent=2))
