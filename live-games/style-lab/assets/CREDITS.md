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
163 bones merged down to 54 (53 + jaw), four weights per vertex, rescaled to 1.76 m with the feet on y = 0.
Rebuild with `npm install --no-save meshoptimizer && node tools/build-body.js`.

## Motion capture (src/motion-data.js)

The clips walk, walkHurry, walkOld, walkHunched, limp, stepBack, turnL, turnR, idle, idleSway, idleOld, look,
wave, cold and scared are retargeted from the CMU Graphics Lab Motion Capture Database.

- Source: http://mocap.cs.cmu.edu ("The data used in this project was obtained from mocap.cs.cmu.edu.
  The database was created with funding from NSF EIA-0196217.")
- BVH conversion by Bruce Hahne (cgspeed.com, "Motionbuilder-friendly" release), downloaded from the
  mirror https://github.com/una-dinosauria/cmu-mocap (data/NNN/NN_NN.bvh).
- Licence evidence kept in this folder: `assets/cmu-mocap/READMEFIRST.txt`, the readme shipped with the
  conversion. Section "USAGE RIGHTS": "CMU places no restrictions on the use of the original dataset, and I
  (Bruce) place no additional restrictions on the use of this particular BVH conversion.", followed by the
  CMU paragraph: "This data is free for use in research and commercial projects worldwide. ..." It only
  asks not to resell the data itself and to credit mocap.cs.cmu.edu.

| motion | CMU clip | CMU description |
| --- | --- | --- |
| walk | 07_01 | walk |
| walkHurry | 07_12 | brisk walk |
| walkOld | 91_14 | depressed walk |
| walkHunched | 137_33 | old man walk |
| limp | 91_24 | hurt leg walk |
| stepBack | 40_02 | navigate (the backward part) |
| turnL, turnR | 69_16 | turn in place (turnR is the mirror image) |
| idle | 113_21 | Standing Still |
| idleSway | 77_02 | standing |
| idleOld | 137_32 | Old Man Wait |
| look | 40_10 | wait for bus |
| wave | 113_27 | Wave |
| cold | 79_68 | cold |
| scared | 79_73 | scared |

The BVH files themselves (about 12 MB) are not committed; `tools/fetch-mocap.sh` downloads them again and
`node tools/build-motion.mjs` rebuilds `src/motion-data.js` (one gait cycle per walk, made to loop, in place,
30 fps, 16-bit; planted feet locked to the floor, average posture of pelvis, trunk and head adjusted per clip). The other motions (knock, knockHard, peekGlass, shiver, checkWatch, adjustBag, startle,
lookAround) are keyframed by hand in `src/figure.js`, not captured.
