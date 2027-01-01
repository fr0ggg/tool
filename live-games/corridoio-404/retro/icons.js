// Pixel-art HUD icons (16x16, 4 colours, no text). drawIcon(name, scale) returns a <canvas>
// that must be shown with image-rendering: pixelated.
const PAL = { '.': null, k: '#14100f', d: '#5a3a22', g: '#caa85a', w: '#efe6c8', r: '#b03a28', s: '#667159' };
export const ICONS = {
  // door ajar: "open / answer"
  porta: [
    '................', '..kkkkkkkkkkkk..', '..kddddddddkwk..', '..kdggggggdkwk..', '..kdgddddgdkwk..', '..kdgddddgdkwk..',
    '..kdggggggdkwk..', '..kddddddddkwk..', '..kdddddddgkwk..', '..kddddddddkwk..', '..kdggggggdkwk..', '..kdgddddgdkwk..',
    '..kdgddddgdkwk..', '..kdggggggdkwk..', '..kkkkkkkkkkkk..', '................'],
  // closed / locked door: "refuse"
  chiudi: [
    '................', '..kkkkkkkkkkkk..', '..kddddddddddk..', '..kdggggggggdk..', '..kdgddddddgdk..', '..kdgddddddgdk..',
    '..kdggggggggdk..', '..kddddddddddk..', '..kddddkkddddk..', '..kdddkrrkdddk..', '..kdddkrrkdddk..', '..kddddkkddddk..',
    '..kdggggggggdk..', '..kdggggggggdk..', '..kkkkkkkkkkkk..', '................'],
  lanterna: [
    '................', '......kkkk......', '.....k....k.....', '.....k....k.....', '......kkkk......', '.....kkkkkk.....',
    '....kggggggk....', '....kgwwwwgk....', '....kgwggwgk....', '....kgwggwgk....', '....kgwwwwgk....', '....kggggggk....',
    '....kkkkkkkk....', '...kddddddddk...', '...kkkkkkkkkk...', '................'],
  occhio: [
    '................', '................', '................', '.....kkkkkk.....', '...kkwwwwwwkk...', '..kwwwkkkkwwwk..',
    '.kwwwkssssskwwk.', '.kwwkssskksskwk.', '.kwwkssskksskwk.', '.kwwwkssssskwwk.', '..kwwwkkkkwwwk..', '...kkwwwwwwkk...',
    '.....kkkkkk.....', '................', '................', '................'],
  mano: [
    '................', '......k.k.......', '....k.kwkwk.....', '...kwkkwkwkk....', '...kwkkwkwkwk...', '...kwkkwkwkwk...',
    '...kwwwwwwkwk...', '.kkkwwwwwwwwk...', '.kwkwwwwwwwwk...', '.kwwwwwwwwwwk...', '..kwwwwwwwwwk...', '...kwwwwwwwk....',
    '....kwwwwwwk....', '....kwwwwwwk....', '....kkkkkkkk....', '................'],
};
export function drawIcon(name, scale = 4) {
  const rows = ICONS[name] || ICONS.porta;
  const cv = document.createElement('canvas');
  cv.width = cv.height = 16 * scale;
  cv.style.imageRendering = 'pixelated';
  const c = cv.getContext('2d');
  rows.forEach((row, y) => [...row].forEach((ch, x) => { if (PAL[ch]) { c.fillStyle = PAL[ch]; c.fillRect(x * scale, y * scale, scale, scale); } }));
  return cv;
}
