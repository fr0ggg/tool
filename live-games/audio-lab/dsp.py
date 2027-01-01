"""Piccola cassetta degli attrezzi audio (solo numpy + ffmpeg)."""
import subprocess, numpy as np
SR = 44100
_cache = {}

def load(path):
    if path not in _cache:
        p = subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', '-i', path, '-af', 'pan=mono|c0=.5*c0+.5*c1' if _ch(path) == 2 else 'anull',
                            '-ac', '1', '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True)
        x = np.frombuffer(p.stdout, np.float32).astype(np.float64)
        if len(x) < 100: raise SystemExit('audio non leggibile: ' + path)
        _cache[path] = x
    return _cache[path].copy()

def _ch(path):
    p = subprocess.run(['ffprobe', '-v', 'error', '-select_streams', 'a:0', '-show_entries', 'stream=channels', '-of', 'csv=p=0', path], capture_output=True, text=True)
    return int(p.stdout.strip().split(',')[0] or 1)

def n(s): return int(round(s * SR))
def zeros(s): return np.zeros(n(s))
def cut(x, a=0, b=None): return x[n(a):(None if b is None else n(b))].copy()
def rev(x): return x[::-1].copy()

def _filt(x, mag):
    m = len(x); N = 1 << int(np.ceil(np.log2(m + 4096)))
    f = np.fft.rfftfreq(N, 1 / SR)
    return np.fft.irfft(np.fft.rfft(x, N) * mag(f), N)[:m]
# filtri causali (risposta analogica RC in cascata): niente pre-eco sui colpi
def lp(x, fc, o=2): return _filt(x, lambda f: 1 / (1 + 1j * f / fc) ** o)
def hp(x, fc, o=2): return _filt(x, lambda f: (1j * f / fc / (1 + 1j * f / fc)) ** o)
def bp(x, a, b, o=2): return lp(hp(x, a, o), b, o)
def eq(x, fc, db, bw=1.0):
    g = 10 ** (db / 20)
    return _filt(x, lambda f: 1 + (g - 1) * np.exp(-(np.log2(np.maximum(f, 1) / fc) / bw) ** 2))

def rate(x, r):
    """Velocita' da nastro: r<1 = piu' lento e piu' grave. r puo' essere un array (curva)."""
    if np.isscalar(r):
        if r > 1: x = lp(x, SR / 2 / r * .9, 4)
        pos = np.arange(0, len(x) - 1, r)
    else:
        pos = np.cumsum(r); pos = pos[pos < len(x) - 1]
    return np.interp(pos, np.arange(len(x)), x)

def fade(x, a=.002, b=.03):
    x = x.copy(); i, j = min(n(a), len(x)), min(n(b), len(x))
    if i: x[:i] *= np.sin(np.linspace(0, np.pi / 2, i)) ** 2
    if j: x[-j:] *= np.cos(np.linspace(0, np.pi / 2, j)) ** 2
    return x

def decay(x, t, start=0):
    e = np.ones(len(x)); s = n(start); k = np.arange(len(x) - s) / SR
    e[s:] = np.exp(-k / t * 3); return x * e

def rms(x, w=.005):
    h = max(1, n(w)); m = len(x) // h
    return np.sqrt((x[:m * h].reshape(m, h) ** 2).mean(1) + 1e-14), h

def trim(x, db=-38, pre=.003, tail=-50):
    r, h = rms(x); pk = r.max()
    i = np.argmax(r > pk * 10 ** (db / 20)); j = len(r) - np.argmax(r[::-1] > pk * 10 ** (tail / 20))
    return x[max(0, i * h - n(pre)):min(len(x), j * h + n(.02))].copy()

def denoise(x, k=2.0, floor=.06, q=.1, ref=None):
    """Porta spettrale: il rumore di fondo e' il quantile basso di ogni banda."""
    N, H = 1024, 256; w = np.hanning(N + 1)[:-1]
    y = np.concatenate([np.zeros(N), x, np.zeros(N * 2)])
    fr = np.lib.stride_tricks.sliding_window_view(y, N)[::H] * w
    S = np.fft.rfft(fr, axis=1); A = np.abs(S)
    src = A[4:-10] if ref is None else A[4 + n(ref[0]) // H:4 + n(ref[1]) // H]
    nz = np.quantile(src, q if ref is None else .5, axis=0) * k
    g = np.clip(1 - (nz / (A + 1e-12)) ** 2, floor, 1)
    g = (g + np.roll(g, 1, 0) + np.roll(g, -1, 0)) / 3
    out = np.zeros(len(y)); fr = np.fft.irfft(S * g, axis=1) * w
    for i, f in enumerate(fr): out[i * H:i * H + N] += f
    return out[N:N + len(x)] / 1.5

def whisperize(x, N=512, seed=1):
    """Toglie le corde vocali: fase casuale su finestre corte = voce sussurrata."""
    R = np.random.RandomState(seed); H = N // 4; w = np.hanning(N + 1)[:-1]
    y = np.concatenate([np.zeros(N), x, np.zeros(N * 2)])
    S = np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(y, N)[::H] * w, axis=1))
    S = (S + np.roll(S, 1, 1) + np.roll(S, -1, 1) + np.roll(S, 2, 1)) / 4
    fr = np.fft.irfft(S * np.exp(2j * np.pi * R.rand(*S.shape)), axis=1) * w
    out = np.zeros(len(y))
    for i, f in enumerate(fr): out[i * H:i * H + N] += f
    return out[N:N + len(x)]

def mix(*parts):
    """mix((x, quando, volume), ...)"""
    L = max(n(t) + len(x) for x, t, v in parts); o = np.zeros(L)
    for x, t, v in parts: o[n(t):n(t) + len(x)] += x * v
    return o

def unit(x):
    """Porta a volume 1 (rms massimo su 50 ms): utile prima di mischiare."""
    r, _ = rms(x, min(.05, len(x) / SR / 2)); return x / r.max() * .2

def limit(x, ceil=.84):
    """Limitatore con anticipo: nessun campione sopra il tetto, senza tagliare l'onda."""
    a = np.abs(x); w = n(.0015); g = np.minimum(1, ceil / (a + 1e-9))
    pad = np.pad(g, (w, w), constant_values=1)
    m = np.lib.stride_tricks.sliding_window_view(pad, 2 * w + 1).min(1)
    k = np.hanning(2 * w + 1); k /= k.sum()
    return x * np.convolve(np.pad(m, (w, w), mode='edge'), k, 'valid')[:len(x)]

def loud(x):
    """Volume percepito approssimato: rms massimo su 100 ms dopo una pesatura tipo K."""
    y = hp(x, 70, 1); y = y + .6 * hp(y, 1800, 1)
    r, _ = rms(y, min(.1, max(.02, len(x) / SR / 2.01))); return 20 * np.log10(r.max() + 1e-9)

def level(x, target):
    for _ in range(3): x = limit(x * 10 ** ((target - loud(x)) / 20))
    return x

def loop(x, xf=.5):
    """Anello senza giunta: la coda si scioglie nella testa."""
    k = n(xf); t = np.linspace(0, np.pi / 2, k); b = x[k:].copy()
    b[-k:] = x[-k:] * np.cos(t) + x[:k] * np.sin(t); return b

def room(x, t=.35, wet=.18, lpf=2500, seed=5):
    """Coda di stanza breve e scura (rumore che decade)."""
    R = np.random.RandomState(seed); ir = lp(R.randn(n(t)), lpf, 1) * np.exp(-np.arange(n(t)) / SR / t * 6.9); ir /= np.sqrt((ir ** 2).sum())
    N = len(x) + len(ir); M = 1 << int(np.ceil(np.log2(N)))
    w = np.fft.irfft(np.fft.rfft(x, M) * np.fft.rfft(ir, M), M)[:N]
    o = w * wet; o[:len(x)] += x; return o

def save(x, path, q):
    p = subprocess.run(['ffmpeg', '-nostdin', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(SR), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', str(q),
                        '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', path], input=x.astype(np.float32).tobytes())
    if p.returncode: raise SystemExit('ffmpeg: ' + path)
