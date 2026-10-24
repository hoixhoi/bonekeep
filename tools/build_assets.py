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
            layouts = {'actions16': 16, 'legacy10': 10, 'actions5': 5}
            if actor['layout'] not in layouts:
                raise ValueError(f'{kind}: unsupported animation layout')
            expected = layouts[actor['layout']]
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
            if 'preview_bounds' in actor:
                x,y,w,h = actor['preview_bounds']
                fx,fy,fw,fh = actor['frames'][actor['poses']['idle'][0]]
                if any(type(n) is not int for n in [x,y,w,h]) or min(w,h) <= 0 or x < fx or y < fy or x+w > fx+fw or y+h > fy+fh:
                    raise ValueError(f'{kind}: menu preview bounds must fit inside its idle frame')
    for theme, images in catalog['environments'].items():
        for value in images.values(): path(value)
    for value in catalog.get('effects', {}).values(): path(value)
    for item in catalog.get('environment_crops', []):
        if hashlib.sha256(path(item['source']).read_bytes()).hexdigest() != item['sha256']:
            raise ValueError('Environment source differs from recorded artwork: ' + item['source'])
    heroes = {kind for kind, actor in kinds.items() if actor['category'] == 'heroes'}
    if sorted(p['id'] for p in catalog['ui']['skills']) != list(range(len(heroes) * 2)):
        raise ValueError('Expected two contiguous skill IDs per hero')
    if set(catalog['ui']['portraits']) != heroes:
        raise ValueError('Expected one portrait for every hero')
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
    ui_text += 'const EFFECTS = '+gd_dict_preloads(catalog.get('effects', {}))+'\n'
    ui_text += 'const RESPONSES = [\n'+',\n'.join('    SKILLS[%d]' % aliases[ui['responses'][name]] for name in ['guard','disrupt','recover','sidestep'])+'\n]\n'
    env_text = header
    for theme,images in catalog['environments'].items():
        env_text += 'const '+theme.upper()+' = '+gd_dict_preloads(images)+'\n'
    return {'scripts/animation_data.gd':animations, 'scripts/ui_assets.gd':ui_text,'scripts/environment_assets.gd':env_text}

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
    crops = catalog['ui']['skills'] + list(catalog['ui']['portraits'].values()) + catalog.get('environment_crops', [])
    for item in crops:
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
    print(('CHECK' if check else 'BUILD') + ' OK: '
          f"{len(catalog['actors'])} actors / "
          f"{sum(len(a['frames']) for a in catalog['actors'].values())} source frames / "
          f"{len(catalog['ui']['skills'])} skills / {len(catalog['ui']['portraits'])} portraits / "
          f"{sum(len(e) for e in catalog['environments'].values())} environment layers")

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check',action='store_true')
    run(parser.parse_args().check)
