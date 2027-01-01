# Tarantismo

One-minute vertical short (1080x1920) drawn entirely in code: Canvas 2D ink puppets inside three.js sets, rendered headless and cut to a 134 BPM track.

- `lib.js` drawing helpers and layers, `chars.js` puppets, `sets.js` 3D sets, `scenes.js` timeline, captions and compositing
- `audio.py` re-cuts `music.mp3` to the scene grid and adds sound effects
- `render.js` renders frames to video

Needs ffmpeg, numpy and the Inter font.

```bash
npm install
ffmpeg -i music.mp3 -ac 2 -ar 44100 music.wav && python3 audio.py music.wav final.wav
node render.js video.mp4 60 0 3600
ffmpeg -i video.mp4 -i final.wav -c:v copy -c:a aac -b:a 256k tarantismo.mp4
```
