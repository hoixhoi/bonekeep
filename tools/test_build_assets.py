#!/usr/bin/env python3
"""Regression checks for the isolated actions18 atlas contract."""
import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

from PIL import Image


spec = importlib.util.spec_from_file_location('build_assets', Path(__file__).with_name('build_assets.py'))
assets = importlib.util.module_from_spec(spec)
spec.loader.exec_module(assets)


class AtlasValidationTests(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix='bonekeep-atlas-validation-')
        self.root = Path(self.temporary.name)
        self.previous_root = assets.ROOT
        assets.ROOT = self.root
        self.addCleanup(self.temporary.cleanup)
        self.addCleanup(setattr, assets, 'ROOT', self.previous_root)

        original = Image.new('RGBA', (80, 8))
        original_path = self.root / 'original.png'
        original.save(original_path)
        original_frames = [[index*8+2, 2, 4, 4] for index in range(10)]
        original_pivots = [[2, 4] for _ in range(10)]
        original_poses = {
            'idle': [0], 'walk': [1, 2, 3, 4], 'attack_windup': 5,
            'attack_impact': 6, 'recovery': 6, 'cast_windup': 5,
            'cast_impact': 6, 'hurt': 7, 'falling': 8, 'down': 8,
            'victory': 9, 'special_windup': 9, 'special_impact': 6,
        }
        source = {'path': 'original.png', 'release': 'fixture-release',
                  'sha256': hashlib.sha256(original_path.read_bytes()).hexdigest()}
        (self.root / 'sources.json').write_text(json.dumps({'source': source}))

        self.image = Image.new('RGBA', (6*24, 3*24))
        cells, frames = [], []
        for index in range(18):
            x, y = (index % 6)*24, (index // 6)*24
            cells.append([x, y, 24, 24])
            frames.append([x+8, y+8, 2, 2])
            color = (index+1, 70, 110, 255)
            for dx, dy in [(0, 0), (1, 0), (0, 1)]:
                self.image.putpixel((x+8+dx, y+8+dy), color)
        roles = ('attack_windup', 'attack_impact', 'recovery', 'cast_windup',
                 'cast_impact', 'hurt', 'falling', 'down', 'victory',
                 'special_windup', 'special_impact', 'guard')
        self.actor = {
            'layout': 'actions18', 'frames': frames, 'frame_cells': cells,
            'base_height': 4, 'source': {'release': source['release']},
            'poses': dict({'idle': [0, 1], 'walk': [2, 3, 4, 5]},
                          **{role: index+6 for index, role in enumerate(roles)}),
            'derivation': {
                'original_sheet': 'original.png', 'original_source': source,
                'original_frames': original_frames, 'original_pivots': original_pivots,
                'manifest': 'sources.json',
            },
            'visibility_reference': {
                'poses': original_poses, 'base_height': 4,
                'extents': [[2, 2] for _ in range(10)],
            },
        }

    def validate(self):
        assets.validate_actions18('fixture_actor', self.actor, self.image)

    def test_isolated_distinct_frames_pass(self):
        self.validate()

    def test_invalid_cell_coordinate_is_rejected(self):
        self.actor['frame_cells'][0][0] = 0.5
        with self.assertRaisesRegex(ValueError, 'invalid cell coordinates'):
            self.validate()

    def test_cell_outside_atlas_is_rejected(self):
        self.actor['frame_cells'][-1][2] += 1
        with self.assertRaisesRegex(ValueError, 'outside its atlas'):
            self.validate()

    def test_overlapping_cells_are_rejected(self):
        self.actor['frame_cells'][1] = self.actor['frame_cells'][0].copy()
        with self.assertRaisesRegex(ValueError, 'overlaps another pose'):
            self.validate()

    def test_reordered_cells_and_frames_are_rejected(self):
        for name in ['frame_cells', 'frames']:
            entries = self.actor[name]
            entries[0], entries[1] = entries[1], entries[0]
        with self.assertRaisesRegex(ValueError, 'six-column, three-row grid'):
            self.validate()

    def test_extra_transparent_atlas_area_is_rejected(self):
        larger = Image.new('RGBA', (self.image.width+6, self.image.height))
        larger.paste(self.image, (0, 0))
        self.image = larger
        with self.assertRaisesRegex(ValueError, 'six-column, three-row grid'):
            self.validate()

    def test_fractional_grid_dimensions_are_rejected(self):
        larger = Image.new('RGBA', (self.image.width+1, self.image.height))
        larger.paste(self.image, (0, 0))
        self.image = larger
        with self.assertRaisesRegex(ValueError, 'exact six-column, three-row grid'):
            self.validate()

    def test_frame_requires_eight_pixels_of_padding(self):
        self.actor['frames'][0][0] = 7
        with self.assertRaisesRegex(ValueError, 'eight transparent pixels'):
            self.validate()

    def test_visible_border_contamination_is_rejected(self):
        self.image.putpixel((0, 0), (255, 10, 10, 1))
        with self.assertRaisesRegex(ValueError, 'border contains artwork'):
            self.validate()

    def test_artwork_outside_recorded_frame_is_rejected(self):
        self.image.putpixel((11, 11), (255, 10, 10, 255))
        with self.assertRaisesRegex(ValueError, 'exactly its visible pose'):
            self.validate()

    def test_duplicate_visible_artwork_ignores_transparent_rgb(self):
        self.image.paste(self.image.crop((8, 8, 10, 10)), (32, 8))
        self.image.putpixel((33, 9), (123, 231, 9, 0))
        with self.assertRaisesRegex(ValueError, 'repeats another pose artwork'):
            self.validate()

    def test_modified_original_artwork_is_rejected(self):
        (self.root / 'original.png').write_bytes(b'changed source')
        with self.assertRaisesRegex(ValueError, 'differs from its source hash'):
            self.validate()

    def add_reviewed_correction(self):
        source = self.root / 'repair.png'
        Image.new('RGBA', (4, 4), (70, 110, 150, 255)).save(source)
        self.actor['derivation']['corrections'] = {
            '0': {'path': 'repair.png',
                  'sha256': hashlib.sha256(source.read_bytes()).hexdigest()}}
        return source

    def test_recorded_correction_source_passes(self):
        self.add_reviewed_correction()
        self.validate()

    def test_altered_correction_source_is_rejected(self):
        source = self.add_reviewed_correction()
        source.write_bytes(b'changed correction source')
        with self.assertRaisesRegex(ValueError, 'correction source differs from its recorded hash'):
            self.validate()

    def test_missing_correction_source_hash_is_rejected(self):
        self.add_reviewed_correction()
        del self.actor['derivation']['corrections']['0']['sha256']
        with self.assertRaisesRegex(ValueError, 'correction source differs from its recorded hash'):
            self.validate()

    def test_changed_original_extents_are_rejected(self):
        self.actor['visibility_reference']['extents'][0][0] += 1
        with self.assertRaisesRegex(ValueError, 'visibility extents changed'):
            self.validate()

    def test_unavailable_original_pose_is_rejected(self):
        self.actor['visibility_reference']['poses']['walk'] = [999]
        with self.assertRaisesRegex(ValueError, 'unavailable frame'):
            self.validate()

    def test_missing_named_pose_is_rejected(self):
        del self.actor['poses']['guard']
        with self.assertRaisesRegex(ValueError, 'every named action pose'):
            self.validate()

    def test_reused_named_pose_is_rejected(self):
        self.actor['poses']['guard'] = self.actor['poses']['special_impact']
        with self.assertRaisesRegex(ValueError, 'eighteen distinct frames'):
            self.validate()

    def test_changed_source_release_is_rejected(self):
        self.actor['source']['release'] = 'different-fixture-release'
        with self.assertRaisesRegex(ValueError, 'release string changed'):
            self.validate()


class MenuPreviewBoundsTests(unittest.TestCase):
    def test_packed_idle_keeps_reviewed_menu_framing(self):
        root = Path(__file__).resolve().parents[1]
        originals = json.loads((root / 'art_source/animation_repairs/original_actors.json').read_text())
        packed = json.loads((root / 'assets/catalog.json').read_text())['actors']

        def bounds_at_anchor(actor):
            idle = actor['poses']['idle'][0]
            frame = actor['frames'][idle]
            pivot = actor['pivots'][idle]
            x, y, width, height = actor['preview_bounds']
            return (x - frame[0] - pivot[0], y - frame[1] - pivot[1], width, height)

        for name, original in originals.items():
            if 'preview_bounds' in original:
                with self.subTest(actor=name):
                    actor = packed[name]
                    idle = actor['poses']['idle'][0]
                    correction = actor['derivation']['corrections'].get(str(idle), {})
                    if correction.get('preview_full_frame'):
                        self.assertEqual(actor['preview_bounds'], actor['frames'][idle])
                    else:
                        self.assertEqual(bounds_at_anchor(actor), bounds_at_anchor(original))


if __name__ == '__main__':
    unittest.main()
