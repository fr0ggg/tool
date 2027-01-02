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

# ------------------------------------------------------------------ i sette abomini: a ognuno il suo corpo
# breath/idle = presenza, step/hand/drag/cloth/crack = movimento, windup = carica, attack = parte, hit = arriva addosso, hold = ti sta davanti, eye = apre gli occhi, exit = se ne va
def own(m, ev, sounds, db, **k): put('a_%s_%s' % (m, ev), sounds, db, **dict({'q': 2}, **k))
def seq(x, ts, v=1, g=.9): return [(x[i % len(x)], t, v * g ** i) for i, t in enumerate(ts)]
def hd(x, t, e=.14): return fade(x[:n(t)], .002, e)
def swell(x, t, p=1.6): x = fit(x, t); return x * np.linspace(.04, 1, len(x)) ** p
def fit(x, t): return np.tile(x, int(np.ceil(n(t) / len(x))))[:n(t)]
RP = G + 'rpg-audio/'
ck3 = [denoise(S(RP + 'creak%d.mp3' % i), 1.2) for i in (1, 2, 3)]
tired = S('breathing tired.wav'); tired = denoise(tired, 2.2); ya = denoise(S('Human/yawn2.wav'), 2)
tir = [cut(tired, .1, .62), cut(tired, 1.28, 1.85), cut(tired, 2.42, 3.1)]
sn1, sn2 = S(G + 'freesound/snore-1.mp3'), S(G + 'freesound/snore-2.mp3')
flap = S(G + 'opengameart/wing_flap-2.mp3'); bl5 = denoise(S('__owlstorm__blanket-movement-5.wav'), 1.4)
lq, lq1, sq = S(T + 'quiver-leather-squeeze-02.wav'), S(T + 'quiver-leather-squeeze-01.wav'), S(T + 'sheath-squeeze-01.wav')
hl = [S(RP + 'handleSmallLeather%s.mp3' % i) for i in ('', '2')]; dl = S(RP + 'dropLeather.mp3')
dro, drc = S(T + 'drawer-open-01.wav'), S(T + 'drawer-close-01.wav'); fcr = S(T + 'floor-creak-01.wav')
a1, a2 = S(V2 + 'air_01.ogg'), S(V2 + 'air_02.ogg'); clap = [S(G + 'opengameart/clap-%d.mp3' % i) for i in (1, 2, 3)]
wf = [S(MW + 'wood_falling_0%d' % i) for i in (1, 3, 4)]; hitw = [S(MW + 'wood_hit_0%d' % i) for i in (5, 7, 9)]
def tock(i, r=1): return mix((unit(lp(rate(hitw[i % 3], r), 3200, 1)), 0, .8), (unit(rate(c_(i), r * .9)), .012, .35))
def c_(i): return fade(ck3[i % 3][:n(.3)], .004, .1)
def puff(x, r, t=3000): return bp(fade(rate(x, r), .04, .15), 260, t, 1)

# 1 compasso: sedia a sdraio di carne. Snodi di legno, cerniera, fiato strizzato fuori
jnt = [mix((tock(i, r), 0, .8), (unit(rate(ck3[(i + 1) % 3], q)), .02, .6)) for i, (r, q) in enumerate(((1.1, .8), (.95, .7), (1.2, .9), (1, .62)))]
own('compasso', 'step', [lp(mix((tock(i, r), 0, .9), (slap[i], .004, .45), (kick(i, 1.3), 0, .35)), 3600, 1) for i, r in enumerate((1.25, 1.1, 1.35))], -18, maxlen=.35, b=.1)
own('compasso', 'hand', [mix((unit(fade(slap[i + 1], .001, .1)), 0, .8), (tock(i, 1.5), .015, .4)) for i in range(2)], -19, maxlen=.3, b=.1)
own('compasso', 'crack', [lp(x, 5000, 1) for x in jnt], -19, maxlen=.75, b=.15)
own('compasso', 'breath', [ser([(puff(cut(fb, .2, .7), .62), 0, .9), (unit(rate(ck3[2], .55)), .5, .3)]), ser([(puff(cut(bf2, 1.72, 2.3), .8, 2200), 0, .9), (unit(rate(ck3[0], .5)), .3, .28)])], -22, b=.25, maxlen=1.6)
own('compasso', 'reveal', [ser([(fade(rate(c1, np.linspace(.6, .95, n(1.1))), .05, .2), 0, .6)] + [(tock(k, 1 + .07 * k), t, .5 + .1 * k) for k, t in enumerate((.1, .42, .66, .83, .95))] + [(puff(cut(fb, .2, .7), .55), .9, .5)])], -19, maxlen=2, b=.3)
own('compasso', 'windup', [ser([(fade(rate(c1 if i else c3, np.linspace(.95, .55, n(.75))), .03, .1), 0, .6)] + [(tock(k + i, 1.2 - .09 * k), t, .45 + .07 * k) for k, t in enumerate((0, .17, .32, .45, .56))] + [(rev(puff(cut(fb, .2, .6), .7)), .1, .6)]) for i in range(2)], -18, maxlen=.85, b=.1)
own('compasso', 'attack', [ser([(tock(k, 1 + .12 * k), t, .5 + .12 * k) for k, t in enumerate((0, .09, .16, .21, .25))] + [(fade(rate(c2, 1.5), .01, .1), 0, .5), (swell(lp(unit(flap), 2500), .3), 0, .5)])], -15, maxlen=.55, b=.12)
own('compasso', 'hit', [room(ser([(unit(lp(rate(sl[i], .95), 4500, 1)), 0, .8), (kick(i, .6), 0, 1), (sn[i], .01, .7), (tock(2, .7), .015, .8), (hd(bp(screamlow(scf, .62 - .06 * i, 3000), 300, 3000, 1), 1.3, .5), .05, .5), (puff(cut(fb, .2, .7), .5, 3500), .04, .9), (jnt[3], .5, .25), (jnt[1], .9, .18)]), .7, .18, 2200) for i in range(2)], -9, maxlen=2.1, b=.6)
own('compasso', 'hold', [ser([(unit(rate(c3, .6)), 0, .35), (puff(cut(fb, .2, .7), .48), .15, .8), (jnt[0], .55, .35), (puff(cut(bf2, 1.72, 2.3), .7), .95, .6)])], -19, maxlen=1.9, b=.4)
own('compasso', 'exit', [ser([(tock(k, 1.15 - .1 * k), t, .8 - .1 * k) for k, t in enumerate((0, .13, .3, .5))] + [(fade(rate(rev(c1), 1.2), .05, .2), 0, .5)])], -20, maxlen=1.1, b=.3)

# 2 colonna: piu' busti uno sull'altro, tante vecchie stanche che respirano fuori tempo, stoffa, una caduta pesante
olds = [lp(unit(x), 3600, 1) for x in (rate(tir[0], .78), rate(tir[1], .7), rate(tir[2], .74), rate(cut(ya, 1.35, 2.6), .82), rate(tir[1], .95), rate(tir[2], .6))]
own('colonna', 'breath', [ser([(olds[a], 0, .8), (olds[b], .22, .55), (olds[c], .5, .42)]) for a, b, c in ((0, 4, 2), (1, 2, 5), (2, 0, 4))], -21, maxlen=1.9, b=.35)
own('colonna', 'cloth', [lp(mix((unit(x), 0, .8), (unit(rate(hl[i % 2], .6)), .1, .25), (kick(i, .9), .16, .3)), 3600, 1) for i, x in enumerate((rate(cut(bl5, .2, 1), .85), rate(cut(bl[0], .6, 1.3), .8), rate(cut(bl5, 3.3, 4), .85)))], -22, maxlen=.9, b=.25)
own('colonna', 'crack', [mix((snap(bones[i], t, .68, .22), 0, .9), (unit(rate(dl, .7)), .01, .3)) for i, t in ((3, .2), (4, .43), (6, .37))], -19, maxlen=.5, b=.12)
own('colonna', 'hand', [mix((unit(slap[i]), 0, .8), (kick(i, .8), 0, .7)) for i in (1, 3)], -17, maxlen=.4, b=.12)
own('colonna', 'reveal', [ser([(olds[3], 0, .7), (olds[0], .35, .5), (hd(rate(gm[2], 1.1), 1.6, .4), .1, .4), (wsp[3], .5, .3), (unit(rate(cut(bl5, .2, 1), .7)), 0, .35)])], -19, maxlen=2.3, b=.5)
own('colonna', 'windup', [ser([(rev(olds[k]), t, .5) for k, t in ((0, 0), (1, .06), (4, .2), (2, .1))] + [(unit(rate(cut(bl5, 3.3, 4.2), .8)), .05, .35), (sn[4], .4, .3)])], -18, maxlen=.9, b=.12)
own('colonna', 'attack', [ser([(swell(lp(unit(rate(cut(bl5, .2, 2.2), .9)), 2600, 1), .55, 1.2), 0, .9), (hd(fade(unit(rate(cut(ya, 1.4, 2.2), 1.15)), .05, .1), .5), 0, .5), (sn[2], .03, .45), (sn[3], .16, .4)])], -16, maxlen=.65, b=.1)
own('colonna', 'hit', [room(ser([(kick(0, .5), 0, 1), (unit(rate(dl, .55)), 0, .6), (kick(1, .6), .11, .8), (kick(2, .65), .21, .65), (kick(3, .7), .34, .45), (unit(rate(cut(bl[1], .1, 1), .7)), .02, .5), (screamlow(ya[n(1.35):n(2.9)], .74 + .1 * i, 3000), .03, .75), (screamlow(hd(rate(gm[5], 1.1), 1.5, .5), .8, 2400, 7), .1, .5), (olds[3], .25, .35)]), .8, .2, 1800) for i in range(2)], -9, maxlen=2.4, b=.7)
own('colonna', 'hold', [ser([(olds[2], 0, .7), (olds[0], .3, .55), (wsp[0], .15, .4), (olds[5], .6, .6), (olds[1], .95, .5)])], -19, maxlen=2, b=.5)
own('colonna', 'exit', [ser([(unit(rate(cut(bl5, 1.3, 3), .9)), 0, .6), (olds[3], .05, .5), (olds[4], .5, .3), (snap(bones[3], .2, .7, .2), .3, .3)])], -21, maxlen=1.6, b=.5)

# 3 groviglio: una ruota di braccia, palmi sul pavimento, e in mezzo uno che dorme
palm = [mix((unit(fade(rate(towel[i % 4], r)[:n(.22)], .001, .08)), 0, .8), (unit(lp(rate(clap[i % 3], .5), 2600, 1)), 0, .35), (kick(i % 4, 1.5), 0, .35)) for i, r in enumerate((1.05, .92, 1.15, 1, .85, 1.1))]
inh = lambda r: lp(fade(rate(cut(sn1, 2.3, 4.5), r), .25, .3), 2200, 1); exh = lambda r, k=0: lp(fade(rate(tir[k], r), .12, .3), 1700, 1)
own('groviglio', 'hand', palm[:4], -18, maxlen=.28, b=.08)
own('groviglio', 'cloth', [lp(ser([(palm[(i + j) % 6], t, v) for j, (t, v) in enumerate(p)]), 3600, 1) for i, p in enumerate((((0, .9), (.13, .5), (.3, .7)), ((0, .7), (.1, .9), (.21, .45)), ((0, .9), (.17, .6)), ((0, .6), (.08, .7), (.25, .8))))], -18, maxlen=.5, b=.08)
own('groviglio', 'crack', [ser([(snap(bones[a], t, 1.15), 0, .8), (snap(bones[b], u, 1.25), .07, .6), (snap(bones[a], t, 1.35), .16, .4)]) for a, t, b, u in ((1, .13, 2, .30), (6, .37, 9, .24))], -20, maxlen=.4)
own('groviglio', 'breath', [ser([(inh(r), 0, .6), (exh(r * .55, k), 2.0 / r * .95, .9)]) for r, k in ((1, 0), (.9, 1))], -22, maxlen=3.3, b=.5)
own('groviglio', 'windup', [ser([(fade(rate(cut(sn1, 2.5, 3.5), 1), .1, .1), 0, .7)] + [(snap(bones[1], .13, 1.1 + .06 * k), t, .35) for k, t in enumerate((.1, .24, .33, .47, .55))] + [(palm[2], .4, .3), (palm[3], .6, .35)])], -19, maxlen=.85, b=.06)
own('groviglio', 'attack', [ser([(palm[k % 6], t, .4 + .07 * k) for k, t in enumerate((0, .09, .16, .22, .27, .31, .34))])], -14, maxlen=.5, b=.08)
own('groviglio', 'hit', [room(ser([(palm[k % 6], t, v) for k, (t, v) in enumerate(((0, 1), (.012, .9), (.03, .8), (.05, .8), (.09, .6), (.15, .5), (.24, .4)))] + [(kick(i, .55), 0, 1), (unit(lp(S(MW + 'wood_hit_05'), 1500)), 0, .5), (unit(lp(rate(gmid[1], .4), 900)), 0, .35), (rev(air(cut(gs, 1.15, 1.75), .55, 3500)), .3, .55)]), .9, .22, 2000) for i in range(2)], -10, maxlen=1.6, b=.5)
own('groviglio', 'hold', [fade(ser([(exh(.72, 2), .05, .9), (inh(1.3), .75, .4)]), .05, .2)], -19, maxlen=1.9, b=.3)
own('groviglio', 'eye', [ser([(air(cut(gs, .1, .5), 1, 5000)[:n(.32)], 0, 1), (snap(bones[9], .24, 1.1), .02, .5)]), ser([(air(S(G + 'freesound/gasp-1.mp3', .03, .45), .9, 5000)[:n(.34)], 0, 1), (snap(bones[2], .30, 1.1), .02, .5)])], -14, maxlen=.42, b=.05)
own('groviglio', 'exit', [lp(ser([(palm[k % 6], t, .85 * .87 ** k) for k, t in enumerate((0, .12, .27, .38, .55, .69, .9))]), 3000, 1)], -20, maxlen=1.3, b=.2)

# 4 sfasato: davanti e dietro fuori tempo. Ogni suono torna in ritardo, piu' spento
def late(x, d=.19, v=.62, r=.93): return mix((unit(x), 0, .9), (unit(lp(rate(x, r), 1700, 1)), d, v))
foot = [step(ow[i], carpet[i % 3], .9 + .05 * i, .4) for i in range(4)]
own('sfasato', 'step', [late(mix((unit(foot[i]), 0, .9), (slap[i], .004, .3), (kick(i, 1), .002, .4)), d) for i, d in enumerate((.17, .2, .15, .22))], -17, maxlen=.6, b=.12)
own('sfasato', 'hand', [late(unit(slap[i]), .18) for i in (0, 2)], -19, maxlen=.5, b=.1)
own('sfasato', 'crack', [late(mix((snap(bones[i], t, .8, .2), 0, .9), (unit(rate(hl[k], .7)), 0, .4)), .2, .55) for k, (i, t) in enumerate(((2, .30), (4, .43)))], -19, maxlen=.6, b=.12)
own('sfasato', 'breath', [late(breaths[1], .33, .7, .86), late(rasp[2], .3, .7, .88)], -22, maxlen=1.9, b=.35)
own('sfasato', 'windup', [ser([(rev(breaths[1]), 0, .6), (rev(rate(breaths[3], .85)), .2, .6), (unit(rate(lq1, .6)), .1, .3), (unit(rate(lq1, .5)), .32, .3)])], -18, maxlen=.95, b=.1)
own('sfasato', 'attack', [ser([(swell(lp(unit(rate(flap, .8)), 2600, 1), .3), 0, .7), (foot[1], .02, .5), (foot[2], .2, .6), (swell(lp(unit(rate(flap, .7)), 1800, 1), .28), .17, .5)])], -16, maxlen=.55, b=.1)
halves = lambda i, r: mix((unit(lp(rate(clap[i], r), 4500, 1)), 0, .8), (hd(unit(rate(towel[i], .8)), .3), 0, .7), (kick(i, .65), 0, .9))
own('sfasato', 'hit', [room(ser([(halves(a, .62), 0, 1), (halves(b, .55), .23, .7), (hd(screamlow(s, r, 3600), 1.3, .7), .02, .4), (hd(lp(screamlow(s, r * .9, 2200, 9), 1800, 1), 1.2, .6), .26, .33)]), .8, .2, 2000) for a, b, s, r in ((2, 1, scf, .66), (1, 2, scr, .58))], -9, maxlen=2.3, b=.7)
own('sfasato', 'hold', [ser([(late(breaths[2], .36, .7, .85), 0, .8), (late(wsp[4], .4, .6, .85), .1, .45), (late(breaths[0], .3, .7, .85), 1.0, .6)])], -19, maxlen=2.1, b=.5)
own('sfasato', 'exit', [ser([(halves(2, .8), 0, .5), (halves(1, .7), .2, .4), (late(unit(foot[3]), .2), .5, .5)])], -20, maxlen=1.1, b=.3)

# 5 cappotto: vuoto che si gonfia. Stoffa che sbatte, aria che entra da un mantice, cuoio, poi si sgonfia
ain = lambda r, t: lp(fade(unit(rate(cut(dro, .45, 1.05), r)), .15, .12), t, 1); pumpa = S('sfx_loops/pump_01.ogg', .2, 2.9)
fill = lambda s, a, b: mix((unit(bp(rate(pumpa, np.linspace(a, b, n(s))), 250, 3000, 1) * np.linspace(.15, 1, n(s)) ** 1.2), 0, .6), (unit(fit(air(ghost, 1, 3500), s) * np.linspace(.2, 1, n(s))), 0, .5))
empty = lambda s, a, b: lp(unit(rate(cut(a1, .05, 2.4), np.linspace(a, b, n(s))) * np.linspace(1, .05, n(s)) ** 1.1), 2800, 1)
own('cappotto', 'breath', [fade(x, .08, .15) for x in (fill(.75, .5, .8), empty(.7, .5, .32), fill(.85, .45, .7), empty(.8, .45, .3))], -23, maxlen=.95, b=.15)
own('cappotto', 'step', [lp(mix((hd(unit(rate(cl[i], .9)), .3), 0, .8), (kick(i, 1.1), 0, .5)), 2600, 1) for i in range(3)], -20, maxlen=.35, b=.1)
own('cappotto', 'cloth', [lp(mix((unit(rate(flap, r)), 0, .8), (unit(rate(cut(bl5, t, t + .7), .9)), .05, .5)), 3800, 1) for r, t in ((.62, .2), (.75, 1.3), (.55, 3.3))], -20, maxlen=.85, b=.2)
own('cappotto', 'crack', [lp(unit(rate(x, .6)), 3600, 1) for x in (lq1, cut(sq, .1, .55), cut(lq, .1, .5))], -21, maxlen=.75, b=.15)
own('cappotto', 'hand', [lp(mix((unit(cl[1]), 0, .5), (unit(hl[0]), 0, .7)), 3500, 1)], -20, maxlen=.35, b=.1)
own('cappotto', 'reveal', [ser([(fill(1.6, .35, .75), 0, .8), (unit(rate(lq, .8)), .5, .3)])], -19, maxlen=2, b=.2)
own('cappotto', 'windup', [ser([(fill(.85, .4, 1.0), 0, .9), (unit(rate(lq, 1.6)), .05, .35)])], -17, maxlen=.9, b=.05)
own('cappotto', 'attack', [ser([(lp(unit(rate(flap, 1 + .08 * k)), 3500, 1), t, .5 + .08 * k) for k, t in enumerate((0, .11, .2, .28))] + [(swell(lp(unit(wg[n(6.8):n(8)]), 1800, 1), .45), 0, .4)])], -15, maxlen=.55, b=.1)
own('cappotto', 'hit', [room(ser([(kick(i, .5), 0, 1), (unit(lp(rate(flap, .5), 3500, 1)), 0, .9), (unit(lp(rate(a2, .5), 2800, 1)), .01, .6), (lp(whisperize(rate(roar4, .62), 700), 3000, 1), .02, .65), (screamlow(roar6, .6, 2200), .02, .28), (unit(rate(cut(bl5, 3.3, 4.2), .8)), .3, .3)]), .7, .18, 2000) for i in (1, 3)], -9, maxlen=2, b=.6)
own('cappotto', 'hold', [ser([(unit(rate(lq, .62)), 0, .6), (lp(unit(rate(cut(a1, .1, 1.5), .5)), 1800, 1), 0, .22), (unit(rate(sq, .55)), .9, .5)])], -20, maxlen=2, b=.5)
own('cappotto', 'exit', [ser([(empty(1.2, .8, .22), 0, .9), (unit(rate(cut(bl5, .2, 1.2), .8)), .5, .5), (kick(2, .9), 1.05, .25)])], -18, maxlen=1.5, b=.3)

# 6 sedia: uomo e sedia insieme. Gambe di legno che strisciano e battono, lo schienale che cigola, un lamento basso
leg = [mix((unit(lp(rate(hitw[i % 3], r), 3000, 1)), 0, .8), (unit(rate(thud[(i + 1) % 3], .75)), .004, .5), (kick(i, 1), 0, .5)) for i, r in enumerate((.8, .72, .9, .76))]
scrw = [s12[0], s12[1], sc[0], sc[2]]
own('sedia', 'step', [lp(ser([(leg[i], 0, .9), (leg[(i + 1) % 4], d, .35)]), 3600, 1) for i, d in enumerate((.05, .07, .04, .08))], -16, maxlen=.4, b=.1)
own('sedia', 'drag', [fade(lp(mix((unit(rate(scrw[i], r)), 0, .9), (unit(rate(ck3[i % 3], .6)), .05, .3)), 2800, 1), .03, .15)[:n(.8)] for i, r in enumerate((.8, .75, .55, .6))], -19, maxlen=.75, b=.2)
own('sedia', 'crack', [lp(unit(rate(x, r)), 4200, 1) for x, r in ((ck3[1], .6), (cut(tree, .1, .6), .9), (fcr, .7), (ck3[0], .55))], -20, maxlen=1.1, b=.2)
own('sedia', 'hand', [mix((unit(slap[1]), 0, .7), (leg[2], .01, .4))], -19, maxlen=.35, b=.1)
man = [warm(lp(fade(x, .15, .35), 1700, 1), .6) for x in (rate(gr9, .62), hd(rate(zm[1], .55), 1.6, .4), rate(mo12, .55), rate(cut(gm[4], .2, 1.8), .62))]
own('sedia', 'breath', [ser([(man[0], 0, .8), (unit(rate(ck3[2], .5)), .4, .25)]), ser([(man[1], 0, .8), (unit(rate(ck3[0], .5)), .7, .2)])], -21, maxlen=1.9, b=.35)
own('sedia', 'reveal', [ser([(unit(rate(cut(tree, 2.7, 4), .7)), 0, .5), (man[3], .3, .8), (leg[1], 1.25, .4)])], -19, maxlen=2.3, b=.4)
own('sedia', 'windup', [ser([(unit(rate(cut(tree, .1, 1.2), np.linspace(1.1, .7, n(.8)))), 0, .7), (rev(man[2])[-n(.7):], .08, .6), (leg[3], .55, .3)])], -18, maxlen=.9, b=.08)
own('sedia', 'attack', [ser([(swell(lp(unit(rate(s12[0], .9)), 2600, 1), .4, 1), 0, .8), (leg[0], .03, .5), (leg[1], .15, .6), (leg[2], .24, .7)])], -15, maxlen=.6, b=.12)
own('sedia', 'hit', [room(ser([(unit(lp(rate(sl[2], .8), 4200, 1)), 0, .9), (kick(i, .55), 0, 1), (leg[i], .09, .6), (unit(lp(rate(wf[i], .8), 3200, 1)), .12, .4), (warm(screamlow(x, r, 2400, 4 + i), .7, 200, 1600), .02, .62), (man[3], .5, .35), (leg[3], .62, .25)]), .7, .18, 1900) for i, (x, r) in enumerate(((roar6, .5), (roar4, .52)))], -9, maxlen=2.2, b=.7)
own('sedia', 'hold', [ser([(man[1], .05, .8), (unit(rate(ck3[1], .5)), .2, .4), (unit(rate(ck3[0], .45)), 1, .35), (man[0], 1.1, .5)])], -19, maxlen=2.1, b=.5)
own('sedia', 'exit', [ser([(hd(unit(lp(rate(s12[1], .7), 2400, 1)), .7, .25), 0, .6), (leg[0], .35, .6), (leg[2], .62, .4), (leg[1], .95, .25)])], -20, maxlen=1.3, b=.25)

# 7 padrone: enorme e lento. Un solo respiro grande come la stanza, pelle che si tende; prima dell'occhio quasi niente. Non urla mai
def huge(x, r, t, c=900): return warm(lp(fade(rate(x, r)[:n(t)], .35, .7), c, 1), .45, 120, 800)
skin = lambda x, r, c=800: unit(limit(unit(lp(rate(x, r), c, 2)) * 2.2, .9))      # cuoio rallentato, senza schiocchi: pelle grossa che si tende
gin, gout = huge(rev(cut(bf2, .88, 1.5)), .24, 2), huge(cut(fb, .18, .75), .22, 2.4, 750)
rum = unit(lp(fade(cut(td, 4, 8), .6, 1.5), 160, 2))
own('padrone', 'breath', [ser([(gin, 0, .7), (gout, 1.75, .9), (rum, .8, .25)]), ser([(gout, 0, .9), (huge(mo7, .3, 2, 420), .1, .35), (rum, 0, .2)])], -19, maxlen=4, b=.9)
own('padrone', 'cloth', [fade(skin(lq, .36), .15, .5), fade(skin(sq, .33), .15, .5)], -21, maxlen=2.4, b=.5)
own('padrone', 'crack', [fade(skin(cut(lq, .1, .75), .42), .05, .4), skin(snap(bones[3], .2, .6, .3), .7, 900)], -19, maxlen=1.5, b=.3)
own('padrone', 'hand', [warm(mix((kick(i, .42), 0, 1), (skin(towel[i], .45, 900), 0, .6), (skin(dl, .45, 900), .03, .4)), .9, 150, 900) for i in (0, 2)], -15, maxlen=1.1, b=.4)
own('padrone', 'step', [warm(mix((kick(i, .45), 0, 1), (skin(dl, .5, 700), .03, .4)), .9, 150, 900) for i in (1, 3)], -16, maxlen=1, b=.4)
own('padrone', 'reveal', [ser([(gin, 0, .6), (skin(lq, .34), .5, .5), (gout, 2, .7)])], -19, maxlen=3.8, b=.8)
own('padrone', 'windup', [ser([(gin, 0, .9), (skin(sq, .4), .1, .45)])], -18, maxlen=1.15, b=.25)
own('padrone', 'attack', [fade(ser([(swell(rum, 1.1, 1.4), 0, .9), (swell(skin(lq, .38, 800), 1.1, 1), 0, .45)]), .2, .05)], -18, maxlen=1.15, b=.12)
own('padrone', 'hit', [room(ser([(gout, .02, 1), (huge(rate(mo12, .7), .4, 2.3, 600), 0, .7), (kick(1, .36), 0, .7), (rum, 0, .4)]), 1.5, .3, 600)], -11, maxlen=3, b=1.2)
own('padrone', 'hold', [fade(unit(lp(rate(cut(bf2, .5, .85), .3), 500)), .3, .4)], -30, maxlen=1.3, b=.4)
own('padrone', 'eye', [room(ser([(fade(skin(cut(sq, .1, .5), .5, 2200), .01, .3), 0, .6), (lp(unit(rate(S(T + 'water-drop-02'), .4)), 1300, 1), .1, .25), (kick(3, .34), .22, 1), (rum, .15, .5), (gout, .55, .5)]), 1.4, .3, 700)], -12, maxlen=2.8, b=1)
own('padrone', 'exit', [ser([(gout, 0, .9), (skin(lq, .33), .2, .35), (rum, 0, .25)])], -19, maxlen=3, b=1)

# ------------------------------------------------------------------ scrittura
# i file gia' presenti con lo stesso suono non si toccano: cosi' cambiano solo quelli davvero nuovi
import tempfile
TMP = tempfile.mkdtemp()
with ThreadPoolExecutor(4) as ex: list(ex.map(lambda f: save(f[0], os.path.join(TMP, f[1]), f[2]), FILES))
def same(a, b):
    if not os.path.exists(b): return False
    x, y = load(a), load(b); return len(x) == len(y) and np.abs(x - y).max() < 2e-3
for d in (OUT, OUT2):
    os.makedirs(d, exist_ok=True); new = {f[1] for f in FILES}
    for f in glob.glob(d + '/*.ogg'):
        if os.path.basename(f) not in new: os.remove(f)
    for f in new:
        if not same(os.path.join(TMP, f), os.path.join(d, f)): shutil.copy(os.path.join(TMP, f) if d == OUT else os.path.join(OUT, f), d)
shutil.rmtree(TMP)
json.dump(MAN, open(os.path.join(HERE, 'manifest.json'), 'w'), separators=(',', ':'))
print(len(FILES), 'file,', round(sum(os.path.getsize(f) for f in glob.glob(OUT + '/*.ogg')) / 1e6, 2), 'MB per gioco,', len(MAN), 'nomi')
