// Prova il parser: node parse.js "casa di fuoco gigante" "ulti pioggia di cani" ...
//   node parse.js --cases parser-cases.txt   controlla i casi "frase => id [modificatori]"
'use strict';
const fs = require('fs');
const boot = require('./boot.js');
const B = boot({ quiet: true });
const Parser = B.require(B.find('Shared/Parser'));
const parse = (text) => B.call(Parser.get('parse'), text);

function describe(r) {
  if (!r.get('ok')) return `NO (${r.get('reason')})`;
  const e = r.get('entry');
  const mods = r.get('mods').arr.map((m) => m.get('id'));
  const tpl = r.get('template');
  const parts = [];
  parts.push((r.get('ult') ? 'ULTI ' : '') + (tpl ? `[${tpl.get('u')}] ` : '') + (e.get('isUlt') ? `ultimate:${e.get('id')}` : e.get('id')));
  if (mods.length) parts.push('+' + mods.join('+'));
  if (r.get('count')) parts.push('x' + (r.get('count') + 1));
  return { text: parts.join(' '), label: r.get('label'), q: r.get('quality'), k: e.get('k') || e.get('u'), unknown: r.get('unknown').arr.join(',') };
}

const args = process.argv.slice(2);
if (args[0] === '--cases') {
  const lines = fs.readFileSync(args[1], 'utf8').split('\n').filter((l) => l.includes('=>') && !l.startsWith('#'));
  let bad = 0;
  for (const l of lines) {
    const [input, want] = l.split('=>').map((s) => s.trim());
    const d = describe(parse(input));
    const got = typeof d === 'string' ? d : d.text;
    if (got !== want) { bad++; console.log(`SBAGLIATO  "${input}"\n   atteso:  ${want}\n   trovato: ${got}`); }
  }
  console.log(`${lines.length - bad}/${lines.length} casi giusti`);
  process.exit(bad ? 1 : 0);
}
for (const a of args) {
  const t0 = Date.now();
  const d = describe(parse(a));
  console.log(`"${a}" -> ${typeof d === 'string' ? d : `${d.text}   | "${d.label}" (${d.q}, ${d.k}${d.unknown ? ', ignorate: ' + d.unknown : ''})`}  ${Date.now() - t0}ms`);
}
