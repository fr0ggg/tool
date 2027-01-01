// Shared scene measurements (metres) so the 2D pixel-art style and the 3D styles
// show the same corridor from the same camera.
export const HW = 0.8;        // corridor half width
export const H = 2.6;         // ceiling height
export const L = 4.4;         // distance camera -> end door
export const Z0 = 0.3;        // corridor geometry starts this far in front of the camera
export const CAM_Y = 1.5;
export const FOV = 68;        // vertical, degrees (portrait 9:16)
export const DOOR = { hw: 0.55, h: 2.1, winHW: 0.4, winY0: 1.0, winY1: 2.0 };
export const SIDE = { w: 0.85, h: 2.05, leftZ: 2.5, rightZ: 3.45 };
export const LAMP_Z = 2.5;
export const FIG_Z = 0.32;    // figure stands this far behind the glass
export const TILT = 0.52;     // head tilt in radians (about 30 degrees: too far)
export const LANTERN = [0.25, -0.5, -0.85]; // camera space

// Idle animation shared by all styles.
export function idle(t) {
  const h = (n) => { const s = Math.sin(n * 127.1) * 43758.5453; return s - Math.floor(s); };
  let flick = 0.93 + 0.05 * Math.sin(t * 11.3) + 0.035 * Math.sin(t * 23.7 + 1.3);
  if (h(Math.floor(t * 9)) > 0.93) flick -= 0.28;
  // dying ceiling lamp: mostly dim, stutters
  let lamp = 0.8 + 0.1 * Math.sin(t * 50);
  const lh = h(Math.floor(t * 6) + 40.5);
  if (lh > 0.8) lamp *= 0.25; else if (lh > 0.72) lamp *= 1.25;
  // blink ~ every 4 s, 130 ms long
  const bp = t % 4.3;
  const blink = (bp > 3.9 && bp < 4.03) ? 0.1 : 1;
  // two quick knocks every ~6 s
  const kp = t % 6.1;
  let knock = 0;
  if (kp < 0.5) knock = Math.max(0, Math.sin(kp * Math.PI * 4)) ** 2;
  return {
    time: t, flick, lamp, blink, knock,
    breathe: Math.sin(t * 1.25),
    sway: Math.sin(t * 0.6),
    tilt: TILT + 0.035 * Math.sin(t * 0.45) + (h(Math.floor(t * 0.7) + 9.1) > 0.85 ? 0.07 : 0),
    camX: Math.sin(t * 0.5) * 0.035,
    camY: Math.sin(t * 0.83) * 0.012,
    camRoll: Math.sin(t * 0.37) * 0.006,
    camYaw: Math.sin(t * 0.29) * 0.012,
  };
}
