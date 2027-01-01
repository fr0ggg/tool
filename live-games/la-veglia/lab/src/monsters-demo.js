// Monster viewer: one aberration in the corridor, through the house pipeline (style 8).
//   ?m=<id>  ?state=idle|approach|reveal|lunge|peek  ?cam=porta|vicino|corridoio
//   ?t=<seconds> freezes the clock (the state starts at t = 0)   ?label=0   ?side=-1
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

const pipe = createPipeline(document.getElementById('gl'));
const world = pipe.world;
const kit = { M: world.M, T: world.T, noND: world.noND, mats: world.mats };
let mon = null, stateStart = 0, clock = 0;

function place() {
  const meta = MONSTERS[id];
  if (!meta.stati.includes(state)) state = 'idle';
  // door spot: the wall is 0.12 m in front of the origin (opts.door.z); corridor spot: in front of the door
  const spotZ = state === 'peek' || meta.posto === 'porta' ? -L - 0.12 : -L + 0.75;
  mon.group.position.set(0, 0, spotZ);
  const camZ = cam === 'vicino' ? spotZ + 1.25 : cam === 'corridoio' ? 0 : spotZ + 2.7;
  pipe.setStyle(8, { figure2: false, camZ });
  for (const k in world.lods) world.lods[k].fig.visible = false;        // the placeholder person
  world.setTex('px');
  stateStart = freeze != null ? 0 : clock;
  mon.setState(state, stateStart);
  label.innerHTML = `${meta.nome} <small>· ${state} · ${cam} · ${mon.triangles()} triangoli<br>${meta.descrizione}</small>`;
}
function load() {
  if (mon) mon.dispose();
  mon = buildMonster(id, kit, { side: q.get('side') === '-1' ? -1 : 1 });
  world.scene.add(mon.group);
  place();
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
  if (mon) mon.update(a);
  pipe.render(a, clock);
  frames++;
  window.__mostri = { frames, id, state, cam, triangles: mon ? mon.triangles() : 0, errors };
  requestAnimationFrame(frame);
}
window.__mon = () => mon;
requestAnimationFrame(frame);
