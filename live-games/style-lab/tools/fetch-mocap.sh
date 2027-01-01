#!/bin/sh
# Downloads the CMU mocap BVH files used by tools/build-motion.mjs into assets/cmu-mocap/ (not committed: ~10 MB).
cd "$(dirname "$0")/../assets/cmu-mocap" || exit 1
B=https://raw.githubusercontent.com/una-dinosauria/cmu-mocap/master/data
for f in 007/07_01 007/07_12 091/91_14 091/91_24 069/69_16 040/40_02 137/137_33 040/40_10 113/113_27 113/113_21 077/77_02 137/137_32 079/79_68 079/79_73; do
  [ -f "$(basename $f).bvh" ] || curl -sfL -o "$(basename $f).bvh" "$B/$f.bvh" || echo "failed $f"
done
