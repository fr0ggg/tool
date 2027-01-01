// Monster viewer: one aberration in the corridor, through the house pipeline (style 8).
//   ?m=<id>  ?state=<any state of the monster>  ?cam=porta|vicino|corridoio   ?side=-1   ?label=0
//   ?t=<seconds> freezes the clock (the state starts at t = 0; the 1.5 s before are simulated so hair and cloth settle)
//   ?move=0 keeps the monster on the spot in walk/run/retreat (default: it really travels at gait.speed)
//   ?yaw=<deg> turns it (90 = profile)   ?z=<m> start distance from the camera
// Keys: left/right = monster, up/down = state, C = camera, space = freeze, R = restart the state.
import { createPipeline } from './pipeline.js';
import { idle, L } from './layout.js';
import { MONSTERS, buildMonster } from './monsters.js';

const q = new URLSearchParams(location.search);
const ids = Object.keys(MONSTERS), CAMS = ['porta', 'vicino', 'corridoio'];
const label = document.getElementById('label');
if (q.get('label') === '0') label.style.display = 'none';
let id = MONSTERS[q.get('m')] ? q.get('m') : ids[0];
let state = q.get('state') || 'idle', cam = CAMS.includes(q.get('cam')) ? q.get('cam') : 'porta';
let freeze = q.has('t') ? parseFloat(q.get('t')) : null;
let zq = q.has('z') ? parseFloat(q.get('z')) : null, move = q.get('move') !== '0', yaw = (parseFloat(q.get('yaw') || '0') * Math.PI) / 180;

const pipe = createPipeline(document.getElementById('gl'));
const world = pipe.world;
const kit = { M: world.M, T: world.T, noND: world.noND, mats: world.mats };
let mon = null, stateStart = 0, clock = 0, spotZ = 0, camZ = 0;
const events = [];
const LOCO = { walk: 1, approach: 0, run: 1, retreat: -1 };

function place() {
  const meta = MONSTERS[id];
  if (!meta.stati.includes(state)) state = 'idle';
  // door spot: the wall is 0.12 m in front of the origin (opts.door.z); corridor spot: in front of the door
  spotZ = state === 'peek' || meta.posto === 'porta' ? -L - 0.12 : -L + 0.75;
  camZ = cam === 'vicino' ? spotZ + 1.25 : cam === 'corridoio' ? 0 : spotZ + 2.7;
  if (zq != null) spotZ = camZ - zq;
  if (LOCO[state] && move && zq == null) spotZ = LOCO[state] > 0 ? -L + 0.1 : -L + 2.6, camZ = 0;
  mon.group.rotation.y = yaw;
  pipe.setStyle(8, { figure2: false, camZ });
  for (const k in world.lods) world.lods[k].fig.visible = false;        // the placeholder person
  world.setTex('px');
  stateStart = freeze != null ? 0 : clock;
  mon.setState(state, stateStart);
  label.innerHTML = `${meta.nome} <small>· ${state} · ${cam} · ${mon.triangles()} triangoli<br>${meta.descrizione}</small>`;
}
function spot(t) {
  const ts = Math.max(0, t - stateStart), sp = state === 'run' ? MONSTERS[id].gait.runSpeed : MONSTERS[id].gait.speed;
  let d = LOCO[state] && move ? LOCO[state] * sp * ts : 0;
  if (freeze == null && LOCO[state] && move) d = LOCO[state] * ((sp * ts) % 3.2);
  mon.group.position.set(Math.sin(yaw) * d, 0, spotZ + Math.cos(yaw) * d);
}
function load(side = q.get('side') === '-1' ? -1 : 1) {
  if (mon) mon.dispose();
  mon = buildMonster(id, kit, { side, onEvent: (name, data) => events.push([+(clock - stateStart).toFixed(2), name, data]) });
  world.scene.add(mon.group);
  place();
  if (freeze != null) for (let t = Math.max(0, freeze - 1.5); t < freeze; t += 1 / 30) { spot(t); mon.update({ time: t }); }
}
world.setDoorOpen(true);
const errors = [];
try { load(); } catch (e) { errors.push(String(e && e.stack || e)); console.error(e); }

addEventListener('keydown', (e) => {
  const st = MONSTERS[id].stati;
  if (e.key === 'ArrowRight') { id = ids[(ids.indexOf(id) + 1) % ids.length]; load(); }
  else if (e.key === 'ArrowLeft') { id = ids[(ids.indexOf(id) + ids.length - 1) % ids.length]; load(); }
  else if (e.key === 'ArrowDown') { state = st[(st.indexOf(state) + 1) % st.length]; place(); }
  else if (e.key === 'ArrowUp') { state = st[(st.indexOf(state) + st.length - 1) % st.length]; place(); }
  else if (e.key === 'c' || e.key === 'C') { cam = CAMS[(CAMS.indexOf(cam) + 1) % CAMS.length]; place(); }
  else if (e.key === 'r' || e.key === 'R') place();
  else if (e.key === ' ') freeze = freeze == null ? clock : null;
});

let frames = 0;
function frame(now) {
  clock = freeze ?? now / 1000;
  const a = idle(clock);
  if (mon) { spot(clock); mon.update(a); }
  pipe.render(a, clock);
  frames++;
  window.__mostri = { frames, id, state, cam, triangles: mon ? mon.triangles() : 0, errors, events };
  requestAnimationFrame(frame);
}
window.__mon = () => mon;
// still for the contact sheets: __cell('m=lungo&state=walk&t=1.2&cam=porta&yaw=90&move=0&z=1.5') -> data URL (same task, no reload)
window.__cell = (qs) => {
  const p = new URLSearchParams(qs); const nid = p.get('m') || id;
  state = p.get('state') || 'idle'; cam = p.get('cam') || 'porta'; freeze = parseFloat(p.get('t') || '0');
  move = p.get('move') !== '0'; yaw = (parseFloat(p.get('yaw') || '0') * Math.PI) / 180; zq = p.has('z') ? parseFloat(p.get('z')) : null; id = nid; clock = freeze;
  load(p.get('side') === '-1' ? -1 : 1); const a = idle(freeze); spot(freeze); mon.update(a); pipe.render(a, freeze);
  return pipe.renderer.domElement.toDataURL('image/png');
};
window.__lib = { MONSTERS, buildMonster, kit, world };
requestAnimationFrame(frame);
