#!/usr/bin/env python3
"""Assemble reviewed, processed Fenfang actions; never generate or redraw artwork."""
from pathlib import Path
import hashlib
import json
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'art_source/fenfang'
ACTIONS = ('idle', 'walk', 'attack', 'cast', 'down')


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    sheet = Image.new('RGBA', (384 * 4, 384 * len(ACTIONS)))
    frames, pivots, animations, sources = [], [], {}, {}
    for row, action in enumerate(ACTIONS):
        folder = SOURCE / action
        meta = json.loads((folder / 'pipeline-meta.json').read_text())
        if any(meta[key] for key in ('empty_frames', 'source_edge_touch_frames', 'output_edge_touch_frames', 'paste_clamped_frames')):
            raise ValueError(f'{action}: asset has not passed containment QC')
        origin = meta['output_origin']
        if origin != [192.0, 354]:
            raise ValueError(f'{action}: shared foot origin differs')
        if len(meta['frame_labels']) != 4 or meta['cell_size'] != 384:
            raise ValueError(f'{action}: expected four 384px cells')
        animations[action] = []
        for column, label in enumerate(meta['frame_labels']):
            with Image.open(folder / (label + '.png')) as image:
                image = image.convert('RGBA')
                box = image.getbbox()
                if not box:
                    raise ValueError(f'{action}: empty pose')
                x, y, right, bottom = box
                sheet.paste(image, (column * 384, row * 384))
                animations[action].append(len(frames))
                frames.append([column * 384 + x, row * 384 + y, right - x, bottom - y])
                pivots.append([origin[0] - x, origin[1] - y])
        sources[action] = {'raw_sha256': sha(folder / 'raw-sheet.png'),
                           'processed_sha256': sha(folder / 'sheet-transparent.png'),
                           'qc': meta['qc_summary']}
    relative = 'assets/characters/bosses/fenfang.png'
    destination = ROOT / relative
    sheet.save(destination, compress_level=9)
    idle = json.loads((SOURCE / 'idle/pipeline-meta.json').read_text())
    actor = {'sheet': relative, 'layout': 'sequence', 'category': 'bosses',
             'frames': frames, 'pivots': pivots,
             'base_height': idle['qc_summary']['output_subject_height_mean'],
             'poses': {'idle': animations['idle'], 'walk': animations['walk'],
                       'attack_windup': 8, 'attack_impact': 10, 'recovery': 11,
                       'cast_windup': 12, 'cast_impact': 14, 'hurt': 16,
                       'falling': 17, 'down': 19, 'victory': 14,
                       'special_windup': 12, 'special_impact': 10},
             'animations': animations,
             'source': {'release': '22.0.0-test1', 'path': 'art_source/fenfang',
                        'sha256': sha(destination)}}
    catalog_path = ROOT / 'assets/catalog.json'
    catalog = json.loads(catalog_path.read_text())
    catalog['actors']['fenfang'] = actor
    aura_folder = SOURCE / 'aura'
    aura_meta = json.loads((aura_folder / 'pipeline-meta.json').read_text())
    if any(aura_meta[key] for key in ('empty_frames', 'source_edge_touch_frames', 'output_edge_touch_frames', 'paste_clamped_frames')):
        raise ValueError('aura: asset has not passed containment QC')
    aura_relative = 'assets/vfx/fenfang_enrage.png'
    aura_path = ROOT / aura_relative
    aura_path.parent.mkdir(parents=True, exist_ok=True)
    with Image.open(aura_folder / 'sheet-transparent.png') as aura:
        aura.save(aura_path, compress_level=9)
    catalog.setdefault('vfx', {})['fenfang_enrage'] = {
        'path': aura_relative, 'frames': [[0, 0, 384, 384], [384, 0, 384, 384],
                                        [0, 384, 384, 384], [384, 384, 384, 384]],
        'origin': [192, 358], 'fps': 8,
        'source': {'release': '22.0.0-test1', 'path': 'art_source/fenfang/aura',
                   'sha256': sha(aura_path)}}
    sources['aura'] = {'raw_sha256': sha(aura_folder / 'raw-sheet.png'),
                       'processed_sha256': sha(aura_path), 'qc': aura_meta['qc_summary']}
    sources['rejected_generations'] = {
        str(p.relative_to(ROOT)): {'sha256': sha(p), 'reason': 'source-cell edge contact'}
        for p in sorted(SOURCE.glob('*/rejected-edge-sheet.png'))}
    (SOURCE / 'provenance.json').write_text(json.dumps(sources, indent=2) + '\n')
    catalog_path.write_text(json.dumps(catalog, indent=2) + '\n')
    print('Assembled 20 Fenfang body frames and four enrage VFX frames')


if __name__ == '__main__':
    main()
