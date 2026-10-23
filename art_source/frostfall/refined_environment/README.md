# Refined Frostfall environment sources

These are original generated source images for the animation and scenery refinement of v27. Existing v27 images remain preserved in the parent directory.

- `approach`, `causeway`, `pines`, `keep`, `summit`, `throne`: six independently generated, full-size panoramas based on the original Frostfall atlas. Each has a distinct landmark and palette, and a clear lower battlefield.
- `snow`: a dedicated broad snowy road texture, replacing the narrow landscape crop used by v27.0.0.
- `foreground`: a true-alpha parallax strip; its upper area is intentionally empty to keep the party readable.

All sources are preserved at their generated dimensions. `sources.json` records their SHA-256 digests. The runtime files are copied from the original PNGs and use nearest texture sampling. The catalog integration records full-source crops; generation does not rescale or paint over source pixels.
