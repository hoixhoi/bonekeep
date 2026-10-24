#!/usr/bin/env python3
"""Register v26 Sky Ruins sources and integer crops without changing prior art.

Original image-generation PNGs live under art_source/sky_ruins. Character sheets
are preserved byte-for-byte; only catalog crop metadata and UI/environment crops
are derived here. Then run tools/build_assets.py to generate runtime maps.
"""
from pathlib import Path
import hashlib
import json
import shutil
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'art_source/sky_ruins'
HEROES = ['valkyrie', 'monk', 'alchemist', 'sniper']
ENEMIES = ['gargoyle', 'harpy', 'arcane_eye', 'whirlwind', 'brass_automaton']
ACTORS = HEROES + ENEMIES + ['storm_dragon']
SCENES = ['approach', 'aerie', 'observatory', 'bridge', 'foundry', 'citadel']
SKILLS = ['sky_pierce', 'aegis_wing', 'meteor_fist', 'chi_guard',
          'acid_flask', 'elixir_mist', 'piercing_shot', 'suppress_fire']
# Battle portraits render at 85x136. Match that exact aspect ratio so the UI
# preserves face proportions; crop the head/upper body, not a long weapon.
PORTRAITS = {'valkyrie': [132, 108, 90, 144], 'monk': [110, 10, 120, 192],
             'alchemist': [135, 104, 90, 144], 'sniper': [128, 113, 90, 144]}
POSES = {'idle': [0, 1], 'walk': [2, 3], 'attack_windup': 4,
         'attack_impact': 5, 'recovery': 6, 'cast_windup': 7, 'cast_impact': 8,
         'hurt': 9, 'falling': 10, 'down': 11, 'victory': 12,
         'special_windup': 13, 'special_impact': 14}
# Reviewed source windows avoid isolated pixels from an adjacent pose. A few
# windows extend into an otherwise empty gutter to keep the full attack effect.
# Coordinates refer to the preserved 1254x1254 sources; no pixels are repainted.
FRAME_WINDOWS = {
    'monk': {5: [314, 314, 652, 627], 6: [648, 314, 940, 627],
             8: [0, 627, 341, 926], 9: [344, 627, 646, 930],
             10: [647, 627, 940, 935]},
    'whirlwind': {9: [314, 627, 627, 918], 15: [968, 940, 1254, 1254]},
    'brass_automaton': {5: [295, 314, 627, 627], 8: [0, 627, 339, 923],
                        9: [360, 627, 627, 925], 13: [314, 940, 608, 1254],
                        14: [610, 940, 940, 1254], 15: [970, 940, 1254, 1254]},
    'storm_dragon': {4: [0, 314, 308, 627], 6: [651, 314, 940, 627],
                     8: [0, 627, 357, 922], 9: [365, 627, 651, 923],
                     10: [652, 627, 940, 910], 13: [314, 940, 610, 1254],
                     14: [610, 940, 940, 1254]},
}


def bounds(width, height, col, row, columns, rows):
    return (round(col * width / columns), round(row * height / rows),
            round((col + 1) * width / columns), round((row + 1) * height / rows))


def source_record(source):
    return {'source': str(source.relative_to(ROOT)),
            'sha256': hashlib.sha256(source.read_bytes()).hexdigest(),
            'generator': 'OpenAI image generation', 'release': '26.0.0'}


def main():
    catalog_path = ROOT / 'assets/catalog.json'
    catalog = json.loads(catalog_path.read_text())
    sources = {}
    # Fail before touching catalog/production files if any source is missing.
    for name in ACTORS + ['sky_ruins_scenes', 'sky_ruins_floor', 'sky_ruins_skills']:
        if not (SOURCE / f'{name}.png').is_file():
            raise FileNotFoundError(SOURCE / f'{name}.png')
    for kind in ACTORS:
        source = SOURCE / f'{kind}.png'
        category = 'heroes' if kind in HEROES else ('enemies' if kind in ENEMIES else 'bosses')
        relative = f'assets/characters/{category}/{kind}.png'
        target = ROOT / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        sources[kind] = source_record(source)
        with Image.open(source) as sheet:
            assert sheet.mode == 'RGBA' and sheet.getextrema()[3][0] == 0, kind
            frames, pivots = [], []
            for i in range(16):
                x, y, right, bottom = bounds(*sheet.size, i % 4, i // 4, 4, 4)
                center = (x + right) * .5
                if i in FRAME_WINDOWS.get(kind, {}):
                    assert sheet.size == (1254, 1254), (kind, 'review source windows')
                    x, y, right, bottom = FRAME_WINDOWS[kind][i]
                local = sheet.crop((x, y, right, bottom))
                # Generation occasionally leaves alpha1-8 dust in empty gutters.
                # Use visible bounds for metadata only; retain source RGBA bytes.
                box = local.getchannel('A').point(lambda a: 255 if a > 8 else 0).getbbox()
                assert box is not None, (kind, i)
                left, top, end, foot = box
                frames.append([x + left, y + top, end - left, foot - top])
                pivots.append([center - x - left, foot - top - 1])
            actor = {'sheet': relative, 'layout': 'actions16', 'frames': frames,
                     'pivots': pivots, 'base_height': frames[0][3],
                     'category': category, 'poses': dict(POSES),
                     'source': {'release': '26.0.0', 'path': str(source.relative_to(ROOT)),
                                'generator': 'OpenAI image generation',
                                'sha256': sources[kind]['sha256']}}
            if kind in HEROES:
                actor['poses']['guard'] = 15
                if kind == 'valkyrie':
                    actor['poses']['evade'] = 15
                # A deliberately recorded head-and-torso crop of the first idle.
                # Keep all crop operations integer and preserve source pixels.
                portrait = PORTRAITS[kind]
                actor['portrait'] = portrait
                catalog['ui']['portraits'][kind] = {
                    'path': f'assets/ui/portraits/{kind}.png',
                    'source': relative, 'crop': portrait}
            catalog['actors'][kind] = actor
        shutil.copyfile(source, target)

    directory = ROOT / 'assets/environments/sky_ruins'
    directory.mkdir(parents=True, exist_ok=True)
    environment = {}
    with Image.open(SOURCE / 'sky_ruins_scenes.png') as atlas:
        for i, name in enumerate(SCENES):
            relative = f'assets/environments/sky_ruins/{name}.png'
            atlas.crop(bounds(*atlas.size, i % 3, i // 3, 3, 2)).save(ROOT / relative)
            environment[name] = relative
    environment['floor'] = 'assets/environments/sky_ruins/floor.png'
    shutil.copyfile(SOURCE / 'sky_ruins_floor.png', ROOT / environment['floor'])
    catalog['environments']['sky_ruins'] = environment

    with Image.open(SOURCE / 'sky_ruins_skills.png') as atlas:
        # Idempotent: only replace v26 slots, leaving all 24 prior skills intact.
        catalog['ui']['skills'] = [skill for skill in catalog['ui']['skills']
                                  if skill['id'] < 24 or skill['id'] >= 32]
        for i, name in enumerate(SKILLS):
            x, y, right, bottom = bounds(*atlas.size, i % 4, i // 4, 4, 2)
            catalog['ui']['skills'].append({'id': i + 24, 'name': name,
                'path': f'assets/ui/skills/{name}.png',
                'source': 'art_source/sky_ruins/sky_ruins_skills.png',
                'crop': [x, y, right - x, bottom - y]})
        catalog['ui']['skills'].sort(key=lambda skill: skill['id'])
    for name in ['sky_ruins_scenes', 'sky_ruins_floor', 'sky_ruins_skills']:
        sources[name] = source_record(SOURCE / f'{name}.png')
    for source in sorted((SOURCE / 'retired').glob('*.png')):
        sources['retired/' + source.stem] = dict(source_record(source),
                                                status='retired: replaced for pose spacing')
    (SOURCE / 'sources.json').write_text(json.dumps(sources, indent=2) + '\n')
    catalog_path.write_text(json.dumps(catalog, indent=2) + '\n')
    print('Registered v26: 4 heroes, 5 enemies, 1 boss, 8 skills, 6 scenes and floor')


if __name__ == '__main__':
    main()
