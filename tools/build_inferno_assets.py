#!/usr/bin/env python3
"""Register the preserved v25 generated sheets and integer crops in the catalog.

Run once after placing the original PNGs in art_source/inferno. This does not
modify any existing actors or source art. build_assets.py generates runtime maps.
"""
from pathlib import Path
import hashlib
import json
import shutil
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'art_source/inferno'
HEROES = ['samurai', 'frost_mage', 'priest', 'beast_tamer']
ENEMIES = ['flame_imp', 'lava_slime', 'fire_drake', 'hellhound']
ACTORS = HEROES + ENEMIES + ['infernal_tyrant']
SCENES = ['approach', 'gorge', 'bridge', 'sanctum', 'gate', 'bastion']
SKILLS = ['blade_storm', 'guard_stance', 'ice_lance', 'blizzard',
          'holy_light', 'sanctuary', 'whip_lash', 'summon_fang']
POSES = {'idle': [0, 1], 'walk': [2, 3], 'attack_windup': 4,
         'attack_impact': 5, 'recovery': 6, 'cast_windup': 7, 'cast_impact': 8,
         'hurt': 9, 'falling': 10, 'down': 11, 'victory': 12,
         'special_windup': 13, 'special_impact': 14}


def bounds(width, height, col, row, columns, rows):
    x, y = round(col * width / columns), round(row * height / rows)
    return x, y, round((col + 1) * width / columns), round((row + 1) * height / rows)


def main():
    catalog = json.loads((ROOT / 'assets/catalog.json').read_text())
    sources = {}
    for kind in ACTORS:
        source = SOURCE / f'{kind}.png'
        category = 'heroes' if kind in HEROES else ('enemies' if kind in ENEMIES else 'bosses')
        relative = f'assets/characters/{category}/{kind}.png'
        target = ROOT / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(source, target)
        digest = hashlib.sha256(source.read_bytes()).hexdigest()
        sources[kind] = {'source': str(source.relative_to(ROOT)), 'sha256': digest}
        with Image.open(source) as sheet:
            assert sheet.mode == 'RGBA' and sheet.getextrema()[3][0] == 0, kind
            frames, pivots = [], []
            for i in range(16):
                x, y, right, bottom = bounds(*sheet.size, i % 4, i // 4, 4, 4)
                local = sheet.crop((x, y, right, bottom))
                box = local.getchannel('A').getbbox()
                assert box is not None, (kind, i)
                left, top, end, foot = box
                frames.append([x + left, y + top, end - left, foot - top])
                pivots.append([(right - x) * 0.5 - left, foot - top - 1])
            actor = {'sheet': relative, 'layout': 'actions16', 'frames': frames,
                     'pivots': pivots, 'base_height': frames[0][3],
                     'category': category, 'poses': dict(POSES),
                     'source': {'release': '25.0.0', 'path': str(source.relative_to(ROOT)),
                                'generator': 'OpenAI image generation', 'sha256': digest}}
            if kind in HEROES:
                actor['poses']['guard'] = 15
                if kind == 'beast_tamer': actor['poses']['evade'] = 13
                cell_w, cell_h = sheet.width / 4, sheet.height / 4
                portrait = [round(cell_w * .30), round(cell_h * .09),
                            round(cell_w * .43), round(cell_h * .69)]
                actor['portrait'] = portrait
                catalog['ui']['portraits'][kind] = {
                    'path': f'assets/ui/portraits/{kind}.png', 'source': relative, 'crop': portrait}
            catalog['actors'][kind] = actor

    environment = {}
    directory = ROOT / 'assets/environments/inferno'
    directory.mkdir(parents=True, exist_ok=True)
    with Image.open(SOURCE / 'inferno_scenes.png') as atlas:
        for i, name in enumerate(SCENES):
            relative = f'assets/environments/inferno/{name}.png'
            atlas.crop(bounds(*atlas.size, i % 3, i // 3, 3, 2)).save(ROOT / relative)
            environment[name] = relative
    environment['floor'] = 'assets/environments/inferno/floor.png'
    shutil.copyfile(SOURCE / 'inferno_floor.png', ROOT / environment['floor'])
    catalog['environments']['inferno'] = environment
    effect_source = SOURCE / 'spirit_wolf.png'
    effect_path = ROOT / 'assets/effects/spirit_wolf.png'
    effect_path.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(effect_source, effect_path)
    catalog['effects'] = {'spirit_wolf': str(effect_path.relative_to(ROOT))}
    # Source sheet edges are derived from its real dimensions, not prompt dimensions.
    with Image.open(SOURCE / 'inferno_skills.png') as atlas:
        catalog['ui']['skills'] = [skill for skill in catalog['ui']['skills'] if skill['id'] < 16]
        for i, name in enumerate(SKILLS):
            x, y, right, bottom = bounds(*atlas.size, i % 4, i // 4, 4, 2)
            catalog['ui']['skills'].append({'id': i + 16, 'name': name,
                'path': f'assets/ui/skills/{name}.png',
                'source': 'art_source/inferno/inferno_skills.png',
                'crop': [x, y, right - x, bottom - y]})
    for name in ['inferno_scenes', 'inferno_floor', 'inferno_skills', 'spirit_wolf']:
        source = SOURCE / f'{name}.png'
        sources[name] = {'source': str(source.relative_to(ROOT)),
                         'sha256': hashlib.sha256(source.read_bytes()).hexdigest()}
    (SOURCE / 'sources.json').write_text(json.dumps(sources, indent=2) + '\n')
    (ROOT / 'assets/catalog.json').write_text(json.dumps(catalog, indent=2) + '\n')
    print('Registered v25: 4 heroes, 4 enemies, 1 boss, 8 skills, 6 scenes and floor')


if __name__ == '__main__':
    main()
