#!/usr/bin/env python3
"""Register preserved v30 atlases and reviewed integer crop windows.

Source PNGs are copied byte-for-byte. Only catalog metadata and canonical crops
are derived. Run build_assets.py after this script; --check audits both maps and
crop pixels. Existing actor, UI and environment records are never rewritten.
"""
from pathlib import Path
import hashlib
import json
import shutil
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'art_source/sunken_reach'
HEROES = ['corsair', 'tidecaller', 'pearlkeeper', 'harpooner']
MONSTERS = ['reef_crab', 'lantern_eel', 'drowned_mariner', 'tide_jelly',
            'shell_golem', 'abyss_sovereign']
SCENES = ['shore', 'coral', 'harbor', 'trench', 'citadel', 'throne']
SKILLS = ['broadside', 'slipstream', 'riptide', 'undertow', 'pearl_mend',
          'lifeline', 'anchor_shot', 'reef_guard']
POSES = {'idle': [0], 'walk': [0, 1], 'attack_windup': 2,
         'attack_impact': 3, 'recovery': 0, 'cast_windup': 2,
         'cast_impact': 3, 'hurt': 1, 'falling': 4, 'down': 4,
         'victory': 2, 'special_windup': 2, 'special_impact': 3,
         'guard': 2, 'evade': 1}


def record(source):
    return {'path': str(source.relative_to(ROOT)), 'release': '30.0.0',
            'generator': 'OpenAI image generation',
            'sha256': hashlib.sha256(source.read_bytes()).hexdigest()}


def main():
    catalog_path = ROOT / 'assets/catalog.json'
    catalog = json.loads(catalog_path.read_text())
    for name in ['heroes', 'monsters', 'scenes', 'skills']:
        if not (SOURCE / f'{name}.png').is_file():
            raise FileNotFoundError(SOURCE / f'{name}.png')
    # Boundaries are reviewed against the saved atlases, not inferred again.
    # Five genuine source poses; shared semantic poses are explicit, not copied art.
    for group, names, xs, ys in [
        ('heroes', HEROES, [0, 267, 515, 777, 1094, 1402], [0, 280, 550, 835, 1122]),
        ('monsters', MONSTERS, [0, 254, 517, 764, 1058, 1302],
         [0, 185, 355, 563, 758, 940, 1208])
    ]:
        source = SOURCE / f'{group}.png'
        sheet_path = f'assets/characters/{"heroes" if group == "heroes" else "enemies"}/sunken_{group}.png'
        shutil.copyfile(source, ROOT / sheet_path)
        with Image.open(source) as sheet:
            assert sheet.mode == 'RGBA' and sheet.size == (xs[-1], ys[-1])
            for row, name in enumerate(names):
                frames, pivots = [], []
                for col in range(5):
                    x, y, right, bottom = xs[col], ys[row], xs[col+1], ys[row+1]
                    if name == 'harpooner' and col == 3:
                        right = 1075  # Exclude the adjacent down pose's left boot.
                    box = sheet.crop((x, y, right, bottom)).getchannel('A').point(
                        lambda a: 255 if a > 64 else 0).getbbox()
                    assert box, (name, col)
                    left, top, end, foot = box
                    frames.append([x+left, y+top, end-left, foot-top])
                    pivots.append([(end-left)*0.5, foot-top-1])
                actor = {'sheet': sheet_path, 'layout': 'actions5',
                         'frames': frames, 'pivots': pivots,
                         'base_height': frames[0][3],
                         'category': 'heroes' if name in HEROES else (
                             'bosses' if name == 'abyss_sovereign' else 'enemies'),
                         'poses': dict(POSES), 'source': record(source),
                         'preview_bounds': frames[0]}
                if name in HEROES:
                    portrait = [[65, 40, 110, 176], [61, 301, 110, 176],
                                [57, 579, 110, 176], [91, 858, 110, 176]][row]
                    actor['portrait'] = portrait
                    catalog['ui']['portraits'][name] = {
                        'path': f'assets/ui/portraits/{name}.png',
                        'source': sheet_path, 'crop': portrait}
                catalog['actors'][name] = actor
    # Every panorama and its matching road is a reproducible crop of the source.
    catalog['environment_crops'] = [item for item in catalog.get('environment_crops', [])
                                    if not item['path'].startswith('assets/environments/sunken_reach/')]
    environment = {}
    scene_source = SOURCE / 'scenes.png'
    scene_hash = record(scene_source)['sha256']
    with Image.open(scene_source) as atlas:
        for i, name in enumerate(SCENES):
            x, y = (i % 2)*627, (i // 2)*418
            for key, crop in [(name, [x, y, 627, 418]),
                              (name+'_floor', [x+60, y+291, 507, 111])]:
                relative = f'assets/environments/sunken_reach/{key}.png'
                environment[key] = relative
                item = {'path': relative, 'source': str(scene_source.relative_to(ROOT)),
                        'sha256': scene_hash, 'crop': crop}
                catalog['environment_crops'].append(item)
                target = ROOT / relative
                target.parent.mkdir(parents=True, exist_ok=True)
                a, b, w, h = crop
                atlas.crop((a, b, a+w, b+h)).save(target)
    catalog['environments']['sunken_reach'] = environment
    with Image.open(SOURCE / 'skills.png') as atlas:
        catalog['ui']['skills'] = [s for s in catalog['ui']['skills'] if not 40 <= s['id'] < 48]
        for i, name in enumerate(SKILLS):
            x, y = round((i % 4)*atlas.width/4), round((i // 4)*atlas.height/2)
            right, bottom = round((i % 4+1)*atlas.width/4), round((i // 4+1)*atlas.height/2)
            catalog['ui']['skills'].append({'id': 40+i, 'name': name,
                'path': f'assets/ui/skills/{name}.png',
                'source': 'art_source/sunken_reach/skills.png',
                'crop': [x, y, right-x, bottom-y]})
        catalog['ui']['skills'].sort(key=lambda s: s['id'])
    (SOURCE / 'sources.json').write_text(json.dumps(
        {name: record(SOURCE / f'{name}.png') for name in ['heroes', 'monsters', 'scenes', 'skills']},
        indent=2)+'\n')
    catalog_path.write_text(json.dumps(catalog, indent=2)+'\n')
    print('Registered Sunken Reach: 4 heroes, 6 monsters, 8 skills, 6 scenes and roads')


if __name__ == '__main__':
    main()
