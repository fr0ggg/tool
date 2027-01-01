# Tarantismo

One-minute vertical short (1080x1920) made entirely in code: sculpted and rigged 3D characters, procedural textures and sets, rendered with three.js in headless Chromium and cut to a 134 BPM track.

- `textures.py` generates the colour and normal maps (`tex/`)
- `sculpt.py` sculpts heads, hands and clothed bodies as distance fields and writes skinned meshes (`models/`)
- `v2/core.js` renderer, materials, lights, ink outlines, depth of field and tone mapping
- `v2/chars.js` skeleton, arm and leg IK, hands, faces and cloth skirts
- `v2/props.js` instruments, dance steps, poses and crowds
- `v2/sets.js` village square, wheat field, house and study; `v2/micro.js` spider and microscopic scenes
- `v2/main.js` the 20 scenes and final compositing; `v2/overlay.js` and `lib.js` title and captions
- `audio.py` re-cuts `music.mp3` to the scene grid and adds sound effects

Needs ffmpeg, Python with numpy, scipy, scikit-image and Pillow, and the Inter font.

```bash
npm install
python3 textures.py && python3 sculpt.py
ffmpeg -i music.mp3 -ac 2 -ar 44100 music.wav && python3 audio.py music.wav final.wav
node v2/render.js video.mp4 60 0 3600
ffmpeg -i video.mp4 -i final.wav -c:v libx264 -crf 17 -c:a aac -b:a 256k -shortest tarantismo.mp4
```

`node v2/render.js stills <dir> - 5.2 33` renders single frames at the given seconds. `RS=.5` renders a faster half-resolution preview. Frame ranges can be rendered in parallel and concatenated.
