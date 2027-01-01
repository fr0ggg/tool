#!/usr/bin/env python3
"""Costruisce gli effetti di entrambi i giochi dalle registrazioni CC0.
   Si lancia con: python3 make.py CARTELLA_SORGENTI   (le sorgenti si scaricano con fetch.sh)
   Scrive sfx/*.ogg nei due giochi e audio-lab/manifest.json."""
import sys, os, json, glob, shutil
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from dsp import *

ROOT = os.path.abspath(sys.argv[1]); HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'corridoio-404', 'sfx'); OUT2 = os.path.join(HERE, '..', 'la-veglia', 'sfx')
INDEX = [os.path.join(d, f) for d, _, fs in os.walk(ROOT, followlinks=True) if '/.git' not in d for f in fs if f.lower().endswith(('.wav', '.ogg', '.flac', '.mp3'))]
USED, FILES, MAN = set(), [], {}

def S(key, a=0, b=None):
    """Sorgente per pezzo di percorso (deve essere unico)."""
    m = [p for p in INDEX if key in p]
    if len(m) != 1: raise SystemExit('sorgente ambigua o mancante: %s -> %s' % (key, m[:4]))
    USED.add(os.path.relpath(m[0], ROOT)); return cut(load(m[0]), a, b)

def put(name, sounds, db, loopfile=None, maxlen=None, a=.001, b=.04, q=3):
    """Salva le varianti di un nome allo stesso volume percepito."""
    for i, x in enumerate(sounds):
        x = trim(hp(x, 28)); x = x[:n(maxlen)] if maxlen else x
        FILES.append((level(fade(x, a, b), db), name + '_%d.ogg' % (i + 1), q))
    MAN[name] = {'n': len(sounds)}
    if loopfile is not None:
        FILES.append((level(hp(np.tile(loopfile, 3), 28)[len(loopfile):2 * len(loopfile)], db - 3), name + '_loop.ogg', q)); MAN[name]['loop'] = 1

def hits(x, gap=.35, thr=-14):
    r, h = rms(x); db = 20 * np.log10(r / np.quantile(r, .98)); o = []
    for i in range(3, len(r)):
        if db[i] > thr and db[i] - db[max(0, i - 6):i].min() > 8 and (not o or (i - o[-1]) * h / SR > gap): o.append(i)
    return [i * h / SR for i in o]
def singles(x, dur=.34, gap=.35, pre=.012, want=6):
    """Un colpo per file: prende quelli con piu' silenzio prima e meno code dopo."""
    t = hits(x, gap); c = []
    for i, s in enumerate(t):
        e = min(s + dur, (t[i + 1] - .03) if i + 1 < len(t) else 9e9)
        y = cut(x, max(0, s - pre), e)
        if len(y) < n(dur * .7): continue
        r, h = rms(y); k = np.argmax(r); late = r[k + n(.13) // h:].max() if k + n(.13) // h < len(r) else 0
        c.append((late / r.max(), s, y))
    c.sort(key=lambda z: z[0]); return [y for _, _, y in sorted(c[:want], key=lambda z: z[1])]

G = 'public/sounds/'; M = 'package/Sounds/'; W = 'workshop/workshop - '; T = 'sfx-cc0/'; C1 = '80-CC0-creature-SFX_0/'; C2 = '80-CC0-creature-sfx-2/'
V2 = 'sfx_100_v2/sfx100v2_'; MW = '100-CC0-wood-metal-SFX/'; BF = 'sfx_breaking_and_falling/bfh1_'
OW = 'Owlish Media Sound Effects/'; WT = 'wet_towel_on_floor/wet_towel_on_floor-'; GM = 'wav/qubodup-GhostMoan'
def warm(x, g=.5, a=160, b=1500):
    """Armoniche medie: un suono sotto i 100 Hz si sente anche da un telefono."""
    x = unit(x); return mix((x, 0, 1), (unit(bp(np.tanh(x * 14), a, b)), 0, g))
softs = lambda i: S(G + 'impact-sounds/impactSoft_heavy_00%d' % i)
kick = lambda i, r=1: unit(rate(softs(i), r))

# ------------------------------------------------------------------ passi
ow = [denoise(S(OW + 'Footsteps/step%d.wav' % i), 1.5) for i in (1, 2, 3, 4)]
carpet = [S(G + 'impact-sounds/footstep_carpet_00%d' % i) for i in (0, 1, 3)]
def step(x, c, r, w=.35): return lp(mix((unit(rate(trim(x, -24), r)), 0, 1), (unit(rate(c, r * .9)), .004, w)), 4200, 1)
put('step', [step(ow[i % 4], carpet[i % 3], r) for i, r in enumerate((1, .94, 1.05, 1, .9, 1.02))], -19, maxlen=.34)
put('stepRun', [mix((step(ow[i % 4], carpet[(i + 1) % 3], r, .5), 0, 1), (kick(i, 1.25)[:n(.22)], 0, .45)) for i, r in enumerate((1.12, 1.06, 1.16, 1.1, 1.02))], -18, maxlen=.28)
# le registrazioni lunghe sul parquet hanno due appoggi per passo: meglio passi singoli con sotto il tonfo dell'asse
wood = [mix((unit(rate(trim(S(G + 'rpg-audio/footstep0%d.mp3' % k), -24), r)), 0, .9), (unit(rate(S(G + 'impact-sounds/footstep_wood_00%d' % (k % 5)), 1.1)), .002, .55)) for k, r in ((4, 1), (5, .95), (6, 1), (0, .8), (8, .82), (7, .86))]
put('stepWood', [lp(x, 4200, 1) for x in wood], -18, maxlen=.32)
st = denoise(S(M + 'Effects/Footsteps/Footsteps-Concrete-Corridor', 2.2, 17), 1.6)
put('stepStone', [lp(x, 6500, 1) for x in singles(st, .42)], -20)
tree = denoise(S('tree_creak.flac'), 2.2); hinge = denoise(S('creaky_door_hinge.wav'), 2.6, .03)
cks = [cut(tree, .1, .55), cut(tree, .55, 1.0), cut(tree, 2.75, 3.2), cut(tree, 3.75, 4.2)]
put('stairs', [mix((unit(rate(wood[i], .86)), 0, 1), (unit(fade(rate(cks[i], .8), .03, .1)), .07, .33)) for i in range(4)], -19, maxlen=.7)

# ------------------------------------------------------------------ porte
latch = [trim(denoise(S('DoorLockSounds/' + k + '.wav'), 1.5), -18, .012) for k in ('DoorOpen', 'UnlockDoor', 'DoorLock')]
jig = denoise(S('DoorLockSounds/LockedDoorHandleJiggle.wav'), 1.5)
short = denoise(S(M + 'Effects/Doors/Door-Creak-Short'), 1.5)
c1, c2, c3 = cut(hinge, .3, 2.05), cut(hinge, 1.9, 3.2), cut(tree, .1, 1.95)
creaks = [rate(c1, .82 + .16 * np.sin(np.linspace(0, 5, n(2.3)))), rate(c2, .9), rate(c3, .8), rate(short, .72), rate(c1, np.linspace(1.0, .62, n(2.1))), rate(cut(tree, 2.7, 4.6), .7)]
put('doorCreak', [lp(fade(x, .05, .2), 5200, 1) for x in creaks], -21)
dor = ['door/door-0%d.flac' % i for i in range(1, 10)]
put('doorOpen', [mix((unit(trim(latch[0])), 0, .9), (unit(fade(rate(c1, r1), .08, .3)), .3, .5), (kick(1, .9), .33, .2)) if k == 0 else
                 mix((unit(trim(latch[1])), 0, .8), (unit(fade(rate(c3, r1), .08, .3)), .34, .5), (kick(2, .9), .36, .2)) if k == 1 else
                 mix((unit(trim(S(dor[3]))), 0, .8), (unit(fade(rate(short, r1), .05, .2)), .22, .5)) for k, r1 in enumerate((.95, .9, .85))], -19, maxlen=2.3, b=.3)
put('doorClose', [room(mix((unit(rate(x, .92)), 0, 1), (kick(i, 1), 0, .4)), .3, .12) for i, x in enumerate((S(dor[3]), S(dor[4]), denoise(S(M + 'Effects/Doors/Door-Wood-Open-Close', 4.4, 5.6), 1.5)))], -18, maxlen=1.1, b=.25)
sl = [S('starninjas/door.%d.ogg' % i) for i in (2, 4)] + [S(MW + 'wood_slam_04')]
put('doorSlam', [room(mix((unit(lp(rate(x, .85), 5000, 1)), 0, 1), (kick(i, .7), t, .9)), .7, .22) for i, (x, t) in enumerate(zip(sl, (.17, .45, .06)))], -12, maxlen=1.5, b=.5)
thud = [trim(S(BF + 'wood_hit_01')), trim(S(MW + 'wood_hit_05')), trim(S(MW + 'wood_hit_07'))]
def shake(seq, r): return mix(*[(unit(rate(jig, r)), 0, .8)] + [(unit(rate(thud[k % 3], .8)), t, v) for k, (t, v) in enumerate(seq)])
put('doorShake', [shake([(.09, .6), (.25, .8), (.45, .9), (.62, .5)], .95), shake([(.1, .8), (.3, .5), (.5, 1)], .88), shake([(.05, .5), (.18, .7), (.4, .9), (.55, .7), (.72, .9)], 1.04)], -17, maxlen=1.4, b=.15)
put('handle', [trim(rate(cut(jig, 0, .38), .95)), trim(rate(cut(jig, .36, .9), .9)), trim(latch[0])], -22)
put('lock', [trim(latch[1]), trim(rate(latch[2], .9)), lp(S(T + 'keyhole-lockbox-turn-01'), 5000, 1)], -20)
put('chain', [lp(rate(S(G + 'opengameart/chain-%d.mp3' % i), .55), 2600, 2) for i in (2, 3, 4)], -22)

# ------------------------------------------------------------------ luce e corrente
put('switch', [lp(S(M + 'Effects/Interior/Switch-Breaker-Household'), 7000, 1), lp(cut(S('Circuit Breaker/switch on.wav'), .42), 7000, 1), S(M + 'Effects/Interior/Light-On-Hall-Heavy', 0, .8)], -20, b=.2)
fk = S(M + 'Effects/Interior/Light-Tube-Flicker-On'); tb = S(M + 'Soundscape/Details/Detail-Tube-Buzz'); nh = S(M + 'Soundscape/Details/Detail-Neon-Hum')
put('flicker', [lp(cut(fk, a, b), 6500, 1) for a, b in ((.68, 1.5), (1.9, 2.9), (2.9, 3.95), (4.1, 5.5))], -25)
bz = lp(mix((unit(cut(tb, 2, 8.5)), 0, 1), (unit(cut(nh, 4, 10.5)), 0, .35)), 5000, 1)
put('buzz', [fade(cut(bz, 0, 2.2), .05, .4)], -28, loopfile=loop(cut(bz, 0, 6), .6), b=.3)
brk = S(M + 'Effects/Interior/Switch-Breaker-Heavy')
def down(x, t): return x[:0] if t <= 0 else rate(x, np.linspace(1, .12, n(t)) ** 1.3) * np.linspace(1, 0, len(rate(x, np.linspace(1, .12, n(t)) ** 1.3))) ** .8
put('powerDown', [mix((unit(cut(brk, a, a + 1.4)), 0, 1), (unit(down(rate(bz, r), 1.9)), .02, .55), (kick(i, .6), 0, .5)) for i, (a, r) in enumerate(((.16, 1), (1.6, .8)))], -16, b=.4)
put('powerUp', [mix((unit(cut(brk, 1.6, 2.9)), 0, .9), (unit(cut(fk, .68, 2.2)), .2, .35), (unit(fade(cut(bz, 0, 2.2), 1.2, .8)), .2, .45)), mix((unit(S(M + 'Effects/Interior/Light-On-Hall-Heavy', 0, 1.8)), 0, .9), (unit(cut(fk, 2.9, 4.2)), .25, .35), (unit(fade(rate(cut(bz, 2, 5), .9), 1, .9)), .25, .45))], -18, maxlen=2.6, b=.5)

# ------------------------------------------------------------------ colpi
ww = S(W + 'wood on wood 2.wav'); wt2 = S(W + 'wood on wood thuds.wav'); wc = S(W + 'wood on concrete.wav')
put('knock', [lp(mix((unit(x), 0, 1), (unit(lp(rate(x, .7), 700)), 0, .5)), 3800, 1) for x in singles(ww, .3, .35, .006, 3) + singles(wt2, .3, .35, .006, 3)], -17, maxlen=.3, b=.08)
put('knockHard', [room(mix((unit(rate(x, .8)), 0, 1), (kick(i, 1), .002, .9)), .45, .15) for i, x in enumerate(singles(wc, .36, .35, .006, 4))], -13, maxlen=.75, b=.3)
sc = [S('scrapes/scrape-%d.wav' % i) for i in (4, 5, 7, 8)]
put('scratch', [fade(bp(rate(x, r), 250, 3800, 1), .03, .12) for x, r in zip(sc, (.62, .7, .58, .66))], -23)
put('boardHit', [mix((unit(lp(x, 4500, 1)), 0, 1), (kick(i, 1.1), .002, .5)) for i, x in enumerate((S(MW + 'wood_hit_07'), S(MW + 'wood_hammer_01'), S(MW + 'wood_hit_09'), S(BF + 'wood_hit_01')))], -15, b=.08)
put('boardDrop', [room(lp(rate(S(MW + 'wood_falling_0%d' % i), .85), 5000, 1), .35, .12) for i in (1, 3, 4)], -18, maxlen=1.6, b=.3)
gl = [S(G + 'impact-sounds/impactGlass_light_00%d' % i) for i in (0, 1, 3, 4)]
put('glassTap', [mix((unit(decay(rate(x, .75), .16)), 0, .6), (unit(rate(S('bones_rattle/%d.ogg' % k), .9)), 0, .4)) for k, x in zip((1, 3, 4, 8), gl)], -23, maxlen=.3, b=.1)
gmid = [S(G + 'impact-sounds/impactGlass_medium_00%d' % i) for i in (0, 1, 2)]
put('glassHand', [mix((unit(lp(S(WT + k + '.flac'), 1800)), 0, .9), (unit(decay(lp(rate(x, .38), 900), .4)), .003, .5), (kick(i, 1.4), 0, .4)) for i, (k, x) in enumerate(zip(('05', '03', '08'), gmid))], -18, maxlen=.6, b=.25)
thr = ['impactPunch_heavy_00%d' % i for i in range(3)]
pcl = [S(G + 'freesound/porcelain-%d.mp3' % i) for i in (1, 4)]
put('charmBreak', [mix((unit(trim(S(BF + 'wood_breaking_0%d' % k))), 0, .7), (unit(lp(rate(trim(p), .7), 4500, 1)), .05, .7), (unit(rate(S('bones_rattle/6.ogg'), .6)), .38, .3)) for k, p in zip((1, 3), pcl)], -18, maxlen=1.5, b=.4)

# ------------------------------------------------------------------ materia, aria, acqua
put('drip', [lp(rate(x, r), 6000, 1) for x, r in ((S(T + 'water-drop-01'), .8), (S(T + 'water-drop-02'), .85), (S(T + 'water-drop-03'), .8), (S(M + 'Effects/Interior/Drip-Single'), .75), (S(T + 'water-drop-01'), .62))], -23, b=.1)
ck = S(M + 'Soundscape/Details/Detail-Clock-Ticking')
put('clock', [lp(cut(ck, a, a + .3), 6000, 1) for a in (.74, 1.47, 2.2, 2.93)], -25, loopfile=lp(np.pad(ck, (0, max(0, n(5.915) - len(ck)))), 6000, 1))
wg = S(M + 'Effects/Weather/Wind-Gust-Corridor'); bw = S(M + 'Soundscape/Bed/Bed-Wind')
put('wind', [lp(fade(cut(wg, a, b), .9, 1.5), 3500, 1) for a, b in ((.3, 4.8), (5.5, 10), (10.6, 15))], -22, loopfile=loop(hp(lp(cut(bw, 10, 19.5), 700, 2), 90), 1.5), b=.5, q=2)
td, tm, tc = (S(M + 'Effects/Weather/Thunder-' + k) for k in ('Distant-Rumble', 'Mid-Crack-Rumble', 'Close-Strike'))
put('thunder', [fade(warm(cut(td, 3.6, 9.5), .4, 120, 900), .15, 2), fade(cut(tm, .8, 6.5), .02, 2), fade(lp(cut(tc, .5, 6), 3500, 1), .02, 2)], -14, b=1.5, q=2)
bl = [denoise(S('__owlstorm__blanket-movement-%d.wav' % i), 1.2) for i in (4, 6, 3)]
cl = [S(G + 'rpg-audio/cloth%d.mp3' % i) for i in (1, 2, 3)]
put('cloth', [lp(x, 4500, 1) for x in (cut(bl[0], .6, 1.5), cut(bl[1], .1, 1.0), cut(bl[2], 1, 1.9), rate(cl[0], .8), rate(cl[2], .8))], -24, b=.15)
bones = {i: S('deep_breaks/Deep Break %d.wav' % i) for i in (1, 2, 3, 4, 6, 8, 9)}
def snap(x, t, r, d=.16): return fade(rate(cut(x, t - .008, t + d), r), .001, .06)
put('crack', [snap(bones[1], .13, .95), snap(bones[2], .30, .9), snap(bones[4], .43, .95, .2), snap(bones[6], .37, .9, .2), snap(bones[9], .24, .85, .2), lp(trim(S(MW + 'wood_cracking_04')), 4500, 1), lp(rate(trim(S(BF + 'wood_breaking_02')), .8), 4000, 1)], -18, maxlen=.35)
s12 = [S('scrapes/scrape-%d.wav' % i) for i in (1, 2)]
def dragg(a, r, c): return fade(lp(mix((unit(rate(a, r)), 0, .8), (unit(rate(c, .7)), .03, .5)), 2200, 1), .08, .3)
put('drag', [dragg(s12[0], .68, bl[0]), dragg(s12[1], .6, bl[1]), dragg(rev(s12[0]), .62, bl[2])], -20, maxlen=2.1, b=.3)
bf2 = denoise(S('Human/breath-female2.wav'), 1.6); bm = denoise(S('Human/breath-male.wav'), 1.8); gs = denoise(S('Human/gasp1.wav'), 1.6); fb = S('Human/freakedbreath.wav'); ghost = S('ghostbreath.flac')
def air(x, r, t=5000): return lp(fade(rate(x, r), .06, .18), t, 1)
breaths = [air(cut(bf2, .1, .62), .68), air(cut(bf2, .88, 1.5), .62), air(cut(bf2, 1.72, 2.3), .7), air(cut(gs, 1.15, 1.75), .7), air(cut(bf2, 3.36, 4), .6)]
put('breath', breaths, -24, loopfile=loop(np.concatenate([np.pad(b, (0, n(.55))) for b in (breaths[0], air(cut(bf2, .5, .85), .5) * .6, breaths[1], air(cut(bf2, 1.3, 1.65), .5) * .6, breaths[2], air(cut(bf2, 1.3, 1.65), .55) * .6)]), .1), b=.1)
put('breathClose', [air(cut(fb, .18, .75), .6, 4200), mix((trim(air(cut(gs, .1, .5), .5, 4200), -20), 0, 1), (air(cut(bf2, .5, .85), .4), .75, 1.6)), mix((unit(air(ghost, .9)), 0, .6), (unit(air(cut(fb, .3, .7), .5)), .6, .8)), air(S(G + 'freesound/gasp-2.mp3', 0, .45), .5, 4200)], -18, b=.3, maxlen=2.6)
chants = {i: S('Creepychanting/chant%d.wav' % i) for i in (3, 4, 7, 8, 9, 10)}
def wh(i, a, b, r=.9, s=1): return hp(rate(lp(hp(whisperize(denoise(cut(chants[i], a, b), 1.3), seed=s), 450), 6500, 1), r), 380, 3)
wsp = [fade(x, .08, .25) for x in (wh(7, .15, 2.1), wh(9, .8, 2.6, .85), wh(8, .1, 1.6, .9), wh(10, .2, 1.9, .88), wh(4, .4, 2.3, .95), wh(3, .05, 1.9, .92))]
put('whisper', wsp, -24, maxlen=2.1, b=.2)
hs, hf = S('heartbeat-sounds/heartbeat_slow_0.wav'), S('heartbeat-sounds/heartbeat_fast_0.wav')
hm = S('heartbeat.mp3_.flac', .12, .85)
# il battito vero sta sotto i 100 Hz: uno strato medio lo fa sentire anche da un telefono
def beat(x, g): return mix((unit(x), 0, 1), (unit(bp(np.tanh(unit(x) * 14), 150, 700)), 0, g))
put('heart', [beat(cut(hs, 0, .62), .9), beat(cut(hs, .88, 1.5), .8), beat(cut(hf, 0, .5), .85)], -17, b=.1)
put('candleOut', [mix((unit(air(cut(fb, .36, .62), .8, 3000)), 0, .9), (unit(lp(S(G + 'freesound/matchstick-3.mp3', .9, 1.5), 4000, 1)), .2, .15)), mix((unit(air(cut(bf2, .9, 1.25), .9, 2600)), 0, .9), (unit(lp(S(G + 'freesound/matchstick-1.mp3', .5, .9), 4000, 1)), .22, .15))], -22, b=.2)
put('matchLight', [lp(rate(S(G + 'freesound/matchstick-1.mp3', 0, .95), .9), 6500, 1), lp(rate(S(G + 'freesound/matchstick-3.mp3', 0, 1.3), .9), 6500, 1), lp(S(T + 'match-light-01'), 6500, 1)], -21, b=.35)
bowl = S(M + 'Effects/Moments/Bell-Tibetan-Bowl')
put('gift', [fade(lp(rate(cut(bowl, 0, 4), r), 1500), .004, 2.2) for r in (.62, .56)], -23, maxlen=4, b=1.2, q=2)

# ------------------------------------------------------------------ momenti
cym = S(M + 'Effects/Moments/Riser-Cymbal-Swell'); boomd = S(M + 'Effects/Moments/Boom-Low-Distant')
gate = S(G + 'freesound/gate-3.mp3')
def ramp(x, p=2.2): return x * np.linspace(0, 1, len(x)) ** p
put('riser', [ramp(mix((unit(lp(rate(cut(cym, 2.6, 5.4), .8), 2600, 1)), 0, .7), (unit(rev(cut(rate(boomd, .8), 0, 3.4))), 0, .8))), ramp(mix((unit(lp(rate(gate, .55), 1400, 1))[:n(3.4)], 0, .8), (unit(rev(cut(td, 4.1, 7.4))), 0, .7)))], -15, maxlen=3.6, b=.03)
put('boom', [x if i == 0 else warm(x, .5, 120, 900) for i, x in enumerate([fade(warm(rate(boomd, .85), .35, 120, 900), .001, 1.5)[:n(3.5)], room(mix((kick(0, .45), 0, 1), (unit(lp(rate(S(M + 'Effects/Doors/Door-Metal-Slam'), .5), 900)), 0, .7)), 1.6, .35, 700), room(mix((kick(3, .5), 0, 1), (unit(lp(S(M + 'Effects/Impacts/Rubble-Debris-Crash', 0, 2.5), 500)), 0, .6)), 1.2, .3, 700)])], -12, maxlen=3.5, b=1)
put('reverse', [ramp(rev(x), 1.4) for x in (room(lp(rate(sl[0], .6), 3000, 1), 1, .5), cut(boomd, 0, 1.9), room(rate(lp(c2, 3000), .7), .9, .4))], -17, maxlen=2, b=.02)
towel = [S(WT + k + '.flac') for k in ('05', '08', '04', '09')]
slap = [lp(rate(x, .9), 1900, 1)[:n(.28)] for x in towel]
def crawlseq(ts, c): return mix(*[(unit(fade(slap[i % 4], .001, .12)), t, .8 - .1 * (i % 2)) for i, t in enumerate(ts)] + [(unit(rate(c, .8)), .06, .35), (unit(snap(bones[1 if c is bl[0] else 6], .13 if c is bl[0] else .37, .85)), ts[1] + .1, .45)])
put('crawl', [crawlseq((0, .31, .72, 1.02), bl[0]), crawlseq((0, .26, .5, .95), bl[1]), crawlseq((0, .42, .66, 1.15), bl[2])], -18, maxlen=1.7, b=.25)
# extra per l'ambiente
dp = S(W + 'dull pings.wav'); mt = S(W + 'metal tapping.wav')
put('pipe', [room(lp(rate(cut(dp, a, a + .5), .3), 1400), .9, .4, 1200) for a in (.47, 1.08)] + [room(lp(rate(cut(mt, a, a + .4), .28), 1400), .9, .4, 1200) for a in (.46, 1.45)], -25, maxlen=2.2, b=.8)
put('metal', [room(lp(rate(S(W + k + '.wav'), .45), 1300, 2), .8, .3, 1500) for k in ('clink thud', 'metal drop', 'metal drop 3')], -23, maxlen=2.2, b=.6)
bee = S(G + 'freesound/bee-3.mp3')
put('flies', [fade(hp(cut(bee, .5, 2.2), 150), .2, .5)], -27, loopfile=loop(hp(bee, 150), .6))
birds = S(M + 'Soundscape/Bed/Bed-Forest-Birds-Wind')
put('dawn', [mix((unit(fade(lp(rate(cut(bowl, 0, 5), .75), 1500), .01, 2.5)), 0, .6), (unit(fade(cut(birds, 10.5, 16.5), 1.5, 2)), .6, .5))], -21, b=1.5, q=2)

# ------------------------------------------------------------------ corpi dei mostri
put('mStep', [lp(mix((unit(rate(slap[i], .8)), 0, .55), (kick(i, .85), .002, .9)), 1500, 1) for i in range(4)], -16, maxlen=.5, b=.15)
put('mHand', [mix((unit(fade(slap[i], .001, .1)), 0, .9), (unit(rate(S('bones_rattle/%d.ogg' % k), .8)), .012, .25)) for i, k in enumerate((2, 5, 7, 9))], -19, maxlen=.3, b=.1)

# ------------------------------------------------------------------ voci dei mostri
scr = S(G + 'opengameart/scream-1.mp3'); scf = S('female_scream_1.ogg', .62, 1.5)
zc = {i: S('zombies/zombie-%d.wav' % i) for i in (1, 8, 12, 20)}
zm = {i: S('ZombieMoan%d.wav' % i) for i in (1, 2, 3)}
gm = {i: S(GM + '0%d.wav' % i) for i in (1, 2, 3, 4, 5)}
roar4, roar6, gr9, mo12, mo7, die3 = S(C2 + 'roar_04'), S(C2 + 'roar_06'), S(C2 + 'grunt_09'), S(C2 + 'monster_12'), S(C1 + 'monster_07'), S(C2 + 'die_03')
ratt = lambda ts, r=.7: mix(*[(unit(rate(S('bones_rattle/%d.ogg' % (k % 10)), r + .04 * (k % 3))), t, .5 + .1 * (k % 4)) for k, t in enumerate(ts)])
ser = lambda xs: mix(*[(unit(x), t, v) for x, t, v in xs])
def grit(x, f=26, d=.85):
    """Gola secca: la voce si apre e si chiude a scatti come un rantolo."""
    t = np.arange(len(x)) / SR; ph = np.cumsum(f * (1 + .25 * np.sin(2 * np.pi * 1.7 * t)) / SR) % 1
    return lp(x * (1 - d + d * np.exp(-ph * 5)), 5000, 1)
def screamlow(x, r, t=3200, seed=3):
    """Urlo rallentato e sporcato: intonazione che trema, voce che si rompe, aria dentro. Senza, sembra una tromba."""
    R = np.random.RandomState(seed); L = int(len(x) / r * 1.2)
    w = lp(R.randn(L), 7, 1); w /= np.abs(w).max(); y = unit(rate(x, r * (1 + .09 * w) * np.linspace(1.06, .86, L)))
    a = lp(R.randn(len(y)), 55, 2); a /= a.std(); y = y * np.clip(.6 + .45 * a, .05, 1.6)
    return lp(np.tanh(mix((y, 0, 1), (unit(whisperize(y, 400, seed)), 0, .45)) * 5), t, 1)
def voice(f, ev, sounds, db, **k): put('v_%s_%s' % (f, ev), sounds, db, **k)
# secca: schiocchi, ossa, gola che ticchetta
sn = [snap(bones[1], .13, .8), snap(bones[2], .30, .75), snap(bones[6], .37, .8, .2), snap(bones[9], .24, .7, .2), snap(bones[4], .43, .78, .2)]
croak = [grit(rate(zc[1], .62), 17), grit(rate(zm[2], .7)[:n(1.6)], 14), grit(rate(zc[8], .58), 20)]
voice('dry', 'breath', [fade(x, .1, .3) for x in croak], -23, b=.2, maxlen=1.8)
voice('dry', 'idle', [ratt((0, .07, .13, .24, .5, .56)), ser(((sn[0], 0, .8), (sn[3], .42, .5), (ratt((0, .06, .11)), .62, .4))), ratt((0, .11, .2, .27, .33, .38, .42, .45, .48), .85)], -23)
voice('dry', 'reveal', [ser([(sn[k % 5], t, .5 + k * .08) for k, t in enumerate((0, .22, .36, .47, .55, .61, .66))] + [(croak[1], .6, .4)])], -18, maxlen=2, b=.4)
voice('dry', 'attack', [ser([(sn[i], 0, .8), (sn[i + 1], .05, .7), (grit(screamlow(scr, r), 31, .7), .03, .9), (kick(i, .7), 0, .6)]) for i, r in ((0, .62), (2, .55))], -11, maxlen=1.9, b=.5)
voice('dry', 'hold', [ser([(sn[k % 5], t, .7) for k, t in enumerate((0, .5, .62, 1.2, 1.9, 2.0, 2.1))] + [(croak[0], .2, .35), (croak[2], 1.3, .35)])], -19, maxlen=3, b=.4)
# respiro: rantoli e aria risucchiata
rasp = [lp(mix((unit(b), 0, .8), (unit(fade(rate(z, .6), .1, .3))[:len(b)], 0, .35)), 4200, 1) for b, z in ((breaths[1], zm[1]), (breaths[2], zm[3]), (breaths[4], zc[12]))]
voice('breath', 'breath', rasp, -21, b=.15)
voice('breath', 'idle', [air(ghost, .8, 3500), mix((breaths[3], 0, 1), (air(cut(bf2, .5, .85), .42), .95, 1.5)), lp(unit(fade(rate(zm[1], .55), .2, .4))[:n(2)], 2600, 1)], -23, maxlen=2.6, b=.4)
voice('breath', 'reveal', [ramp(mix((unit(air(cut(fb, .1, .6), .3, 4000)), 0, .9), (unit(rev(air(ghost, 1.4))), 0, .5)), 1.1)], -18, maxlen=1.9, b=.06)
voice('breath', 'attack', [ser([(screamlow(x, r, 3600), 0, .75), (whisperize(rate(x, .7)), 0, .6), (kick(1, .6), 0, .6)]) for x, r in ((scr, .5), (scf, .52))], -11, maxlen=1.9, b=.5)
voice('breath', 'hold', [mix((rasp[0], 0, 1), (rasp[1], 1.1, .8), (unit(air(ghost, .8)), 0, .4))], -18, maxlen=3, b=.5)
# bassa: gemiti e brontolii
voice('low', 'breath', [warm(lp(fade(rate(x, r), .15, .3), 1600, 1), .7) for x, r in ((gr9, .55), (mo12, .5), (mo7, .8))], -21, maxlen=1.8, b=.25)
voice('low', 'idle', [fade(warm(x, .7), .25, .5) for x in (rate(gm[1], .8)[:n(3)], rate(cut(gm[4], .2, 2.4), .72), lp(rate(zc[20], .5), 1500, 1))], -22, maxlen=3, b=.5)
voice('low', 'reveal', [warm(ser([(lp(rate(gm[5], .62), 1600, 1), 0, .9), (lp(rate(mo7, .55), 700), .1, .7)]), .7)], -18, maxlen=2.6, b=.5)
voice('low', 'attack', [ser([(screamlow(roar4, .58, 2600), 0, .9), (screamlow(scr, .4, 2200), .02, .55), (kick(2, .5), 0, .8)]), ser([(screamlow(roar6, .55, 2600), 0, .9), (screamlow(die3, .5, 2400), .02, .6), (kick(3, .5), 0, .8)])], -11, maxlen=2, b=.5)
voice('low', 'hold', [warm(ser([(fade(rate(gm[2], .6), .2, .8)[:n(3)], 0, .9), (rate(gr9, .42), .4, .5)]), .7)], -18, maxlen=3, b=.6)
# sussurro
voice('whisper', 'breath', [air(cut(w, 0, .9), .9) for w in (wsp[1], wsp[3], wsp[5])], -24, b=.2)
voice('whisper', 'idle', [ser([(wsp[0], 0, .8), (rate(wsp[1], .8), .5, .45)]), ser([(wsp[4], 0, .7), (rev(wsp[2]), .3, .4)]), rate(wsp[3], .75)], -23, maxlen=2.7, b=.4)
voice('whisper', 'reveal', [ramp(ser([(rev(wsp[0]), 0, .6), (rev(wsp[4]), .1, .6), (rate(rev(wsp[5]), 1.1), .2, .5)]), 1.3)], -18, maxlen=2, b=.05)
voice('whisper', 'attack', [ser([(hp(whisperize(rate(x, r), 700), 200), 0, .9), (screamlow(x, r * .8, 2600), 0, .4), (wsp[k], .25, .5), (kick(k, .7), 0, .5)]) for k, (x, r) in enumerate(((scf, .7), (scr, .62)))], -12, maxlen=1.9, b=.5)
voice('whisper', 'hold', [ser([(wsp[0], 0, .6), (rate(wsp[4], .7), .2, .6), (wsp[3], .9, .7), (rate(wsp[2], .6), .6, .4)])], -18, maxlen=3, b=.5)
# tanti insieme
ms = lambda xs: lp(ser(xs), 3200, 1)
voice('many', 'breath', [ms([(rasp[0], 0, .7), (rate(rasp[1], .85), .17, .6), (rate(rasp[2], 1.15), .06, .5)]), ms([(rasp[2], 0, .7), (rate(rasp[0], 1.2), .22, .5), (rate(croak[0], 1.1), .05, .3)])], -21, maxlen=1.7, b=.3)
voice('many', 'idle', [ms([(rate(gm[1], .85), 0, .5), (rate(zm[1], .7), .2, .4), (wsp[1], .5, .5)]), ms([(rate(zc[12], .6), 0, .5), (rate(zc[20], .75), .3, .4), (rate(gm[5], .7), .1, .5)])], -22, maxlen=2.8, b=.6)
voice('many', 'reveal', [ramp(ms([(rate(zm[2], .7), 0, .6), (rate(zm[3], .6), .1, .6), (rev(wsp[5]), .2, .5), (rate(gm[5], .6), 0, .5)]), .9)], -17, maxlen=2.1, b=.1)
voice('many', 'attack', [ser([(screamlow(scr, .6), 0, .6), (screamlow(scf, .5), .05, .6), (screamlow(roar4, .6), .02, .6), (screamlow(die3, .7), .12, .4), (kick(0, .6), 0, .7)]), ser([(screamlow(scr, .48), 0, .6), (screamlow(roar6, .7), .04, .6), (screamlow(scf, .62), .09, .5), (kick(1, .6), 0, .7)])], -11, maxlen=2, b=.5)
voice('many', 'hold', [ms([(rate(gm[3], .7)[:n(3)], 0, .5), (rasp[0], .1, .5), (rate(zm[3], .6), .3, .5), (wsp[0], .8, .5), (rate(croak[2], .9), 1.2, .4)])], -18, maxlen=3, b=.6)

# ------------------------------------------------------------------ spaventi: attesa, colpo, coda (uno diverso dall'altro)
slam = lp(rate(sl[1], .8), 4500, 1); msl = S(M + 'Effects/Doors/Door-Metal-Slam')
inhale = air(cut(fb, .1, .55), .8, 4500)
put('scareRushPre', [ramp(unit(inhale)[:n(.35)], .8)], -20, b=.01)
put('scareRush', [room(ser([(kick(0, .5), 0, 1), (slam[n(.42):], 0, .6), (screamlow(scr, .66, 4200), .01, .8), (screamlow(scf, .8, 4200), .03, .5), (unit(lp(wg[n(6.8):n(8.6)], 2000)), 0, .3)]), 1.1, .25, 2200)], -8, maxlen=2.8, b=1)
put('scareStillPre', [fade(unit(air(cut(bf2, .88, 1.4), .8, 3000)), .1, .1)[:n(.55)]], -27, b=.1)
put('scareStill', [room(ser([(unit(lp(rate(msl, .6), 2500, 1)), 0, .8), (kick(1, .4), 0, 1), (lp(rate(gate, .5), 900)[:n(2.6)], .02, .5), (rate(breaths[1], .8), 1.1, .25)]), 1.5, .35, 1200)], -9, maxlen=3.4, b=1.3)
put('scareCrawlPre', [ser([(slap[0], 0, .6), (slap[1], .12, .7), (slap[2], .22, .8), (sn[0], .3, .7), (slap[3], .38, 1)])[:n(.58)]], -19, b=.02)
put('scareCrawl', [room(ser([(sn[0], 0, .9), (sn[3], .03, .8), (kick(2, .7), 0, .9), (grit(screamlow(scf, .6, 4000), 30, .6), .02, .9), (slap[0], .3, .5), (slap[2], .42, .5), (ratt((0, .07, .13, .22, .36)), .5, .35)]), .8, .2, 2000)], -8, maxlen=2.4, b=.9)
put('scareTopPre', [fade(unit(rate(short, .9)), .03, .05)[:n(.42)]], -23, b=.03)
put('scareTop', [room(ser([(unit(S(MW + 'wood_breaking_01')), 0, .7), (kick(3, .55), .02, 1), (screamlow(roar6, .8, 3600), .03, .7), (whisperize(rate(scr, .8)), .03, .5), (unit(lp(S(MW + 'wood_falling_04'), 4000, 1)), .35, .3)]), 1, .25, 2000)], -8, maxlen=2.6, b=1)

# ------------------------------------------------------------------ scrittura
for d in (OUT, OUT2):
    os.makedirs(d, exist_ok=True)
    for f in glob.glob(d + '/*.ogg'): os.remove(f)
with ThreadPoolExecutor(4) as ex: list(ex.map(lambda f: save(f[0], os.path.join(OUT, f[1]), f[2]), FILES))
json.dump(MAN, open(os.path.join(HERE, 'manifest.json'), 'w'), separators=(',', ':'))
for f in glob.glob(OUT + '/*.ogg'): shutil.copy(f, OUT2)
print(len(FILES), 'file,', round(sum(os.path.getsize(f) for f in glob.glob(OUT + '/*.ogg')) / 1e6, 2), 'MB per gioco,', len(MAN), 'nomi')
