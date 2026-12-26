#!/usr/bin/env python3
"""Pack reviewed original and generated poses into isolated 18-frame atlases.

Source artwork is immutable. This deterministic packing step consumes reviewed
crop/pivot manifests; it never detects poses or paints replacement artwork.
"""
from pathlib import Path
import argparse
import copy
import hashlib
import json
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'art_source/animation_repairs'
PADDING = 8


def read(path):
    return json.loads(path.read_text())


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def correction_hashes(payload):
    sources=payload.get('sources',{})
    if isinstance(sources,list):
        return {item['path']:item['sha256'] for item in sources}
    return {relative:item['sha256'] for relative,item in sources.items()}


def extract(path, box, pivot, scale=1.0):
    x, y, w, h = box
    with Image.open(path) as source:
        assert min(x,y) >= 0 and x+w <= source.width and y+h <= source.height, (path,box)
        image = source.convert('RGBA').crop((x,y,x+w,y+h))
    bounds = image.getchannel('A').getbbox()
    assert bounds, (path,box,'empty pose')
    image = image.crop(bounds)
    px, py = pivot[0]-bounds[0], pivot[1]-bounds[1]
    if scale != 1.0:
        size = (max(1,round(image.width*scale)),max(1,round(image.height*scale)))
        image = image.resize(size,Image.Resampling.NEAREST)
        px,py = px*scale,py*scale
        bounds=image.getchannel('A').getbbox()
        assert bounds, (path,box,'empty scaled pose')
        image=image.crop(bounds)
        px,py=px-bounds[0],py-bounds[1]
    return image,[px,py]


def run():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--actor',action='append',help='Only rebuild selected actors.')
    args=parser.parse_args()
    originals=read(SOURCE/'original_actors.json')
    catalog=read(ROOT/'assets/catalog.json')
    extensions={}
    for group in ['legacy','actions','walk']:
        manifest=SOURCE/group/'manifest.json'
        if manifest.exists():
            payload=read(manifest)
            extensions.update(payload.get('actors',payload))
    repairs_path=ROOT/'docs/art/animation_crop_audit.json'
    repairs_payload=read(repairs_path) if repairs_path.exists() else {}
    repairs=repairs_payload.get('corrections',{})
    recorded_hashes=correction_hashes(repairs_payload)
    for manifest in sorted(SOURCE.glob('*_crops/manifest.json')):
        payload=read(manifest)
        recorded_hashes.update(correction_hashes(payload))
        for kind,corrections in payload['corrections'].items():
            repairs.setdefault(kind,{}).update(corrections)
    selected=args.actor or list(originals)
    missing=[kind for kind in selected if kind not in extensions]
    if missing:
        raise SystemExit('Missing reviewed generated poses: '+', '.join(missing))
    # Verify reviewed correction sources before writing any derived artwork.
    for kind in selected:
        for correction in repairs.get(kind,{}).values():
            relative=correction.get('path',originals[kind]['sheet'])
            if relative==originals[kind]['sheet']:
                continue
            expected=correction.get('sha256',recorded_hashes.get(relative))
            if not expected or digest(ROOT/relative)!=expected:
                raise ValueError(f'{kind}: correction source differs from its recorded hash: {relative}')
            correction['sha256']=expected
    for kind in selected:
        original=originals[kind]
        extra=extensions[kind]
        assert len(extra['frames'])==18-len(original['frames']),kind
        actor=copy.deepcopy(original)
        poses=[]
        for index,(box,pivot) in enumerate(zip(original['frames'],original['pivots'])):
            correction=repairs.get(kind,{}).get(str(index),{})
            path=ROOT/correction.get('path',original['sheet'])
            poses.append(extract(path,correction.get('crop',box),correction.get('pivot',pivot),correction.get('scale',1.0)))
        for index, item in enumerate(extra['frames'], start=len(original['frames'])):
            correction = repairs.get(kind, {}).get(str(index))
            if correction:
                poses.append(extract(ROOT/correction['path'], correction['crop'],
                                     correction['pivot'], correction.get('scale', 1.0)))
            else:
                poses.append(extract(ROOT/item.get('path',extra['path']),item['crop'],item['pivot'],extra['scale']))
        if original['layout']=='legacy10':
            actor['poses'].update(idle=[0,10],recovery=11,cast_windup=12,cast_impact=13,
                                  falling=14,special_windup=15,special_impact=16,guard=17)
        elif len(original['poses']['walk'])==2:
            actor['poses'].update(walk=[2,16,3,17],guard=15)
        else:
            actor['poses'].update(special_impact=16,guard=17)
        cw=max(im.width for im,_ in poses)+2*PADDING
        ch=max(im.height for im,_ in poses)+2*PADDING
        atlas=Image.new('RGBA',(cw*6,ch*3))
        actor['frames'],actor['pivots'],actor['frame_cells']=[],[],[]
        for index,(image,pivot) in enumerate(poses):
            cx,cy=(index%6)*cw,(index//6)*ch
            x,y=cx+(cw-image.width)//2,cy+(ch-image.height)//2
            atlas.paste(image,(x,y))
            actor['frames'].append([x,y,image.width,image.height])
            actor['pivots'].append(pivot)
            actor['frame_cells'].append([cx,cy,cw,ch])
        relative=f'assets/characters/{original["category"]}/actions/{kind}.png'
        target=ROOT/relative
        target.parent.mkdir(parents=True,exist_ok=True)
        atlas.save(target,compress_level=9)
        actor['sheet']=relative
        actor['layout']='actions18'
        actor['visibility_reference']={
            'poses':copy.deepcopy(original['poses']),
            'base_height':original['base_height'],
            'extents':[[pivot[0],box[2]-pivot[0]] for box,pivot in zip(original['frames'],original['pivots'])]}
        actor['derivation']={'original_sheet':original['sheet'],
                             'original_source':copy.deepcopy(original['source']),
                             'original_frames':original['frames'],'original_pivots':original['pivots'],
                             'manifest':'art_source/animation_repairs/original_actors.json',
                             'generated_sheet':extra['path'],'generated_sha256':digest(ROOT/extra['path']),
                             'extension':copy.deepcopy(extra),'corrections':copy.deepcopy(repairs.get(kind,{}))}
        actor['source']=dict(original['source'],path=relative,sha256=digest(target))
        idle = original['poses']['idle'][0]
        if repairs.get(kind, {}).get(str(idle), {}).get('preview_full_frame'):
            actor['preview_bounds'] = actor['frames'][idle].copy()
        elif 'preview_bounds' in actor:
            # Preserve the reviewed idle silhouette relative to its anchor when
            # the packer trims transparent margins and moves the pose.
            x, y, width, height = original['preview_bounds']
            source_x, source_y = original['frames'][idle][:2]
            packed_x, packed_y = actor['frames'][idle][:2]
            old_pivot = original['pivots'][idle]
            new_pivot = actor['pivots'][idle]
            actor['preview_bounds'] = [
                round(x - source_x - old_pivot[0] + packed_x + new_pivot[0]),
                round(y - source_y - old_pivot[1] + packed_y + new_pivot[1]),
                width, height,
            ]
        catalog['actors'][kind]=actor
        # Review at a common panel size only; runtime retains per-actor dimensions.
        review=Image.new('RGB',(1200,720),(24,29,43))
        draw=ImageDraw.Draw(review)
        left=max(pivot[0] for _,pivot in poses)
        right=max(image.width-pivot[0] for image,pivot in poses)
        above=max(pivot[1] for _,pivot in poses)
        below=max(image.height-pivot[1] for image,pivot in poses)
        review_scale=min(184/(left+right),190/(above+below))
        for index,(image,pivot) in enumerate(poses):
            role='/'.join(k for k,v in actor['poses'].items() if index in (v if isinstance(v,list) else [v]))
            panel=image.resize((max(1,round(image.width*review_scale)),max(1,round(image.height*review_scale))),Image.Resampling.NEAREST)
            x,y=(index%6)*200,(index//6)*240
            foot_x,foot_y=x+8+left*review_scale,y+10+above*review_scale
            draw.line((x+4,round(foot_y),x+196,round(foot_y)),fill=(56,68,81))
            review.paste(panel,(round(foot_x-pivot[0]*review_scale),round(foot_y-pivot[1]*review_scale)),panel)
            draw.ellipse((foot_x-1,foot_y-1,foot_x+1,foot_y+1),fill=(229,179,85))
            draw.text((x+6,y+214),f'{index}: {role}',fill='white')
        preview=ROOT/f'previews/animation_repairs/{kind}.png'
        preview.parent.mkdir(parents=True,exist_ok=True)
        review.save(preview)
        print(f'{kind}: 18 poses, {atlas.width}x{atlas.height}, native body height {actor["base_height"]}')
    (ROOT/'assets/catalog.json').write_text(json.dumps(catalog,indent=2)+'\n')


if __name__=='__main__':
    run()
