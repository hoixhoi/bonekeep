# Preserved art sources

This folder is included in the source archive but ignored by Godot.

- v10/animations/generated: the later 10-pose sheets formerly named v7_*.png.
- v10/animations/source: their source images formerly under source_v7; these are not the authoritative v7 artwork.
- v10/animations/regions.json: previous runtime mappings.
- v10/tools: retired generators and screenshot code, kept for provenance only. Run tools/build_assets.py in the active project.
- v10/previews: retired review imagery.
- legacy: the unused older cave atlases.
- ui: original skill atlases used to reproducibly prepare the current icons.
- windridge: the unused old composite background.

The authoritative v7 sheets are used directly under assets/characters and are byte-identical to the original archive. Their metadata and generation notes are preserved under docs/art/history/v7_authoritative. No original v10 source image was deleted during migration.
