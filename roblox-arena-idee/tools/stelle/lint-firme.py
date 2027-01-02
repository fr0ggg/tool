#!/usr/bin/env python3
"""Controllo delle mosse firma (Server/Firme/*.luau) contro le regole di docs/FIRME.md.
Uso: python3 tools/stelle/lint-firme.py [id ...]"""
import os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FIRME = os.path.join(ROOT, 'src/ArenaIdee/Server/Firme')
TSV = os.path.join(ROOT, 'tools/stelle/stelle.tsv')
tier = {}
for line in open(TSV, encoding='utf-8').read().splitlines()[1:]:
    p = line.split('\t')
    if len(p) > 1:
        tier[p[1]] = p[0]
ids = sys.argv[1:] or sorted(f[:-5] for f in os.listdir(FIRME) if f.endswith('.luau'))
HIT = re.compile(r'S\.(hit|cone|line|boom|sweep|hitOne)\s*\(')
problems = 0
for i in ids:
    src = open(os.path.join(FIRME, i + '.luau'), encoding='utf-8').read()
    code = re.sub(r'--\[\[.*?\]\]', '', src, flags=re.S)
    code = re.sub(r'--[^\n]*', '', code)
    nostr = re.sub(r'"(\\.|[^"\\])*"', '""', code)
    out = []
    if re.search(r'\btask\.wait\b|(?<![\w.])wait\s*\(|:Wait\s*\(', nostr): out.append('attesa vietata (task.wait/wait/:Wait)')
    if re.search(r'[+\-*/]=', nostr.replace('==', '').replace('~=', '').replace('<=', '').replace('>=', '')): out.append('operatore composto (+= ...)')
    if re.search(r'\bcontinue\b', nostr): out.append('continue')
    if '`' in nostr: out.append('stringa con backtick')
    if re.search(r'\bG\.damage\s*\(', nostr): out.append('G.damage diretto (fuori dal tetto)')
    if re.search(r'\bG\.explode\s*\(', nostr): out.append('G.explode diretto (fuori dal tetto)')
    # chiamate di colpo senza bag
    for m in HIT.finditer(nostr):
        depth, j = 0, m.end() - 1
        while j < len(nostr):
            c = nostr[j]
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
                if depth == 0:
                    break
            j += 1
        call = nostr[m.start():j + 1]
        if 'bag' not in call and not re.search(r',\s*[a-zA-Z_][\w.]*\s*\)$', call):
            out.append('colpo senza bag: ' + re.sub(r'\s+', ' ', call)[:70])
    if 'S.cine(' in nostr and tier.get(i) not in ('A',):
        out.append('S.cine fuori dal livello A (' + str(tier.get(i)) + ')')
    if out:
        problems += len(out)
        print(i + ':')
        for o in out:
            print('   ' + o)
print('file controllati: %d, problemi: %d' % (len(ids), problems))
