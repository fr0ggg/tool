#!/usr/bin/env python3
"""Misura ogni file: durata, picco, volume, silenzio iniziale, baricentro, numero di attacchi. Segnala gli strani."""
import glob, os, re, sys, subprocess, json
from concurrent.futures import ThreadPoolExecutor
from dsp import *
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'corridoio-404', 'sfx')
ONE = {'step', 'stepRun', 'stepWood', 'stepStone', 'knock', 'knockHard', 'boardHit', 'glassTap', 'glassHand', 'crack', 'switch', 'drip', 'clock', 'mStep', 'mHand', 'heart'}
def m(f):
    x = load(f); nm = os.path.basename(f)[:-4]; base = re.sub(r'_(\d+|loop)$', '', nm)
    r, h = rms(x); d = 20 * np.log10(r / r.max()); lead = np.argmax(d > -30) * h / SR
    X = np.abs(np.fft.rfft(x)) ** 2; c = (X * np.fft.rfftfreq(len(x), 1 / SR)).sum() / X.sum()
    hi = X[np.fft.rfftfreq(len(x), 1 / SR) > 4000].sum() / X.sum()
    on = []
    for i in range(len(d)):
        p = d[max(0, i - 6):i].min() if i else -80
        if d[i] > -11 and d[i] - p > 9 and (not on or i - on[-1] > 14): on.append(i)
    e = subprocess.run(['ffmpeg', '-nostdin', '-v', 'info', '-i', f, '-af', 'ebur128', '-f', 'null', '-'], capture_output=True, text=True).stderr
    lufs = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', e)[-1])
    w = []
    if abs(x).max() > .97: w.append('PICCO')
    if loud(x) < -32: w.append('QUASI MUTO')
    if len(x) / SR > 3.6 and not nm.endswith('_loop') and base not in ('thunder', 'wind', 'dawn', 'gift'): w.append('LUNGO')
    if c > 3500: w.append('ACUTO')
    if lead > .05 and base not in ('riser', 'reverse', 'wind', 'dawn', 'thunder') and not base.startswith(('v_', 'scare')): w.append('SILENZIO INIZIALE %.2f' % lead)
    if base in ONE and len(on) != (2 if base == 'heart' else 1): w.append('ATTACCHI %d' % len(on))
    return dict(f=nm, s=round(len(x) / SR, 2), pk=round(20 * np.log10(abs(x).max() + 1e-9), 1), l=round(loud(x), 1), lufs=lufs, lead=round(lead, 3), cen=int(c), on=len(on), w=w)
if __name__ == '__main__':
    with ThreadPoolExecutor(4) as ex: R = list(ex.map(m, sorted(glob.glob(D + '/*.ogg'))))
    json.dump(R, open('/tmp/check.json' if len(sys.argv) < 2 else sys.argv[1], 'w'))
    g = {}
    for r in R: g.setdefault(re.sub(r'_(\d+|loop)$', '', r['f']), []).append(r)
    for k, v in g.items():
        print('%-15s n%d %4.2f-%4.2fs pk%5.1f L%5.1f lufs%6.1f cen%5d-%5d on%s %s' % (k, len(v), min(r['s'] for r in v), max(r['s'] for r in v), max(r['pk'] for r in v), np.mean([r['l'] for r in v]), np.mean([max(-70, r['lufs']) for r in v]), min(r['cen'] for r in v), max(r['cen'] for r in v), ''.join(str(r['on']) for r in v), '; '.join(r['f'].split('_')[-1] + ':' + ','.join(r['w']) for r in v if r['w'])))
