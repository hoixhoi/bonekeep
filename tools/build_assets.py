#!/usr/bin/env python3
"""Validate the canonical catalog and rebuild UI crops / runtime data.

Requires Pillow. This tool never redetects character poses or replaces artwork.
Use --check in CI to check sources, pixel crops and generated GDScript.
"""
from pathlib import Path
import argparse, hashlib, io, json, math
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]

def path(value):
    p = (ROOT/value).resolve()
    if not p.is_relative_to(ROOT) or not p.is_file():
        raise ValueError(f'Missing or invalid asset: {value}')
    return p

def validate(catalog):
    if catalog['schema_version'] != 1: raise ValueError('Unsupported catalog schema')
    kinds = catalog['actors']
    for kind, actor in kinds.items():
        p = path(actor['sheet'])
        if hashlib.sha256(p.read_bytes()).hexdigest() != actor['source']['sha256']:
            raise ValueError(f'{kind}: artwork differs from its recorded source')
        with Image.open(p) as im:
            if im.mode != 'RGBA' or im.getextrema()[3][0] != 0:
                raise ValueError(f'{kind}: character sheet must have real transparency')
            if actor['layout'] == 'sequence':
                expected = len(actor['frames'])
                animations = actor.get('animations', {})
                if not animations or any(not indices or any(type(n) is not int or not 0 <= n < expected for n in indices) for indices in animations.values()):
                    raise ValueError(f'{kind}: invalid authored animation sequence')
            elif actor['layout'] in ('actions16', 'legacy10'):
                expected = 16 if actor['layout'] == 'actions16' else 10
            else:
                raise ValueError(f'{kind}: unknown animation layout')
            if len(actor['frames']) != expected or len(actor['pivots']) != expected:
                raise ValueError(f'{kind}: inconsistent frame/pivot count')
            if len({tuple(b) for b in actor['frames']}) != expected:
                raise ValueError(f'{kind}: repeated frame crops')
            for box,pivot in zip(actor['frames'],actor['pivots']):
                x,y,w,h = box
                if any(type(n) is not int for n in box) or min(x,y) < 0 or min(w,h) <= 0 or x+w > im.width or y+h > im.height:
                    raise ValueError(f'{kind}: invalid integer frame bounds {box}')
                # Flying units intentionally anchor below the cropped body.
                if len(pivot) != 2 or not all(math.isfinite(n) for n in pivot):
                    raise ValueError(f'{kind}: invalid ground anchor')
            for value in actor['poses'].values():
                indices = value if isinstance(value,list) else [value]
                if any(not 0 <= n < expected for n in indices):
                    raise ValueError(f'{kind}: semantic pose points outside sheet')
            if actor['base_height'] <= 0: raise ValueError(f'{kind}: invalid scale')
    for theme, images in catalog['environments'].items():
        for value in images.values(): path(value)
    for name, effect in catalog.get('vfx', {}).items():
        p = path(effect['path'])
        if hashlib.sha256(p.read_bytes()).hexdigest() != effect['source']['sha256']:
            raise ValueError(f'{name}: effect differs from its recorded source')
        with Image.open(p) as im:
            if im.mode != 'RGBA' or im.getextrema()[3][0] != 0:
                raise ValueError(f'{name}: effect requires transparency')
            for x, y, w, h in effect['frames']:
                if any(type(n) is not int for n in (x,y,w,h)) or min(x,y)<0 or min(w,h)<=0 or x+w>im.width or y+h>im.height:
                    raise ValueError(f'{name}: invalid VFX frame bounds')
    if sorted(p['id'] for p in catalog['ui']['skills']) != list(range(16)):
        raise ValueError('Expected all sixteen skill IDs')
    if len(catalog['ui']['portraits']) != 8: raise ValueError('Expected eight portraits')
    names = {s['name'] for s in catalog['ui']['skills']}
    if any(n not in names for n in catalog['ui']['responses'].values()):
        raise ValueError('Response icon has no matching skill art')

def gd_dict_preloads(values):
    return '{\n' + ',\n'.join(f'    {json.dumps(k)}: preload("res://{v}")' for k,v in sorted(values.items())) + '\n}'

def generated_text(catalog):
    header = 'extends RefCounted\n## Generated from assets/catalog.json by tools/build_assets.py. Do not edit.\n'
    actors = catalog['actors']
    sheets = {a['sheet']:a['sheet'] for a in actors.values()}
    animations = header + 'const SHEETS = '+gd_dict_preloads(sheets)+'\nconst DATA = '+json.dumps(actors,indent=2)+'\n'
    ui = catalog['ui']
    skills = sorted(ui['skills'],key=lambda a:a['id'])
    aliases = {s['name']:s['id'] for s in skills}
    ui_text = header + 'const CAMP_CAST = preload("res://'+ui['portraits']['warrior']['source']+'")\n'
    ui_text += 'const SKILLS = [\n'+',\n'.join(f'    preload("res://{a["path"]}")' for a in skills)+'\n]\n'
    ui_text += 'const PORTRAITS = '+gd_dict_preloads({k:v['path'] for k,v in ui['portraits'].items()})+'\n'
    ui_text += 'const RESPONSES = [\n'+',\n'.join('    SKILLS[%d]' % aliases[ui['responses'][name]] for name in ['guard','disrupt','recover','sidestep'])+'\n]\n'
    env_text = header
    for theme,images in catalog['environments'].items():
        env_text += 'const '+theme.upper()+' = '+gd_dict_preloads(images)+'\n'
    effects = catalog.get('vfx', {})
    vfx_text = header + 'const TEXTURES = '+gd_dict_preloads({k:v['path'] for k,v in effects.items()})+'\n'
    vfx_text += 'const DATA = '+json.dumps(effects,indent=2)+'\n'
    return {'scripts/animation_data.gd':animations, 'scripts/ui_assets.gd':ui_text,
            'scripts/environment_assets.gd':env_text, 'scripts/vfx_assets.gd':vfx_text}

def crop(item):
    with Image.open(path(item['source'])) as source:
        x,y,w,h = item['crop']
        if min(x,y)<0 or min(w,h)<=0 or x+w>source.width or y+h>source.height:
            raise ValueError('Invalid UI crop: '+item['path'])
        image = source.convert('RGBA').crop((x,y,x+w,y+h))
    if 'canvas' in item:
        cw,ch = item['canvas']
        if w>cw or h>ch: raise ValueError('UI crop exceeds canvas')
        canvas = Image.new('RGBA',(cw,ch))
        canvas.paste(image,((cw-w)//2,(ch-h)//2))
        image = canvas
    return image

def run(check=False):
    catalog = json.loads((ROOT/'assets/catalog.json').read_text())
    validate(catalog)
    for item in catalog['ui']['skills']+list(catalog['ui']['portraits'].values()):
        expected = crop(item)
        target = ROOT/item['path']
        if check:
            with Image.open(path(item['path'])) as current:
                if current.size != expected.size or current.convert('RGBA').tobytes() != expected.tobytes():
                    raise ValueError('UI pixels differ from canonical crop: '+item['path'])
        else:
            target.parent.mkdir(parents=True,exist_ok=True)
            buffer = io.BytesIO()
            expected.save(buffer,format='PNG',compress_level=9)
            payload = buffer.getvalue()
            with Image.open(io.BytesIO(payload)) as verified:
                verified.load()
            temporary = target.with_suffix('.png.tmp')
            temporary.write_bytes(payload)
            temporary.replace(target)
    for relative,text in generated_text(catalog).items():
        target = ROOT/relative
        if check:
            if target.read_text() != text: raise ValueError('Stale generated file: '+relative)
        else: target.write_text(text)
    frame_count = sum(len(actor['frames']) for actor in catalog['actors'].values())
    print(f"{'CHECK' if check else 'BUILD'} OK: {len(catalog['actors'])} actors / {frame_count} source frames / 16 skills / 8 portraits / 14 environment layers")

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true')
    run(parser.parse_args().check)
