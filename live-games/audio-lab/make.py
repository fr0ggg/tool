#!/usr/bin/env python3
"""Esegue build.py e scrive i crediti esatti (quale registrazione finisce in quale suono).
   python3 make.py CARTELLA_SORGENTI"""
import ast, sys, os, json, re, shutil
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); P = os.path.join(H, 'build.py')
src = open(P).read(); G = {'__file__': P, '__name__': 'build'}; dep = {}; cred = {}
for st in ast.parse(src).body:
    before = set(G.get('MAN', {})); U = G.get('USED'); U is not None and U.clear()
    real = G.get('put')
    hit = set()
    if U is not None:
        class T(set):
            def add(s, v): hit.add(v)
            def update(s, v): pass
            def clear(s): pass
        G['USED'] = T()
    exec(compile(ast.Module([st], []), P, 'exec'), G)
    names = {n.id for n in ast.walk(st) if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Load)}
    bound = {n.id for c in ast.walk(st) if isinstance(c, ast.comprehension) for n in ast.walk(c.target) if isinstance(n, ast.Name)} | {a.arg for a in ast.walk(st) if isinstance(a, ast.arg)}
    names -= bound
    tot = set(hit).union(*[dep.get(x, set()) for x in names]) if names else set(hit)
    if isinstance(st, ast.FunctionDef): dep[st.name] = tot
    if isinstance(st, ast.Assign):
        for n in ast.walk(st):
            if isinstance(n, ast.Name) and isinstance(n.ctx, ast.Store) and n.id not in bound: dep[n.id] = tot
    for k in set(G.get('MAN', {})) - before: cred[k] = sorted(tot)
# autori: dal README dei mirror e dalle note del pacchetto
ROOT = os.path.abspath(sys.argv[1]); out = {}
notes = open(os.path.join(ROOT, 'com.mavrodiev.asset-library/package/Third Party Notices.md')).read()
for f in sorted({x for v in cred.values() for x in v}):
    p = f.split('/')
    if p[0] == 'com.mavrodiev.asset-library':
        r = [l for l in notes.splitlines() if f.split('package/')[1] in l and 'CC0 1.0' in l]
        if not r: raise SystemExit('licenza non trovata: ' + f)
        c = [x.strip() for x in r[0].split('|')]; u = re.search(r'https://\S+', r[0]).group(0)
        k = ('Freesound, tramite npm com.mavrodiev.asset-library ("Third Party Notices.md")', c[2], u)
    elif p[0] == 'game-sound-effects':
        s = p[4]; who = {'impact-sounds': 'Kenney (kenney.nl)', 'rpg-audio': 'Kenney (kenney.nl)', 'opengameart': 'OpenGameArt', 'freesound': 'Freesound / FSD50K'}[s]
        k = ('npm game-sound-effects 0.2 (README: "Sounds: CC0 1.0")', who, 'https://github.com/ChrisWu132/game-sfx (more-sounds.json)')
    else:
        rd = open(os.path.join(ROOT, p[0], 'README.md')).read()
        a = re.search(r'href="%s">([^<]*)</a></b><br><sub>by (.*?) · <a href="([^"]+)"' % re.escape(p[1]), rd)
        if not a: raise SystemExit('licenza non trovata: ' + f)
        k = ('OpenGameArt, mirror github.com/zuujis-cc0/%s (LICENSE: CC0 1.0)' % p[0], a.group(2), a.group(3))
    out.setdefault(k, []).append(f)
L = ['# Crediti degli effetti sonori', '', 'Tutte le registrazioni qui sotto sono **CC0 1.0** (pubblico dominio): uso libero, anche in diretta e a pagamento, senza obbligo di citazione.',
     'I file del gioco sono versioni tagliate, rallentate, filtrate e mescolate con `audio-lab/build.py`. Licenza verificata nei file dei pacchetti indicati, non sulle pagine dei singoli autori.', '',
     '| Registrazione | Autore | Pacchetto | Pagina | Licenza |', '|---|---|---|---|---|']
for (pack, who, url), fs in out.items():
    for f in fs: L.append('| %s | %s | %s | %s | CC0 1.0 |' % ('/'.join(f.split('/')[-2:]), who, pack, url))
L += ['', '## Quale registrazione sta in quale suono', '', '| Suono | Varianti | Registrazioni |', '|---|---|---|']
for k in G['MAN']: L.append('| `%s` | %d%s | %s |' % (k, G['MAN'][k]['n'], ' + anello' if G['MAN'][k].get('loop') else '', ', '.join(x.split('/')[-1] for x in cred[k])))
for d in (H, G['OUT'], G['OUT2']): open(os.path.join(d, 'CREDITS.md'), 'w').write('\n'.join(L) + '\n')
print(sum(len(v) for v in out.values()), 'registrazioni accreditate')
