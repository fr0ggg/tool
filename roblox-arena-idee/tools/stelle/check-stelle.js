'use strict';
const fs = require('fs');
const path = require('path');
const SIM = path.join(__dirname, '../sim');
const boot = require(path.join(SIM, 'boot.js'));
const B = boot({ quiet: true });
const Parser = B.require(B.find('Shared/Parser'));
let bad = 0, n = 0;
for (const f of ['stelle.tsv', 'stelle2.tsv', 'stelle3.tsv', 'stelle4.tsv', 'stelle5.tsv', 'stelle6.tsv', 'stelle7.tsv', 'stelle8.tsv', 'stelle9.tsv', 'stelle10.tsv', 'stelle11.tsv', 'stelle12.tsv', 'stelle13.tsv', 'stelle14.tsv', 'stelle15.tsv', 'stelle16.tsv', 'stelle17.tsv', 'stelle18.tsv'].filter((x) => fs.existsSync(path.join(SIM, '../stelle', x)))) {
  const lines = fs.readFileSync(path.join(SIM, '../stelle', f), 'utf8').split('\n').slice(1).filter(Boolean);
  for (const l of lines) {
    const [tier, id, nome] = l.split('\t');
    n++;
    const r = B.call(Parser.get('parse'), nome);
    const e = r.get('entry');
    const got = e ? e.get('id') : '-';
    const ult = r.get('ult');
    if (got !== id || ult || r.get('mods').arr.length) { bad++; console.log(`${f} ${tier} "${nome}" atteso ${id} trovato ${ult ? 'ULTI ' : ''}${got} (${r.get('quality')}) mods=${r.get('mods').arr.map(m=>m.get('id')).join('+')}`); }
  }
}
console.log(`stelle: ${n - bad}/${n} ok`);
