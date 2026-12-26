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

def validate_actions18(kind, actor, image):
    """Validate isolated display artwork and the immutable gameplay geometry."""
    def fail(message):
        raise ValueError(f'{kind}: {message}')

    poses = actor['poses']
    roles = ('attack_windup', 'attack_impact', 'recovery', 'cast_windup',
             'cast_impact', 'hurt', 'falling', 'down', 'victory',
             'special_windup', 'special_impact', 'guard')
    if len(poses.get('idle', [])) != 2 or len(poses.get('walk', [])) != 4:
        fail('actions18 requires two idle and four walking poses')
    if any(role not in poses or type(poses[role]) is not int for role in roles):
        fail('actions18 requires every named action pose')
    indices = poses['idle'] + poses['walk'] + [poses[role] for role in roles]
    if set(indices) != set(range(18)):
        fail('actions18 roles must use eighteen distinct frames')

    cells = actor.get('frame_cells', [])
    if len(cells) != 18:
        fail('actions18 requires eighteen explicit frame cells')
    alpha = image.getchannel('A')
    occupied = []
    content_hashes = set()
    for index, (cell, frame) in enumerate(zip(cells, actor['frames'])):
        if len(cell) != 4 or any(type(n) is not int for n in cell):
            fail(f'frame {index} has invalid cell coordinates')
        x, y, width, height = cell
        if min(x, y) < 0 or min(width, height) <= 16 or x+width > image.width or y+height > image.height:
            fail(f'frame {index} cell is outside its atlas')
        right, bottom = x+width, y+height
        if any(x < other[2] and right > other[0] and y < other[3] and bottom > other[1]
               for other in occupied):
            fail(f'frame {index} cell overlaps another pose')
        occupied.append((x, y, right, bottom))
        fx, fy, fw, fh = frame
        if fx < x+8 or fy < y+8 or fx+fw > right-8 or fy+fh > bottom-8:
            fail(f'frame {index} needs eight transparent pixels of cell padding')
        borders = ((x, y, right, y+8), (x, bottom-8, right, bottom),
                   (x, y+8, x+8, bottom-8), (right-8, y+8, right, bottom-8))
        if any(alpha.crop(border).getbbox() is not None for border in borders):
            fail(f'frame {index} cell border contains artwork')
        visible = alpha.crop((x, y, right, bottom)).getbbox()
        if visible is None:
            fail(f'frame {index} has no visible artwork')
        visible_frame = [x+visible[0], y+visible[1], visible[2]-visible[0], visible[3]-visible[1]]
        if frame != visible_frame:
            fail(f'frame {index} does not enclose exactly its visible pose')
        # Ignore transparent RGB and atlas placement when detecting reused poses.
        cropped = image.crop((fx, fy, fx+fw, fy+fh))
        pixels = bytearray(cropped.tobytes())
        for offset in range(0, len(pixels), 4):
            if pixels[offset+3] == 0:
                pixels[offset:offset+3] = b'\0\0\0'
        digest = hashlib.sha256(str(cropped.size).encode('ascii') + pixels).hexdigest()
        if digest in content_hashes:
            fail(f'frame {index} repeats another pose artwork')
        content_hashes.add(digest)

    if image.width % 6 or image.height % 3:
        fail('actions18 atlas must be an exact six-column, three-row grid')
    cell_width, cell_height = image.width // 6, image.height // 3
    expected_cells = [[(index % 6)*cell_width, (index // 6)*cell_height,
                       cell_width, cell_height] for index in range(18)]
    if cells != expected_cells:
        fail('actions18 cells must cover the atlas in a six-column, three-row grid')

    derivation = actor.get('derivation', {})
    original_source = derivation.get('original_source', {})
    original_sheet = path(derivation.get('original_sheet', ''))
    if hashlib.sha256(original_sheet.read_bytes()).hexdigest() != original_source.get('sha256'):
        fail('preserved original artwork differs from its source hash')
    if actor['source'].get('release') != original_source.get('release'):
        fail('source release string changed')
    path(derivation.get('manifest', ''))
    if 'generated_sheet' in derivation:
        if hashlib.sha256(path(derivation['generated_sheet']).read_bytes()).hexdigest() != derivation.get('generated_sha256'):
            fail('generated source differs from its recorded hash')
    for correction in derivation.get('corrections', {}).values():
        source = correction.get('path', derivation['original_sheet'])
        if source != derivation['original_sheet']:
            if hashlib.sha256(path(source).read_bytes()).hexdigest() != correction.get('sha256'):
                fail('correction source differs from its recorded hash: ' + source)
    original_frames = derivation.get('original_frames', [])
    original_pivots = derivation.get('original_pivots', [])
    reference = actor.get('visibility_reference', {})
    extents = reference.get('extents', [])
    if len(original_frames) not in (10, 16) or len(original_pivots) != len(original_frames) or len(extents) != len(original_frames):
        fail('original visibility geometry is incomplete')
    if reference.get('base_height') != actor['base_height']:
        fail('body scale differs from the original visibility reference')
    with Image.open(original_sheet) as original_image:
        for index, (frame, pivot, extent) in enumerate(zip(original_frames, original_pivots, extents)):
            if len(frame) != 4 or any(type(n) is not int for n in frame):
                fail(f'original frame {index} has invalid coordinates')
            x, y, width, height = frame
            if min(x, y) < 0 or min(width, height) <= 0 or x+width > original_image.width or y+height > original_image.height:
                fail(f'original frame {index} lies outside its preserved sheet')
            if len(pivot) != 2 or not all(math.isfinite(n) for n in pivot):
                fail(f'original frame {index} has an invalid anchor')
            if len(extent) != 2 or not all(math.isfinite(n) for n in extent) or extent != [pivot[0], width-pivot[0]]:
                fail(f'original frame {index} visibility extents changed')
    original_poses = reference.get('poses', {})
    if not all(role in original_poses for role in ('idle', 'walk')+roles[:-1]):
        fail('original visibility pose map is incomplete')
    for value in original_poses.values():
        indices = value if isinstance(value, list) else [value]
        if not indices or any(type(n) is not int or not 0 <= n < len(original_frames) for n in indices):
            fail('original visibility pose references an unavailable frame')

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
            layouts = {'actions18': 18, 'actions16': 16, 'legacy10': 10, 'actions5': 5}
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
                if not indices or any(type(n) is not int or not 0 <= n < expected for n in indices):
                    raise ValueError(f'{kind}: semantic pose points outside sheet')
            if actor['base_height'] <= 0: raise ValueError(f'{kind}: invalid scale')
            if 'impact_tip' in actor:
                x, y, w, h = actor['impact_tip']
                fx, fy, fw, fh = actor['frames'][actor['poses']['attack_impact']]
                if (any(type(n) is not int for n in (x, y, w, h)) or min(w,h) <= 0
                        or x != fx+fw or x+w > im.width or y < fy or y+h > fy+fh):
                    raise ValueError(f'{kind}: impact tip must adjoin the attack frame within the atlas')
            if 'preview_bounds' in actor:
                x,y,w,h = actor['preview_bounds']
                fx,fy,fw,fh = actor['frames'][actor['poses']['idle'][0]]
                if any(type(n) is not int for n in [x,y,w,h]) or min(w,h) <= 0 or x < fx or y < fy or x+w > fx+fw or y+h > fy+fh:
                    raise ValueError(f'{kind}: menu preview bounds must fit inside its idle frame')
            if actor['layout'] == 'actions18':
                validate_actions18(kind, actor, im)
    for theme, images in catalog['environments'].items():
        for value in images.values(): path(value)
    for value in catalog.get('effects', {}).values(): path(value)
    path(catalog['ui']['camp_courtyard'])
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
    ui_text += 'const CAMP_COURTYARD = preload("res://'+ui['camp_courtyard']+'")\n'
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
