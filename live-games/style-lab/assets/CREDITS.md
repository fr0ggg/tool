# Credits

## Human base mesh (src/human-base.js)

Derived from the MakeHuman base mesh, default skeleton and default skin weights:

- `assets/makehuman/base.obj` (makehuman/data/3dobjs/base.obj)
- `assets/makehuman/default.mhskel` and `default_weights.mhw` (makehuman/data/rigs/)
- Source: https://github.com/makehumancommunity/makehuman (branch master)
- Copyright (c) 2020-2021 Data Collection AB, Joel Palmius, Jonas Hauquier
- Licence: CC0 1.0 Universal. Evidence kept next to the files: `assets/makehuman/LICENSE.md`
  (section C: the base mesh, targets, rigs and other bundled assets are CC0),
  `assets/makehuman/LICENSE.ASSETS.md` (full CC0 text), the header of `base.obj`
  ("explicitly released as CC0 in september 2020") and the `"license": "CC0"` field
  inside both rig files.

Changes made by `tools/build-body.js`: body and eyeballs only (no helper geometry),
decimated from 26.8k to about 4.4k triangles with meshoptimizer (MIT, build-time only),
163 bones merged down to 53, four weights per vertex, rescaled to 1.76 m with the feet on y = 0.
Rebuild with `npm install --no-save meshoptimizer && node tools/build-body.js`.
