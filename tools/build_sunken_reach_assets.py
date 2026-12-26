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
# The attack and fallen silhouettes are staggered on the source sheets.
# Coordinates are left, top, right, bottom in the original PNG.
WINDOWS = {
    ('corsair', 3): (777, 0, 1110, 280),
    ('corsair', 4): (1110, 158, 1402, 280),
    ('tidecaller', 3): (777, 280, 1100, 550),
    ('tidecaller', 4): (1100, 419, 1402, 550),
    ('pearlkeeper', 3): (777, 550, 1104, 835),
    ('pearlkeeper', 4): (1104, 689, 1402, 835),
    ('harpooner', 2): (515, 835, 761, 1122),
    ('harpooner', 3): (761, 835, 1080, 1122),
    ('harpooner', 4): (1080, 970, 1402, 1122),
    ('reef_crab', 2): (517, 0, 771, 185),
    ('reef_crab', 3): (771, 0, 1058, 185),
    ('tide_jelly', 2): (517, 563, 748, 750),
    ('tide_jelly', 3): (748, 563, 1058, 758),
    ('shell_golem', 2): (517, 750, 764, 940),
    ('abyss_sovereign', 1): (254, 940, 500, 1208),
    ('abyss_sovereign', 2): (500, 940, 740, 1208),
    ('abyss_sovereign', 3): (740, 940, 1058, 1208),
}
# Only the tips of these attacks extend above the next pose. Keep them as
# separate source rectangles so the feet of the next pose stay out of combat.
IMPACT_TIPS = {
    'corsair': [1110, 80, 24, 115],
    'tidecaller': [1100, 313, 40, 129],
    'pearlkeeper': [1104, 590, 29, 145],
    'harpooner': [1080, 881, 48, 125],
}
# Horizontal foot anchors, independent of the length of weapons and spell trails.
ANCHOR_X = {
    'corsair': [125, 388, 651, 929, 1250],
    'tidecaller': [117, 388, 649, 924, 1250],
    'pearlkeeper': [110, 380, 639, 893, 1250],
    'harpooner': [117, 366, 612, 860, 1240],
    'reef_crab': [124, 386, 663, 951, 1180],
    'lantern_eel': [129, 393, 646, 947, 1180],
    'drowned_mariner': [139, 408, 620, 959, 1180],
    'tide_jelly': [126, 358, 641, 969, 1180],
    'shell_golem': [120, 388, 642, 963, 1180],
    'abyss_sovereign': [125, 378, 630, 931, 1180],
}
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
                    x, y, right, bottom = WINDOWS.get(
                        (name, col), (xs[col], ys[row], xs[col+1], ys[row+1]))
                    box = sheet.crop((x, y, right, bottom)).getchannel('A').point(
                        lambda a: 255 if a > 64 else 0).getbbox()
                    assert box, (name, col)
                    left, top, end, foot = box
                    frames.append([x+left, y+top, end-left, foot-top])
                    pivots.append([ANCHOR_X[name][col]-x-left, foot-top-1])
                actor = {'sheet': sheet_path, 'layout': 'actions5',
                         'frames': frames, 'pivots': pivots,
                         'base_height': frames[0][3],
                         'category': 'heroes' if name in HEROES else (
                             'bosses' if name == 'abyss_sovereign' else 'enemies'),
                         'poses': dict(POSES), 'source': record(source),
                         'preview_bounds': frames[0]}
                if name in HEROES:
                    actor['impact_tip'] = IMPACT_TIPS[name]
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
